import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:velobodia/ui/screens/ride/ride_screen.dart';
import 'package:velobodia/ui/screens/subscription/subscription_screen.dart';
import 'package:velobodia/ui/states/settings_state.dart';
import 'package:velobodia/ui/theme/theme.dart';

void mainCommon(List<SingleChildWidget> providers) {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: providers,
      child: MaterialApp(
        title: 'VeloBodia',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _currentIndex = 0;
  final List<Widget> _pages = <Widget>[
    const RideScreen(),
    const SubscriptionScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final AppSettingsState settingsState = context.read<AppSettingsState>();

    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: settingsState.accentColor,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.pedal_bike), label: 'Ride'),
          BottomNavigationBarItem(
            icon: Icon(Icons.monetization_on_outlined),
            label: 'Subscription',
          ),
        ],
      ),
    );
  }
}
