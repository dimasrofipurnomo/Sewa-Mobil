import 'package:flutter/material.dart';
import 'package:modul6_api/screens/auth/login_screen.dart';
import 'package:modul6_api/screens/car/car_list_screen.dart';
import 'package:modul6_api/screens/booking/booking_list_screen.dart';
import 'package:modul6_api/screens/profile_screen.dart';
import 'package:modul6_api/screens/admin/admin_dashboard_screen.dart';
import 'package:modul6_api/screens/admin/admin_booking_list_screen.dart';
import 'package:modul6_api/services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Luxury Car Rental',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9F9F9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.black,
          primary: Colors.black,
          secondary: const Color(0xFF5D5F5F),
          surface: Colors.white,
          onSurface: const Color(0xFF1A1C1C),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 0.5),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF3F3F4),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(100),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(100),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(100),
            borderSide: const BorderSide(color: Colors.black, width: 1),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 8,
          shadowColor: Colors.black.withOpacity(0.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      home: FutureBuilder<bool>(
        future: AuthService.isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.data == true) {
            return const MainNavigation();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  String _role = 'user';

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  Future<void> _checkRole() async {
    final role = await AuthService.getRole();
    setState(() => _role = role ?? 'user');
  }

  @override
  Widget build(BuildContext context) {
    // User Screens
    final List<Widget> userScreens = [
      const CarListScreen(), // Katalog
      const BookingListScreen(), // Riwayat
      const ProfileScreen(), // Profil
    ];

    // Admin Screens
    final List<Widget> adminScreens = [
      const CarListScreen(), // Katalog (CRUD Cars)
      const AdminBookingListScreen(), // Riwayat (All incoming booking validations)
      const ProfileScreen(), // Profil
    ];

    final screens = _role == 'admin' ? adminScreens : userScreens;

    return Scaffold(
      extendBody: true,
      body: screens[_selectedIndex < screens.length ? _selectedIndex : 0],
      bottomNavigationBar: SafeArea(
        top: false,
        bottom: true,
        child: Container(
          height: 75,
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.9),
            borderRadius: BorderRadius.circular(100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _role == 'admin' 
              ? _buildAdminNav() 
              : _buildUserNav(),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildUserNav() {
    return [
      _navItem(0, Icons.directions_car_outlined),
      _navItem(1, Icons.calendar_today_outlined),
      _navItem(2, Icons.person_outline),
    ];
  }

  List<Widget> _buildAdminNav() {
    return [
      _navItem(0, Icons.directions_car_outlined),
      _navItem(1, Icons.list_alt_outlined),
      _navItem(2, Icons.person_outline),
    ];
  }

  Widget _navItem(int index, IconData icon) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.black : Colors.white.withOpacity(0.6),
          size: 24,
        ),
      ),
    );
  }
}