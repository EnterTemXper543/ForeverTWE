import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_plugin/flutter_bluetooth_plugin.dart';
import 'package:flutter_media_controller/flutter_media_controller.dart';

void main() {
  runApp(const SoundLink());
}

class SoundLink extends StatelessWidget {
  const SoundLink({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoundLink',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101218),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF55D6BE),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FlutterBluetoothPlugin bluetooth =
      FlutterBluetoothPlugin();

  StreamSubscription<BluetoothScanEvent>? scanSubscription;

  List<BluetoothDevice> devices = [];
  List<BluetoothDevice> pairedDevices = [];

  bool scanning = false;
  String status = 'Gotowy';

  static const accent = Color(0xFF55D6BE);

  @override
  void initState() {
    super.initState();
    refreshPairedDevices();
  }

  @override
  void dispose() {
    scanSubscription?.cancel();
    bluetooth.stopScan();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> refreshPairedDevices() async {
    try {
      final result = await bluetooth.getBondedDevices();

      if (!mounted) return;

      setState(() {
        pairedDevices = result;
      });
    } catch (e) {
      debugPrint('Bluetooth error: $e');
    }
  }

  Future<void> startSearch() async {
    if (scanning) return;

    setState(() {
      scanning = true;
      devices = [];
      status = 'Wyszukiwanie urządzeń...';
    });

    try {
      await bluetooth.requestPermissions();

      final adapterState = await bluetooth.getAdapterState();

      if (adapterState != BluetoothAdapterState.poweredOn) {
        final enabled = await bluetooth.requestEnable();

        if (!enabled) {
          await bluetooth.openBluetoothSettings();
        }

        if (mounted) {
          setState(() {
            scanning = false;
            status = 'Włącz Bluetooth';
          });
        }
        return;
      }

      await scanSubscription?.cancel();

      scanSubscription = bluetooth.scanEvents.listen((event) {
        if (event is BluetoothScanResultEvent) {
          final device = event.result.device;

          if (!mounted) return;

          setState(() {
            final index = devices.indexWhere(
              (item) => item.id == device.id,
            );

            if (index == -1) {
              devices.add(device);
            } else {
              devices[index] = device;
            }

            status = 'Znaleziono: ${devices.length}';
          });
        }

        if (event is BluetoothScanErrorEvent) {
          debugPrint('Scan error: ${event.error.code}');
        }
      });

      await bluetooth.startScan(
        serviceUuids: const [],
        timeout: const Duration(seconds: 15),
        allowDuplicates: false,
        scanMode: BluetoothScanMode.classic,
      );

      await Future<void>.delayed(
        const Duration(seconds: 16),
      );

      await bluetooth.stopScan();

      if (!mounted) return;

      setState(() {
        scanning = false;
        status = 'Wyszukiwanie zakończone';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        scanning = false;
        status = 'Błąd Bluetooth';
      });

      showMessage('Bluetooth error: $e');
    }
  }

  Future<void> stopSearch() async {
    await bluetooth.stopScan();

    if (!mounted) return;

    setState(() {
      scanning = false;
      status = 'Wyszukiwanie zatrzymane';
    });
  }

  Future<void> pairDevice(BluetoothDevice device) async {
    try {
      setState(() {
        status = 'Parowanie urządzenia...';
      });

      final bonded = await bluetooth.createBond(device.id);

      await refreshPairedDevices();

      if (!mounted) return;

      setState(() {
        status = bonded
            ? 'Urządzenie sparowane'
            : 'Sprawdź parowanie';
      });

      showMessage(
        bonded
            ? 'Urządzenie zostało sparowane'
            : 'Nie potwierdzono parowania',
      );
    } catch (e) {
      showMessage('Pairing error: $e');
    }
  }

  Future<void> openBluetoothSettings() async {
    try {
      await bluetooth.openBluetoothSettings();
    } catch (e) {
      showMessage('Settings error: $e');
    }
  }

  Future<void> requestMusicAccess() async {
    try {
      await FlutterMediaController.requestPermissions();

      showMessage(
        'Włącz dostęp SoundLink w ustawieniach Androida.',
      );
    } catch (e) {
      showMessage('Media access error: $e');
    }
  }

  Future<void> playPause() async {
    try {
      await FlutterMediaController.togglePlayPause();
    } catch (e) {
      showMessage('Playback error: $e');
    }
  }

  Future<void> nextTrack() async {
    try {
      await FlutterMediaController.nextTrack();
    } catch (e) {
      showMessage('Next track error: $e');
    }
  }

  Future<void> previousTrack() async {
    try {
      await FlutterMediaController.previousTrack();
    } catch (e) {
      showMessage('Previous track error: $e');
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget deviceTile(BluetoothDevice device) {
    final name = device.name ?? 'Unknown device';

    return Card(
      child: ListTile(
        leading: const Icon(
          Icons.bluetooth,
          color: accent,
        ),
        title: Text(name),
        subtitle: Text(
          device.isBonded ? 'Sparowano' : 'Dostępne urządzenie',
        ),
        trailing: device.isBonded
            ? const Icon(Icons.check_circle, color: accent)
            : IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => pairDevice(device),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SoundLink',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_bluetooth),
            onPressed: openBluetoothSettings,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 15),

          const Center(
            child: Icon(
              Icons.headphones,
              size: 95,
              color: accent,
            ),
          ),

          const SizedBox(height: 15),

          const Center(
            child: Text(
              'SoundLink',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Center(
            child: Text(
              'Forever TWE-105 & Bluetooth',
              style: TextStyle(color: Colors.white60),
            ),
          ),

          sectionTitle('Połączenie Bluetooth'),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.bluetooth,
                color: accent,
              ),
              title: const Text('Status'),
              subtitle: Text(status),
            ),
          ),

          FilledButton.icon(
            onPressed: scanning ? stopSearch : startSearch,
            icon: Icon(
              scanning ? Icons.stop : Icons.bluetooth_searching,
            ),
            label: Text(
              scanning
                  ? 'Zatrzymaj wyszukiwanie'
                  : 'Wyszukaj urządzenia',
            ),
          ),

          if (devices.isNotEmpty) ...[
            sectionTitle('Znalezione urządzenia'),
            ...devices.map(deviceTile),
          ],

          sectionTitle('Sparowane urządzenia'),

          if (pairedDevices.isEmpty)
            const Card(
              child: ListTile(
                title: Text('Brak sparowanych urządzeń'),
              ),
            )
          else
            ...pairedDevices.map(deviceTile),

          OutlinedButton.icon(
            onPressed: refreshPairedDevices,
            icon: const Icon(Icons.refresh),
            label: const Text('Odśwież urządzenia'),
          ),

          OutlinedButton.icon(
            onPressed: openBluetoothSettings,
            icon: const Icon(Icons.settings),
            label: const Text('Ustawienia Bluetooth i audio'),
          ),

          sectionTitle('Sterowanie muzyką'),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(
                    Icons.music_note,
                    color: accent,
                    size: 40,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Odtwarzanie muzyki',
                    style: TextStyle(fontSize: 18),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        iconSize: 38,
                        onPressed: previousTrack,
                        icon: const Icon(Icons.skip_previous),
                      ),
                      IconButton.filled(
                        iconSize: 42,
                        onPressed: playPause,
                        icon: const Icon(Icons.play_arrow),
                      ),
                      IconButton(
                        iconSize: 38,
                        onPressed: nextTrack,
                        icon: const Icon(Icons.skip_next),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: requestMusicAccess,
                    icon: const Icon(Icons.notifications_active),
                    label: const Text(
                      'Włącz sterowanie muzyką',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          const Center(
            child: Text(
              'SoundLink 1.0.0',
              style: TextStyle(color: Colors.white38),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
