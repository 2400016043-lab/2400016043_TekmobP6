// lib/pages/home_page.dart

import 'package:flutter/material.dart';
import 'tambah_laporan_page.dart';
import 'riwayat_laporan_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    TambahLaporanPage(),
    RiwayatLaporanPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFBBDEFB),
          elevation: 0,
          height: 64,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline_rounded),
              selectedIcon:
                  Icon(Icons.add_circle_rounded, color: Color(0xFF1565C0)),
              label: 'Buat Laporan',
            ),
            NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon:
                  Icon(Icons.list_alt_rounded, color: Color(0xFF1565C0)),
              label: 'Riwayat',
            ),
          ],
        ),
      ),
    );
  }
}