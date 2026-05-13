import 'package:flutter_med_admin/models/queue_model.dart';

import '../services/queue_service.dart';

class QueueRepository {
  final QueueService service;

  QueueRepository(this.service);

  Future<QueueModel?> createQueue(String patientName, String department) async {
    final count = await service.getTodayQueueCount(department);

    final queueIndex = count + 1;

    final prefix = department[0].toUpperCase();

    final queueNumber = "$prefix${queueIndex.toString().padLeft(3, '0')}";

    final id = await service.createQueue(
      queueNumber: queueNumber,
      queueIndex: queueIndex,
      patientName: patientName,
      department: department,
    );

    return QueueModel(
      id: id,
      queueNumber: queueNumber,
      queueIndex: queueIndex,
      patientName: patientName,
      status: "waiting",
      department: department,
    );
  }

  Future<void> nextStatus(String queueId, String currentStatus) async {
    final next = switch (currentStatus) {
      'waiting' => 'in_progress',
      'in_progress' => 'done',
      _ => 'done',
    };

    await service.updateStatus(queueId, next);
  }
}
