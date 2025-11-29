import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/timing_model.dart';

class TimingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'busTimings';
  final String _documentId = 'hl19fxVROQiu46SeIwLE';

  Future<BusTimingModel?> getTimings() async {
    try {
      final doc =
          await _firestore.collection(_collectionName).doc(_documentId).get();
      if (doc.exists) {
        return BusTimingModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch timings: $e');
    }
  }

  Future<void> updateTimings(BusTimingModel timings) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(_documentId)
          .set(timings.toMap(), SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update timings: $e');
    }
  }
}
