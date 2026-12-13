import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:salahly/core/models/enums.dart';
import 'package:salahly/core/models/request_model.dart';
import 'package:salahly/core/models/technician_model.dart';

class TechnicianRepository {
  TechnicianRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  Stream<TechnicianModel?> watchTechnician(String uid) =>
      _db.doc('technicians/$uid').snapshots().map(
          (s) => s.exists ? TechnicianModel.fromMap(uid, s.data()!) : null);

  /// الطلبات اللي وصلتني ولسه pending. الـ query لازم تحتوي array-contains
  /// عشان الـ Rules توافق عليها.
  Stream<List<RequestModel>> watchIncoming(String uid) => _db
      .collection('requests')
      .where('candidateIds', arrayContains: uid)
      .where('status', isEqualTo: RequestStatus.pending.value)
      .snapshots()
      .map((q) => _parse(q).where((r) => !r.declinedBy.contains(uid)).toList());

  /// الطلبات اللي أنا الفني بتاعها. الترتيب في الكود لتجنب Composite Index حاليًا.
  Stream<List<RequestModel>> watchJobs(String uid) => _db
      .collection('requests')
      .where('technicianId', isEqualTo: uid)
      .snapshots()
      .map((q) {
        final list = _parse(q);
        list.sort((a, b) => (b.createdAt ?? DateTime.now())
            .compareTo(a.createdAt ?? DateTime.now()));
        return list;
      });

  Future<void> setOnline(String uid, bool online) =>
      _db.doc('technicians/$uid').update({'isOnline': online});

  List<RequestModel> _parse(QuerySnapshot<Map<String, dynamic>> q) {
    final out = <RequestModel>[];
    for (final d in q.docs) {
      try {
        out.add(RequestModel.fromMap(d.id, d.data()));
      } catch (e) {
        debugPrint('تخطي طلب غير صالح ${d.id}: $e');
      }
    }
    return out;
  }
}