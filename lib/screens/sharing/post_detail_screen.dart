import 'package:flutter/material.dart';
import 'package:pbm_projek/models/post_model.dart';
import 'package:pbm_projek/screens/sharing/exchange_request_modal.dart';
import 'package:pbm_projek/services/firestore_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pbm_projek/screens/sharing/edit_post_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';  // ✅ TAMBAHKAN

class PostDetailScreen extends StatefulWidget {
  final PostModel post;
  final String currentUserId;

  const PostDetailScreen({
    super.key,
    required this.post,
    required this.currentUserId,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  
  static const Color _primaryGreen = Color(0xFF2D6A2D);
  Future<String> _getUsername(String userId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        return data['username'] ?? userId.substring(0, 8);
      }
      return userId.substring(0, 8);
    } catch (e) {
      return userId.substring(0, 8);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOwnPost = widget.post.userId == widget.currentUserId;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primaryGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Postingan',
          style: TextStyle(
            color: _primaryGreen,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: isOwnPost
            ? [
                IconButton(
                  icon: const Icon(Icons.edit, color: _primaryGreen),
                  onPressed: () => _showEditDialog(),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _showDeleteDialog(),
                ),
              ]
            : [],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF7EE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  FutureBuilder<String>(
                    future: _getUsername(widget.post.userId),
                    builder: (context, snapshot) {
                      final username = snapshot.data ?? '...';
                      final firstLetter = username.isNotEmpty ? username[0].toUpperCase() : '?';
                      return CircleAvatar(
                        radius: 30,
                        backgroundColor: _primaryGreen,
                        child: Text(
                          firstLetter,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FutureBuilder<String>(
                          future: _getUsername(widget.post.userId),
                          builder: (context, snapshot) {
                            final username = snapshot.data ?? '...';
                            return Text(
                              username,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatTime(widget.post.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(widget.post.status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(widget.post.status),
                      style: TextStyle(
                        color: _getStatusTextColor(widget.post.status),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tipe Postingan
            _buildInfoSection(
              icon: Icons.category,
              title: 'Tipe',
              content: widget.post.tipe,
            ),
            const SizedBox(height: 12),

            // Nama Barang
            _buildInfoSection(
              icon: Icons.inventory_2,
              title: 'Nama Barang',
              content: widget.post.namaBarang,
            ),
            const SizedBox(height: 12),

            // Jumlah
            _buildInfoSection(
              icon: Icons.scale,
              title: 'Jumlah',
              content: widget.post.jumlahBarang,
            ),
            const SizedBox(height: 12),

            // Lokasi
            _buildInfoSection(
              icon: Icons.location_on,
              title: 'Lokasi',
              content: widget.post.lokasi,
            ),

            // ✅ TAMPILKAN FOTO JIKA ADA
            if (widget.post.fotoUrls.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text(
                'Foto Barang',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.post.fotoUrls.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 200,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _primaryGreen, width: 2),
                        image: DecorationImage(
                          image: NetworkImage(widget.post.fotoUrls[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 20),


            // Action Button
            if (!isOwnPost) ...[
              _buildActionButton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFB5D5B5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: _primaryGreen, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    if (widget.post.status == 'menunggu') {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.hourglass_empty),
          label: const Text(
            'MENUNGGU PERSETUJUAN',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[300],
            foregroundColor: Colors.grey[600],
          ),
        ),
      );
    } else if (widget.post.status == 'selesai') {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: () => _openWhatsApp(),
          icon: const Icon(Icons.phone),
          label: const Text(
            'HUBUNGI VIA WHATSAPP',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryGreen,
          ),
        ),
      );
    } else {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            showDialog(
              context: context,
              builder: (context) => ExchangeRequestModal(
                post: widget.post,
                currentUserId: widget.currentUserId,
              ),
            );
          },
          icon: const Icon(Icons.handshake),
          label: const Text(
            'MINTA TUKAR',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryGreen,
          ),
        ),
      );
    }
  }

  void _showEditDialog() {
    // ✅ Langsung navigate ke EditPostScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditPostScreen(post: widget.post),
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Postingan'),
        content: const Text('Apakah Anda yakin ingin menghapus postingan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firestoreService.deletePost(widget.post.id!);
                if (mounted) {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Back to previous screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Postingan berhasil dihapus'),
                      backgroundColor: _primaryGreen,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal menghapus: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Future<void> _openWhatsApp() async {
    final url = Uri.parse('https://wa.me/6281234567890');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'tersedia':
        return const Color(0xFFD4EDD4);
      case 'menunggu':
        return const Color(0xFFFFF3CD);
      case 'selesai':
        return const Color(0xFFD4EDD4);
      default:
        return Colors.grey[200]!;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'tersedia':
        return _primaryGreen;
      case 'menunggu':
        return const Color(0xFF856404);
      case 'selesai':
        return _primaryGreen;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'tersedia':
        return 'Tersedia';
      case 'menunggu':
        return 'Menunggu';
      case 'selesai':
        return 'Disetujui';
      default:
        return status;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit lalu';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} jam lalu';
    } else {
      return '${diff.inDays} hari lalu';
    }
  }
}