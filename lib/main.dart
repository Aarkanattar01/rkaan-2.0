import 'package:flutter/material.dart';

void main() {
  runApp(const RkaanApp());
}

class RkaanApp extends StatelessWidget {
  const RkaanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RKAAN 2.0',
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const RkaanHome(),
    );
  }
}

class RkaanHome extends StatefulWidget {
  const RkaanHome({super.key});

  @override
  State<RkaanHome> createState() => _RkaanHomeState();
}

class _RkaanHomeState extends State<RkaanHome> {
  int selectedIndex = 0;

  final List<String> titles = [
    'Dashboard',
    'Live Detection',
    'Missed Rides',
    'Accepted Rides',
    'Settings',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      _emptyPage(
        Icons.radar,
        'Live Ride Detection',
        'Detected ride offers will appear here.',
      ),
      _emptyPage(
        Icons.cancel_outlined,
        'Missed Rides',
        'Every detected offer will be recorded here, regardless of fare.',
      ),
      _emptyPage(
        Icons.check_circle_outline,
        'Accepted Rides',
        'Confirmed accepted rides will appear here.',
      ),
      _emptyPage(
        Icons.settings,
        'Settings',
        'Fare limits and monitoring preferences will be available here.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('RKAAN 2.0'),
        centerTitle: true,
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.radar),
            label: 'Live',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Missed',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            label: 'Accepted',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _dashboard() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(
          Icons.electric_rickshaw,
          size: 75,
          color: Colors.green,
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'RKAAN 2.0',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 25),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.circle,
              color: Colors.orange,
            ),
            title: const Text('Monitoring Status'),
            subtitle: const Text('Not started'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.visibility),
            title: const Text('Screen Detection'),
            subtitle: const Text('Waiting for Android integration'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.currency_rupee),
            title: const Text('Fare Detection'),
            subtitle: const Text('Waiting for first detected fare'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Missed Rides'),
            subtitle: const Text('0 recorded'),
            onTap: () => setState(() => selectedIndex = 2),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Development mode: Automatic acceptance is not enabled.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.orange),
        ),
      ],
    );
  }

  Widget _emptyPage(IconData icon, String title, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 65, color: Colors.green),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
