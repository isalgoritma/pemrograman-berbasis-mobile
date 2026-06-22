import 'package:flutter/material.dart';
import 'package:pbm_projek/widgets/bottom_nav.dart';
import 'package:pbm_projek/services/firestore_service.dart';
import 'package:pbm_projek/models/waste_log_model.dart';
import 'package:pbm_projek/widgets/riwayat_modal.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pbm_projek/services/auth_service.dart';
import 'package:pbm_projek/screens/auth/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  bool _isLoading = true;
  
  String _userName = 'Pengguna';
  String _userId = '';
  
  double _hariIni = 0;
  double _mingguIni = 0;
  double _bulanIni = 0;
  int _unreadCount = 0;

  final List<Map<String, dynamic>> _tasks = [
    {'title': 'Input limbah organik', 'subtitle': 'Jangan lupa catat limbah harianmu', 'done': false},
    {'title': 'Cek kompos / pakan yang sudah dibuat', 'subtitle': 'Pastikan proses berjalan dengan baik', 'done': false},
    {'title': 'Siram tanamanmu', 'subtitle': 'Waktu terbaik menyiram di sore hari', 'done': false},
  ];

  static const Color _primaryGreen = Color(0xFF2D6A2D);
  static const Color _lightGreen = Color(0xFF4CAF50);
  static const Color _bgGreen = Color(0xFFEEF7EE);
  static const Color _cardGreen = Color(0xFFE8F5E8);

  @override
  void initState() {
    super.initState();
    _initializeData();  // ✅ GANTI: Pakai sequential loading
  }

  // ✅ SEQUENTIAL LOADING - Load user dulu, baru yang lain
  Future<void> _initializeData() async {
    // 1. Load user data DULU
    await _loadUserData();
    
    // 2. Kalau user berhasil load, load data lainnya
    if (_userId.isNotEmpty) {
      await Future.wait([
        _loadRingkasanData(),
        _loadUnreadCount(),
      ]);
    } else {
      // User tidak login, redirect
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      print('🔵 Current user: ${user?.uid}');
      
      if (user == null) {
        print('❌ User tidak login');
        return;
      }

      setState(() {
        _userId = user.uid;
      });
      
      print('📥 Loading data untuk user: ${user.uid}');
      
      final userData = await _authService.getUserData(user.uid);
      print('📥 Data diterima: $userData');
      
      if (userData != null && mounted) {
        setState(() {
          _userName = userData['username'] ?? 'Pengguna';
        });
      } else {
        print('⚠️ Data user null, pakai default');
      }
    } catch (e) {
      print('❌ Error loading user data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal load data user: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _loadRingkasanData() async {
    // ✅ HAPUS fallback 'user123'
    if (_userId.isEmpty) {
      print('⚠️ User ID kosong, skip load ringkasan');
      setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final now = DateTime.now();

      final startHariIni = DateTime(now.year, now.month, now.day);
      final endHariIni = startHariIni.add(const Duration(days: 1));
      final totalHariIni = await _firestoreService.getTotalWasteWeight(
        userId: _userId,  // ✅ Pakai userId asli
        startDate: startHariIni,
        endDate: endHariIni,
      );

      final startMingguIni = now.subtract(Duration(days: now.weekday - 1));
      final startMingguIniDate = DateTime(startMingguIni.year, startMingguIni.month, startMingguIni.day);
      final endMingguIniDate = startMingguIniDate.add(const Duration(days: 7));
      final totalMingguIni = await _firestoreService.getTotalWasteWeight(
        userId: _userId,  // ✅ Pakai userId asli
        startDate: startMingguIniDate,
        endDate: endMingguIniDate,
      );

      final startBulanIni = DateTime(now.year, now.month, 1);
      final endBulanIni = DateTime(now.year, now.month + 1, 1);
      final totalBulanIni = await _firestoreService.getTotalWasteWeight(
        userId: _userId,  // ✅ Pakai userId asli
        startDate: startBulanIni,
        endDate: endBulanIni,
      );

      if (mounted) {
        setState(() {
          _hariIni = totalHariIni;
          _mingguIni = totalMingguIni;
          _bulanIni = totalBulanIni;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('ERROR LOAD RINGKASAN: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadUnreadCount() async {
    // ✅ HAPUS fallback 'user123'
    if (_userId.isEmpty) return;
    
    try {
      final count = await _firestoreService.getUnreadNotificationCount(_userId);
      if (mounted) {
        setState(() {
          _unreadCount = count;
        });
      }
    } catch (e) {
      print('Error load unread count: $e');
    }
  }

  String _formatBerat(double berat) {
    if (berat == 0) return '000 Kg';
    return '${berat.toStringAsFixed(2)} Kg';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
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
              _buildKelolaSection(context),
              const SizedBox(height: 16),
              _buildMenuGrid(context),
              const SizedBox(height: 16),
              _buildTugasSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Circu',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: _lightGreen, letterSpacing: 0.3),
              ),
              TextSpan(
                text: 'Farm',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: _primaryGreen, letterSpacing: 0.3),
              ),
            ],
          ),
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, '/notification');
              },
              child: Stack(
                children: [
                  const Icon(Icons.notifications_outlined, color: _primaryGreen, size: 24),
                  if (_unreadCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '$_unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, '/profile');
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _bgGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: _primaryGreen,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Halo, $_userName!',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Mulai siklus hijaumu hari ini...',
          style: TextStyle(fontSize: 13, color: Color(0xFF888888)),
        ),
      ],
    );
  }

  Widget _buildSiklusCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardGreen,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB5D5B5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ringkasan Siklus Anda', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
          const SizedBox(height: 12),
          _isLoading
              ? const Row(
                  children: [
                    Expanded(child: _LoadingCard()),
                    SizedBox(width: 8),
                    Expanded(child: _LoadingCard()),
                    SizedBox(width: 8),
                    Expanded(child: _LoadingCard()),
                  ],
                )
              : Row(
                  children: [
                    _buildMiniCard('Hari Ini', _formatBerat(_hariIni)),
                    const SizedBox(width: 8),
                    _buildMiniCard('Minggu Ini', _formatBerat(_mingguIni)),
                    const SizedBox(width: 8),
                    _buildMiniCard('Bulan Ini', _formatBerat(_bulanIni)),
                  ],
                ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => const RiwayatModal(),
                );
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Lihat Detail', style: TextStyle(fontSize: 12, color: _lightGreen, fontWeight: FontWeight.w600)),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right, color: _lightGreen, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKelolaSection(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/input-limbah'),
      child: const Row(
        children: [
          Text('Kelola Siklusmu', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
          Text(' >', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: _lightGreen)),
        ],
      ),
    );
  }

  Widget _buildMenuGrid(BuildContext context) {
    final menus = [
      {'title': 'Manajemen Siklus', 'subtitle': 'Catat limbah harian, temukan ...', 'route': '/input-limbah'},
      {'title': 'Monitoring Produksi', 'subtitle': 'Catat hasil produksi yang kam ...', 'route': '/monitoring'},
      {'title': 'Edukasi & Informasi', 'subtitle': 'Pelajari panduan, informasi ber ...', 'route': '/education'},
      {'title': 'Berbagi & Tukar', 'subtitle': 'Berbagi hasil produksi dan tuk ...', 'route': '/sharing'},
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: menus.map((menu) => _buildMenuCard(context, menu)).toList(),
    );
  }

  Widget _buildMenuCard(BuildContext context, Map<String, dynamic> menu) {
    return GestureDetector(
      onTap: () {
        if (menu['route'] != null) {
          Navigator.pushNamed(context, menu['route']!);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fitur belum tersedia')),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFB5D5B5), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(menu['title']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87)),
            const SizedBox(height: 4),
            Text(
              menu['subtitle']!,
              style: const TextStyle(fontSize: 11, color: Color(0xFF888888)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTugasSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tugas Hari Ini', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFB5D5B5), width: 1),
          ),
          child: Column(
            children: [
              _buildTaskItem(0),
              _buildDivider(),
              _buildTaskItem(1),
              _buildDivider(),
              _buildTaskItem(2),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTaskItem(int index) {
    final task = _tasks[index];
    return GestureDetector(
      onTap: () => setState(() => task['done'] = !task['done']),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: task['done'] ? _bgGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              task['done'] ? Icons.check_circle : Icons.radio_button_unchecked,
              color: task['done'] ? Colors.blue : Colors.grey,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task['title'],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: task['done'] ? Colors.grey : Colors.black87,
                      decoration: task['done'] ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    task['subtitle'],
                    style: TextStyle(
                      fontSize: 11,
                      color: task['done'] ? Colors.grey[400] : const Color(0xFF888888),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, color: Color(0xFFEEEEEE), indent: 14, endIndent: 14);
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Text('', style: TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 4),
          Container(
            height: 16,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}