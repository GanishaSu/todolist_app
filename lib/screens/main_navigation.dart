import 'package:flutter/material.dart';
import 'package:todolist_app/screens/home_screen.dart';
import 'package:todolist_app/screens/calendar_screen.dart'; // File ini akan kita buat selanjutnya

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  // Daftar halaman/screen yang akan ditampilkan
  static const List<Widget> _pages = <Widget>[
    HomeScreen(),
    CalendarScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // gunakan IndexedStack agar state setiap halaman (posisi scroll, dll) tetap terjaga saat berpindah tab
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: Colors.orange.shade100,
        selectedItemColor: Colors.orange.shade800,
        unselectedItemColor: Colors.grey.shade600,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Tugas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Kalender',
          ),
        ],
      ),
    );
  }
}

