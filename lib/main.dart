
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RkaanApp());
}

class RkaanApp extends StatelessWidget {
  const RkaanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RKAAN 2.0',
      debugShowCheckedModeBanner: false,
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

class RideOffer {
  final double fare;
  final String screenText;
  final String time;

  RideOffer({
    required this.fare,
    required this.screenText,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
        'fare': fare,
        'screenText': screenText,
        'time': time,
      };

  factory RideOffer.fromJson(Map<String, dynamic> json) {
    return RideOffer(
      fare: (json['fare'] as num).toDouble(),
      screenText: json['screenText']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
    );
  }
}

class RkaanHome extends StatefulWidget {
  const RkaanHome({super.key});

  @override
  State<RkaanHome> createState() => _RkaanHomeState();
}

class _RkaanHomeState extends State<RkaanHome> {
  static const EventChannel rideChannel =
      EventChannel('rkaan/ride_events');

  StreamSubscription? subscription;

  int selectedIndex = 0;
  bool monitoring = false;
  bool connected = false;

  double minFare = 0;
  double maxFare = 1000;

  List<RideOffer> detectedRides = [];
  List<RideOffer> missedRides = [];

  @override
  void initState() {
    super.initState();
    loadData();
    listenForRides();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final detected = prefs.getString('detected_rides') ?? '[]';
    final missed = prefs.getString('missed_rides') ?? '[]';

    if (!mounted) return;

    setState(() {
      detectedRides = (jsonDecode(detected) as List)
          .map((e) => RideOffer.fromJson(e))
          .toList();

      missedRides = (jsonDecode(missed) as List)
          .map((e) => RideOffer.fromJson(e))
          .toList();

      minFare = prefs.getDouble('min_fare') ?? 0;
      maxFare = prefs.getDouble('max_fare') ?? 1000;
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'detected_rides',
      jsonEncode(detectedRides.map((e) => e.toJson()).toList()),
    );

    await prefs.setString(
      'missed_rides',
      jsonEncode(missedRides.map((e) => e.toJson()).toList()),
    );

    await prefs.setDouble('min_fare', minFare);
    await prefs.setDouble('max_fare', maxFare);
  }

  void listenForRides() {
    subscription = rideChannel.receiveBroadcastStream().listen(
      (event) {
        if (event is! Map) return;

        final data = Map<String, dynamic>.from(event);
        final fare = double.tryParse(data['fare']?.toString() ?? '');

        if (fare == null || fare <= 0) return;

        final ride = RideOffer(
          fare: fare,
          screenText: data['screenText']?.toString() ?? '',
          time: DateTime.now().toString(),
        );

        if (!mounted) return;

        setState(() {
          connected = true;
          monitoring = true;
          detectedRides.insert(0, ride);
          missedRides.insert(0, ride);
        });

        saveData();
      },
      onError: (_) {
        if (!mounted) return;
        setState(() => connected = false);
      },
    );
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  Widget rideList(List<RideOffer> rides) {
    if (rides.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.radar, size: 65, color: Colors.green),
            SizedBox(height: 15),
            Text(
              'No rides detected yet',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              'Waiting for the detection service.',
              style: TextStyle(color: Colors.white60),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: rides.length,
      itemBuilder: (context, index) {
        final ride = rides[index];

        return Card(
          child: ListTile(
            leading: const Icon(
              Icons.electric_rickshaw,
              color: Colors.green,
              size: 32,
            ),
            title: Text(
              '₹${ride.fare.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              ride.screenText.isEmpty
                  ? 'Offer detected'
                  : ride.screenText,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      },
    );
  }

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Icon(
          Icons.electric_rickshaw,
          color: Colors.green,
          size: 75,
        ),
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
            leading: Icon(
              Icons.circle,
              color: monitoring ? Colors.green : Colors.orange,
            ),
            title: const Text('Monitoring Status'),
            subtitle: Text(
              monitoring ? 'Monitoring active' : 'Not started',
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.visibility),
            title: const Text('Screen Detection'),
            subtitle: Text(
              connected
                  ? 'Detection service connected'
                  : 'Waiting for Android detection service',
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.radar),
            title: const Text('Total Detected Offers'),
            trailing: Text('${detectedRides.length}'),
            onTap: () => setState(() => selectedIndex = 1),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Missed Rides'),
            trailing: Text('${missedRides.length}'),
            onTap: () => setState(() => selectedIndex = 2),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Automatic acceptance is disabled during detection testing.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.orange),
        ),
      ],
    );
  }

  Widget settingsPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Fare Settings',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 25),
        Text('Minimum fare: ₹${minFare.toStringAsFixed(0)}'),
        Slider(
          value: minFare,
          min: 0,
          max: 500,
          divisions: 50,
          onChanged: (value) {
            setState(() => minFare = value);
            saveData();
          },
        ),
        const SizedBox(height: 20),
        Text('Maximum fare: ₹${maxFare.toStringAsFixed(0)}'),
        Slider(
          value: maxFare,
          min: 100,
          max: 2000,
          divisions: 38,
          onChanged: (value) {
            setState(() => maxFare = value);
            saveData();
          },
        ),
        const SizedBox(height: 20),
        const Text(
          'All detected offers are recorded during testing.',
          style: TextStyle(color: Colors.white70),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      dashboard(),
      rideList(detectedRides),
      rideList(missedRides),
      settingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('RKAAN 2.0'),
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
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.radar),
            label: 'Detected',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Missed',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
