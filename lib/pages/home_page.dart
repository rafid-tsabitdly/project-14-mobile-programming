import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:project_mobile_programming/auth/auth_page.dart';
import 'package:project_mobile_programming/produk/list_product.dart';
import 'package:project_mobile_programming/pages/map_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Mengambil lebar layar untuk penyesuaian tampilan Web/Chrome
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Utama'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const AuthPage()),
                );
              }
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ), // IconButton
        ],
      ), // AppBar
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: 900,
            ), // Batas lebar di Chrome Web
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profil Singkat User
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.blue.shade100,
                  child: const Icon(Icons.person, size: 50, color: Colors.blue),
                ), // CircleAvatar
                const SizedBox(height: 16),
                Text(
                  'Selamat Datang, ${user?.displayName ?? user?.email ?? "User"}!',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ), // Text
                Text(
                  '${user?.email ?? "No email"}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ), // Text
                const SizedBox(height: 32),

                const Divider(),
                const SizedBox(height: 16),

                const Text(
                  'PILIHAN MENU APLIKASI',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Colors.grey,
                  ),
                ), // Text
                const SizedBox(height: 16),

                // Grid Menu Navigasi (Otomatis menyesuaikan Chrome Web / HP)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isWeb
                      ? 2
                      : 1, // Jika di Chrome Web jadi 2 kolom, jika di HP 1 kolom
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: isWeb ? 2.5 : 3,
                  children: [
                    // MENU 1: MANAJEMEN PRODUK
                    _buildMenuCard(
                      context,
                      title: 'Manajemen Produk',
                      subtitle: 'Lihat, tambah, edit, dan hapus stok produk',
                      icon: Icons.inventory_2,
                      color: Colors.blue,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProductListScreen(),
                          ),
                        );
                      },
                    ),

                    // MENU 2: NAVIGASI MAP
                    _buildMenuCard(
                      context,
                      title: 'Navigasi Peta (OSM)',
                      subtitle: 'Cari lokasi dan rute jalan via OpenStreetMap',
                      icon: Icons.map_outlined,
                      color: Colors.green,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MapDirectionScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ), // GridView
              ],
            ), // Column
          ), // Container
        ), // Center
      ), // SingleChildScrollView
    ); // Scaffold
  }

  // Widget Helper untuk membuat Card Menu yang responsif
  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ), // BoxDecoration
                child: Icon(icon, size: 36, color: color),
              ), // Container
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ), // Text
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ), // Text
                  ],
                ), // Column
              ), // Expanded
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
            ],
          ), // Row
        ), // Padding
      ), // InkWell
    ); // Card
  }
}
