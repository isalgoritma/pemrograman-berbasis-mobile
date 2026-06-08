import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color _primaryGreen = Color(0xFF2D6A2D);
  static const Color _lightGreen = Color(0xFF4CAF50);
  static const Color _bgGreen = Color(0xFFEEF7EE);
  static const Color _cardGreen = Color(0xFFE8F5E8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              const SizedBox(height: 16),
              _buildGreeting(),
              const SizedBox(height: 16),
              _buildSiklusCard(),
              const SizedBox(height: 16),
              _buildKelolaSection(),
              const SizedBox(height: 16),
              _buildMenuGrid(),
              const SizedBox(height: 16),
              _buildTugasSection(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Top Bar ──────────────────────────────────────────────
  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Circu',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _lightGreen,
                  letterSpacing: 0.3,
                ),
              ),
              TextSpan(
                text: 'Farm',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _primaryGreen,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: const [
            Icon(Icons.camera_alt_outlined, color: _primaryGreen, size: 24),
            SizedBox(width: 16),
            Icon(Icons.notifications_outlined, color: _primaryGreen, size: 24),
            SizedBox(width: 16),
            Icon(Icons.person_outline, color: _primaryGreen, size: 24),
          ],
        ),
      ],
    );
  }

  // ── Greeting ─────────────────────────────────────────────
  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Halo, Pengguna!',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 2),
        Text(
          'Mulai siklus hijaumu hari ini...',
          style: TextStyle(fontSize: 13, color: Color(0xFF888888)),
        ),
      ],
    );
  }

  // ── Ringkasan Siklus ─────────────────────────────────────
  Widget _buildSiklusCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardGreen,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFFB5D5B5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Siklus Anda',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildSiklusItem(
                imagePath: 'assets/icons/limbah.png',
                label: 'Limbah Hari Ini',
                value: '000 Kg',
                subtitle: 'Input Terakhir: Kemarin',
              ),
              const SizedBox(width: 8),
              _buildSiklusItem(
                imagePath: 'assets/icons/estimasi.png',
                label: 'Estimasi Pupuk',
                value: '000 Kg',
                subtitle: 'Dapat dihasilkan',
              ),
              const SizedBox(width: 8),
              _buildSiklusItem(
                imagePath: 'assets/icons/hasil.png',
                label: 'Hasil Tercatat',
                value: '000 Kg',
                subtitle: 'Bulan ini',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'Lihat Detail',
                  style: TextStyle(
                    fontSize: 12,
                    color: _lightGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 2),
                Icon(Icons.chevron_right, color: _lightGreen, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSiklusItem({
    required String imagePath,
    required String label,
    required String value,
    required String subtitle,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(imagePath, width: 32, height: 32, fit: BoxFit.contain),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.black87, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 9, color: Color(0xFF888888)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Kelola Section ───────────────────────────────────────
  Widget _buildKelolaSection() {
    return Row(
      children: const [
        Text(
          'Kelola Siklusmu',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          ' >',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: _lightGreen,
          ),
        ),
      ],
    );
  }

  // ── Menu Grid ────────────────────────────────────────────
  Widget _buildMenuGrid() {
    final menus = [
      {
        'title': 'Manajemen Siklus',
        'subtitle': 'Catat limbah harian, temukan ...',
      },
      {
        'title': 'Monitoring Produksi',
        'subtitle': 'Catat hasil produksi yang kam ...',
      },
      {
        'title': 'Edukasi & Informasi',
        'subtitle': 'Pelajari panduan, informasi ber ...',
      },
      {
        'title': 'Berbagi & Tukar',
        'subtitle': 'Berbagi hasil produksi dan tuk ...',
      },
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: menus.map((menu) => _buildMenuCard(menu)).toList(),
    );
  }

  Widget _buildMenuCard(Map<String, String> menu) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFFB5D5B5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            menu['title']!,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            menu['subtitle']!,
            style: const TextStyle(fontSize: 11, color: Color(0xFF888888)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ── Tugas Hari Ini ───────────────────────────────────────
  Widget _buildTugasSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tugas Hari Ini',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Color(0xFFB5D5B5), width: 1),
          ),
          child: Column(
            children: [
              _buildTugasItem(
                icon: Icons.check_circle,
                iconColor: _lightGreen,
                title: 'Input limbah organik',
                subtitle: 'Jangan lupa catat limbah harianmu',
                done: true,
              ),
              _buildDivider(),
              _buildTugasItem(
                icon: Icons.radio_button_unchecked,
                iconColor: Colors.grey,
                title: 'Cek kompos / pakan yang sudah dibuat',
                subtitle: 'Pastikan proses berjalan dengan baik',
                done: false,
              ),
              _buildDivider(),
              _buildTugasItem(
                icon: Icons.radio_button_unchecked,
                iconColor: Colors.grey,
                title: 'Siram tanamanmu',
                subtitle: 'Waktu terbaik menyiram di sore hari',
                done: false,
              ),
              _buildDivider(),
              _buildTugasItem(
                icon: Icons.notifications,
                iconColor: _lightGreen,
                title: 'Pengingat aktif',
                subtitle: 'Kami akan mengingatkanmu!',
                done: false,
                highlight: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTugasItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool done,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: highlight ? _bgGreen : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: done ? Colors.black87 : Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF888888)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, color: Color(0xFFEEEEEE), indent: 14, endIndent: 14);
  }

  // ── Bottom Navigation ────────────────────────────────────
  Widget _buildBottomNav() {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_filled, active: true),
          _buildNavItem(Icons.refresh_rounded),
          _buildNavItem(Icons.swap_vert_circle_outlined),
          _buildNavItem(Icons.bar_chart),
          _buildNavItem(Icons.menu_book_outlined),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, {bool active = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: active ? _primaryGreen : const Color(0xFF888888), size: 26),
        if (active)
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: _primaryGreen,
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
  }
}