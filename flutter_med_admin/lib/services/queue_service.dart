import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class QueueService {
  final _db = FirebaseFirestore.instance;

Future<int> getTodayQueueCount(String department) async {
  final today = DateTime.now();
  final start = DateTime(today.year, today.month, today.day);

  final snapshot = await _db
      .collection('queues')
      .where('department', isEqualTo: department)
      .where('createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(start))
      .get();

  return snapshot.size;
}

Future<String> createQueue({
  required String queueNumber,
  required int queueIndex,
  required String patientName,
  required String department, 
}) async {
  // ดึง FCM Token ของเครื่องคนไข้
    final fcmToken = await FirebaseMessaging.instance.getToken();
  final doc = _db.collection('queues').doc();

  await doc.set({
    'queueNumber': queueNumber,
    'queueIndex': queueIndex,
    'patientName': patientName,
    'department': department, 
    'status': 'waiting',
    'createdAt': Timestamp.now(),
    'fcmToken': fcmToken, 
  });

  return doc.id;
}

  Future<void> updateStatus(String queueId, String status) async {
    await _db.collection('queues').doc(queueId).update({
      'status': status,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<DocumentSnapshot> getQueue(String queueId) {
    return _db.collection('queues').doc(queueId).get();
  }
}
