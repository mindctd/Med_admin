import 'package:flutter/material.dart';
import 'package:flutter_med_admin/models/queue_model.dart';
import 'package:qr_flutter/qr_flutter.dart';

class Qrdetailscreen extends StatefulWidget {
  final QueueModel queue;

  const Qrdetailscreen({
    super.key,
    required this.queue,
  });

  @override
  State<Qrdetailscreen> createState() => _QrdetailscreenState();
}

class _QrdetailscreenState extends State<Qrdetailscreen> {
  final GlobalKey qrKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Queue Details"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
  Color(0xff11998e),
      Color(0xff38ef7d),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [

            const SizedBox(height: 30),

            /// Patient Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    children: [

                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.green,
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Text(
                        widget.queue.patientName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        "Patient",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            /// Queue Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 15,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    children: [

                      const Icon(
                        Icons.local_hospital,
                        size: 40,
                        color: Colors.green,
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        "Queue Number",
                        style: TextStyle(
                          fontSize: 18,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        widget.queue.queueNumber,
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// QR Code
                      RepaintBoundary(
                        key: qrKey,
                        child: QrImageView(
                          data: widget.queue.queueNumber,
                          size: 220,
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        "Show this QR Code to hospital staff.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Spacer(),

          ],
        ),
      ),
    );
  }
}