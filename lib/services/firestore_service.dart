import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pbm_projek/models/exchange_request_model.dart';
import 'package:pbm_projek/models/notification_model.dart';
import 'package:pbm_projek/models/post_model.dart';
import '../models/waste_log_model.dart';
import '../models/production_result_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _wasteLogsCollection => _db.collection('waste_logs');
  CollectionReference get _productionResultsCollection => _db.collection('production_results');
  
  get _firestore => null;


  /// Simpan input limbah baru
  Future<String> saveWasteLog(WasteLog wasteLog) async {
    try {
      final docRef = await _wasteLogsCollection.add(wasteLog.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal menyimpan data limbah: $e');
    }
  }

  /// Ambil semua input limbah user
  Future<List<WasteLog>> getWasteLogs(String userId) async {
    try {
      final querySnapshot = await _wasteLogsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('tanggal', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        return WasteLog.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data limbah: $e');
    }
  }

  /// Ambil input limbah berdasarkan rentang tanggal
  Future<List<WasteLog>> getWasteLogsByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final querySnapshot = await _wasteLogsCollection
          .where('userId', isEqualTo: userId)
          .where('tanggal', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('tanggal', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('tanggal', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        return WasteLog.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data limbah: $e');
    }
  }

  /// Ambil input limbah hari ini
  Future<List<WasteLog>> getWasteLogsToday(String userId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return getWasteLogsByDateRange(
      userId: userId,
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  /// Ambil input limbah minggu ini
  Future<List<WasteLog>> getWasteLogsThisWeek(String userId) async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endOfWeekDate = startOfWeekDate.add(const Duration(days: 7));

    return getWasteLogsByDateRange(
      userId: userId,
      startDate: startOfWeekDate,
      endDate: endOfWeekDate,
    );
  }

  /// Ambil input limbah bulan ini
  Future<List<WasteLog>> getWasteLogsThisMonth(String userId) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 1);

    return getWasteLogsByDateRange(
      userId: userId,
      startDate: startOfMonth,
      endDate: endOfMonth,
    );
  }

  /// Hapus input limbah
  Future<void> deleteWasteLog(String wasteLogId) async {
    try {
      await _wasteLogsCollection.doc(wasteLogId).delete();
    } catch (e) {
      throw Exception('Gagal menghapus data limbah: $e');
    }
  }

  /// Simpan hasil produksi baru
  Future<String> saveProductionResult(ProductionResult result) async {
    try {
      final docRef = await _productionResultsCollection.add(result.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal menyimpan hasil produksi: $e');
    }
  }

  /// Ambil semua hasil produksi user
Future<List<ProductionResult>> getProductionResults(String userId) async {
  try {
    final querySnapshot = await _productionResultsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('tanggal', descending: true)
        .get();

    return querySnapshot.docs.map((doc) {
      return ProductionResult.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }).toList();
  } catch (e) {
    throw Exception('Gagal mengambil hasil produksi: $e');
  }
}

  /// Ambil hasil produksi berdasarkan rentang tanggal
  Future<List<ProductionResult>> getProductionResultsByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final querySnapshot = await _productionResultsCollection
          .where('userId', isEqualTo: userId)
          .where('tanggal', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('tanggal', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('tanggal', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        return ProductionResult.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil hasil produksi: $e');
    }
  }

  /// Ambil hasil produksi bulan ini
  Future<List<ProductionResult>> getProductionResultsThisMonth(String userId) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 1);

    return getProductionResultsByDateRange(
      userId: userId,
      startDate: startOfMonth,
      endDate: endOfMonth,
    );
  }

  /// Hapus hasil produksi
  Future<void> deleteProductionResult(String resultId) async {
    try {
      await _productionResultsCollection.doc(resultId).delete();
    } catch (e) {
      throw Exception('Gagal menghapus hasil produksi: $e');
    }
  }

  /// Hitung total berat limbah dalam rentang tanggal
  Future<double> getTotalWasteWeight({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final logs = await getWasteLogsByDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );

    double total = 0.0;
    for (var log in logs) {
      total += log.berat;
    }

    return total;
  }

  /// Hitung total hasil produksi per jenis dalam rentang tanggal
  Future<Map<String, double>> getTotalProductionByJenis({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final results = await getProductionResultsByDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );

    final Map<String, double> totalByJenis = {};
    for (var result in results) {
      totalByJenis[result.jenisHasil] = (totalByJenis[result.jenisHasil] ?? 0) + result.jumlah;
    }

    return totalByJenis;
  }

  /// Cari jenis hasil produksi terbanyak
  Future<String?> getMostProducedJenis({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final totalByJenis = await getTotalProductionByJenis(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );

    if (totalByJenis.isEmpty) return null;

    return totalByJenis.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  /// Hitung jumlah siklus aktif (jumlah hari ada input limbah)
  Future<int> getActiveCycleCount({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final logs = await getWasteLogsByDateRange(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );

    // Hitung jumlah tanggal unik
    final uniqueDates = logs.map((log) {
      return DateTime(log.tanggal.year, log.tanggal.month, log.tanggal.day);
    }).toSet();

    return uniqueDates.length;
  }

  /// Buat postingan baru
  Future<String> createPost(PostModel post) async {
    try {
      final docRef = await _db.collection('posts').add(post.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal membuat postingan: $e');
    }
  }

  /// Ambil semua postingan
  Future<List<PostModel>> getPosts({String? filterTipe}) async {
    try {
      Query query = _db.collection('posts')
          .orderBy('createdAt', descending: true);  // ← HAPUS where status

      if (filterTipe != null && filterTipe.isNotEmpty) {
        query = query.where('tipe', isEqualTo: filterTipe);
      }

      final querySnapshot = await query.get();
      return querySnapshot.docs.map((doc) {
        return PostModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil postingan: $e');
    }
  }

  /// Hapus postingan
  Future<void> deletePost(String postId) async {
    try {
      await _firestore.collection('posts').doc(postId).delete();
    } catch (e) {
      print('❌ [DELETE POST] Error: $e');
      throw Exception('Gagal hapus postingan: $e');
    }
  }

  /// Update postingan
  Future<void> updatePost(String postId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('posts').doc(postId).update(data);
    } catch (e) {
      print('[UPDATE POST] Error: $e');
      throw Exception('Gagal update postingan: $e');
    }
  }

  /// Ambil detail postingan
  Future<PostModel?> getPostById(String postId) async {
    try {
      final doc = await _db.collection('posts').doc(postId).get();
      if (doc.exists) {
        return PostModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Gagal mengambil detail postingan: $e');
    }
  }

  /// Ajukan permintaan tukar
  Future<String> createExchangeRequest(ExchangeRequestModel request) async {
    try {
      final docRef = await _db.collection('exchange_requests').add(request.toMap());
      
      // Update status post menjadi "menunggu"
      await _db.collection('posts').doc(request.postId).update({
        'status': 'menunggu',
      });
      
      // Buat notifikasi untuk pemilik post
      await createNotification(NotificationModel(
        userId: request.toUserId,
        type: 'exchange_request',
        title: 'Permintaan Tukar',
        message: 'Ada yang tertarik dengan ${request.pesan.substring(0, request.pesan.length > 50 ? 50 : request.pesan.length)}...',
        data: {'requestId': docRef.id, 'postId': request.postId},
      ));
      
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal mengajukan permintaan: $e');
    }
  }

  /// Update status permintaan (approve/reject)
  Future<void> updateRequestStatus(String requestId, String status) async {
    try {
      await _db.collection('exchange_requests').doc(requestId).update({
        'status': status,
      });

      // Ambil data request
      final doc = await _db.collection('exchange_requests').doc(requestId).get();
      final request = ExchangeRequestModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);

      // Update status post
      if (status == 'approved') {
        await _db.collection('posts').doc(request.postId).update({
          'status': 'selesai',
        });

        // Notifikasi ke user yang request: disetujui
        await createNotification(NotificationModel(
          userId: request.fromUserId,
          type: 'approved',
          title: 'Permintaan Disetujui',
          message: 'Pemilik menyetujui permintaan tukar Anda',
          data: {'requestId': requestId, 'postId': request.postId},
        ));
      } else if (status == 'rejected') {
        await _db.collection('posts').doc(request.postId).update({
          'status': 'tersedia',
        });

        // Notifikasi ke user yang request: ditolak
        await createNotification(NotificationModel(
          userId: request.fromUserId,
          type: 'rejected',
          title: 'Permintaan Ditolak',
          message: 'Pemilik menolak permintaan tukar Anda',
          data: {'requestId': requestId, 'postId': request.postId},
        ));
      }
    } catch (e) {
      throw Exception('Gagal update status: $e');
    }
  }

  /// Ambil request untuk post tertentu
  Future<List<ExchangeRequestModel>> getRequestsForPost(String postId) async {
    try {
      final querySnapshot = await _db.collection('exchange_requests')
          .where('postId', isEqualTo: postId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        // ignore: unnecessary_cast
        return ExchangeRequestModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil request: $e');
    }
  }

  /// Buat notifikasi baru
  Future<void> createNotification(NotificationModel notification) async {
    try {
      await _db.collection('notifications').add(notification.toMap());
    } catch (e) {
      throw Exception('Gagal membuat notifikasi: $e');
    }
  }

  /// Ambil notifikasi user
  Future<List<NotificationModel>> getNotifications(String userId) async {
    try {
      final querySnapshot = await _db.collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      return querySnapshot.docs.map((doc) {
        // ignore: unnecessary_cast
        return NotificationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil notifikasi: $e');
    }
  }

  /// Tandai notifikasi sebagai sudah dibaca
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _db.collection('notifications').doc(notificationId).update({
        'isRead': true,
      });
    } catch (e) {
      throw Exception('Gagal update notifikasi: $e');
    }
  }

  Future<String> getUsername(String userId) async {
    try {
      final doc = await _db.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return data['username'] ?? userId.substring(0, 8);
      }
      return userId.substring(0, 8);
    } catch (e) {
      return userId.substring(0, 8);
    }
  }

  /// Hitung jumlah notifikasi belum dibaca
  Future<int> getUnreadNotificationCount(String userId) async {
    try {
      final querySnapshot = await _db.collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      return querySnapshot.size;
    } catch (e) {
      return 0;
    }
  }
}