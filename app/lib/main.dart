import 'package:flutter/material.dart';

void main() => runApp(const ForeverTWE());

class ForeverTWE extends StatelessWidget {
  const ForeverTWE({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ForeverTWE',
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

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ForeverTWE',
          style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsPage())),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 25),
            const Center(
              child: Icon(Icons.headphones,
                size: 110, color: Color(0xFF55D6BE)),
            ),
            const SizedBox(height: 25),
            const Center(child: Text('Twoje słuchawki',
              style: TextStyle(fontSize: 27,
                fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            const Center(child: Text('Forever TWE-105 i inne Bluetooth',
              style: TextStyle(color: Colors.white60))),
            const SizedBox(height: 35),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bluetooth, color: Color(0xFF55D6BE)),
                title: const Text('Połączenie Bluetooth'),
                subtitle: const Text('Jeszcze nie połączono'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SearchPage())),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.battery_5_bar,
                  color: Color(0xFF55D6BE)),
                title: const Text('Poziom baterii'),
                subtitle: const Text('Dane niedostępne'),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: FilledButton.icon(
                onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SearchPage())),
                icon: const Icon(Icons.bluetooth_searching),
                label: const Text('Wyszukaj słuchawki'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Słuchawki Bluetooth')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bluetooth_searching,
                size: 85, color: Color(0xFF55D6BE)),
              SizedBox(height: 20),
              Text('Wyszukiwanie Bluetooth',
                style: TextStyle(fontSize: 22)),
              SizedBox(height: 12),
              Text('Moduł skanowania Bluetooth zostanie dodany w następnym etapie.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60)),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ustawienia')),
      body: const ListTile(
        leading: Icon(Icons.info_outline),
        title: Text('ForeverTWE'),
        subtitle: Text('Wersja 1.0.0'),
      ),
    );
  }
}
