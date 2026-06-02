import 'package:flutter/material.dart';
import 'screens/map_screen.dart';
import 'screens/alerts_screen.dart';
import 'screens/info_screen.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.init();

  runApp(const MineSafeApp());
}

class MineSafeApp extends StatelessWidget {
  const MineSafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MineSafe Navigator',
      theme: ThemeData.dark(),
      home: const SplashScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  int currentIndex = 0;

  final List<Widget> screens = const [
    MapScreen(),
    AlertsScreen(),
    InfoScreen(),
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black,

      //HEADER
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,

        title: Row(
          children: [

            //LOGO
            Image.asset(
              'assets/images/logo.png',
              width: 60,
            ),

            const SizedBox(width: 14),

            //STILIZOVANI TEKST
            RichText(
              text: const TextSpan(
                children: [

                  TextSpan(
                    text: "Mine",

                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      letterSpacing: 1,
                    ),
                  ),

                  TextSpan(
                    text: "Safe",

                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      letterSpacing: 1,
                    ),
                  ),

                  TextSpan(
                    text: " Navigator",

                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      //ANIMACIJA TABOVA
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),

        transitionBuilder: (child, animation) {

          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },

        child: screens[currentIndex],
      ),

      //MODERNI NAVBAR
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.15),
              blurRadius: 12,
            ),
          ],
        ),

        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,

          currentIndex: currentIndex,

          selectedItemColor: Colors.red,
          unselectedItemColor: Colors.grey,

          type: BottomNavigationBarType.fixed,

          onTap: (index) {

            setState(() {
              currentIndex = index;
            });
          },

          items: const [

            BottomNavigationBarItem(
              icon: Icon(Icons.map),
              label: "Mapa",
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.warning_amber_rounded),
              label: "Upozorenja",
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.info_outline),
              label: "Info",
            ),
          ],
        ),
      ),
    );
  }
}