class QueueModel {
  final String id;
  final String queueNumber;
  final int queueIndex;
  final String patientName;
  final String status;
  final String department;

  QueueModel({
    required this.id,
    required this.queueNumber,
    required this.queueIndex,
    required this.patientName,
    required this.status,
    required this.department,
  });

  factory QueueModel.fromMap(String id, Map<String, dynamic> data) {
    return QueueModel(
      id: id,
      queueNumber: data['queueNumber'],
      queueIndex: data['queueIndex'],
      patientName: data['patientName'],
      status: data['status'],
      department: data['department'], 
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'queueNumber': queueNumber,
      'queueIndex': queueIndex,
      'patientName': patientName,
      'status': status,
      'department': department,
    };
  }
}