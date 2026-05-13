import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_med_admin/models/queue_model.dart';
import 'package:flutter_med_admin/repositories/queue_repository.dart';
import 'package:flutter_med_admin/services/notification_service.dart';

class QueueViewModel extends ChangeNotifier {
  final QueueRepository repo;
  QueueViewModel(this.repo);

  bool loading = false;
  StreamSubscription? _queueListener;

  Future<QueueModel?> takeQueue(
    String patientName,
    String department,
  ) async {
    loading = true;
    notifyListeners();

    final queue = await repo.createQueue(patientName, department);

    loading = false;
    notifyListeners();

    if (queue != null) {
      _listenForUpcomingQueue(queue.queueIndex, queue.queueNumber);
    }

    return queue;
  }

  void _listenForUpcomingQueue(int myQueueIndex, String myQueueNumber) {
    final watchIndex = myQueueIndex - 3;
    if (watchIndex <= 0) return;

    _queueListener = FirebaseFirestore.instance
        .collection('queues')
        .where('queueIndex', isEqualTo: watchIndex)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.isEmpty) return;

      final status = snapshot.docs.first['status'];
      if (status == 'in_progress') { 
        FirebaseMessagingService.show(
          title: 'ใกล้ถึงคิวของคุณแล้ว!',
          body: 'คิว $myQueueNumber อีก 3 คิวจะถึงคุณแล้ว',
        );
        _queueListener?.cancel();
      }
    });
  }

  Future<void> scanQueue(String queueId, String status) async {
    await repo.nextStatus(queueId, status);
  }

  @override
  void dispose() {
    _queueListener?.cancel();
    super.dispose();
  }
}