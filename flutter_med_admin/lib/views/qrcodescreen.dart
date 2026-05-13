import 'package:flutter/material.dart';
import 'package:flutter_med_admin/constance/queue_info_bar.dart';
import 'package:flutter_med_admin/constance/status_bar.dart';
import 'package:flutter_med_admin/models/queue_model.dart';
import 'package:flutter_med_admin/services/notification_service.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Qrcodescreen extends StatefulWidget {
  final QueueModel queue;

  const Qrcodescreen({super.key, required this.queue});

  @override
  State<Qrcodescreen> createState() => _QrcodescreenState();
}

class _QrcodescreenState extends State<Qrcodescreen> {
  final GlobalKey qrKey = GlobalKey();
  bool _notified = false; // ป้องกันแจ้งซ้ำ

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Queue QR Code",style: TextStyle(fontWeight: FontWeight.bold),),
        centerTitle: true,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff11998e), Color(0xff38ef7d)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Text(
                "Your Queue Number",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 10),
              Text(
                widget.queue.queueNumber,
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Card(
                  elevation: 15,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      children: [
                        const Icon(Icons.qr_code, size: 40, color: Colors.blue),
                        const SizedBox(height: 10),
                        const Text(
                          "Scan this QR Code",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        RepaintBoundary(
                          key: qrKey,
                          child: QrImageView(data: widget.queue.id, size: 220),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "Show this QR code to hospital staff for verification.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),

              // Stream คิวของตัวเอง — ได้ status realtime
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('queues')
                    .doc(widget.queue.id)
                    .snapshots(),
                builder: (context, queueSnapshot) {
                  if (!queueSnapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final queueData = queueSnapshot.data!.data() 
                      as Map<String, dynamic>;
                  final currentStatus = queueData['status'] ?? 'waiting';

                  // Stream department — ได้ currentIndex realtime
                  return StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('departments')
                        .doc(widget.queue.department)
                        .snapshots(),
                    builder: (context, deptSnapshot) {
                      if (!deptSnapshot.hasData) {
                        return const CircularProgressIndicator();
                      }

                      final deptData = deptSnapshot.data!.data() 
                          as Map<String, dynamic>;
                      final current = deptData['currentIndex'] ?? 1;
                      final myQueue = widget.queue.queueIndex;
                      final diff = myQueue - current;

                      // แจ้งเตือนเมื่ออีก 3 คิว
                      if (diff <= 3 && diff > 0 && !_notified) {
                        _notified = true;
                        FirebaseMessagingService.show(
                          title: 'ใกล้ถึงคิวของคุณแล้ว!',
                          body: 'คิว ${widget.queue.queueNumber} อีก $diff คิวจะถึงคุณแล้ว',
                        );
                      }

                      return Column(
                        children: [
                          QueueInfoBar(currentQueue: current, myQueue: myQueue),
                          QueueStatusBar(status: currentStatus), // realtime แล้ว
                        ],
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}