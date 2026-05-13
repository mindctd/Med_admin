import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class NurseQrscannerscreen extends StatefulWidget {
  final String departmentName;
  const NurseQrscannerscreen({super.key, required this.departmentName});

  @override
  State<NurseQrscannerscreen> createState() => _NurseQrscannerscreenState();
}

class _NurseQrscannerscreenState extends State<NurseQrscannerscreen> {
  String? patientName;
  String? userRole;
  bool isScanned = false;
  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    setState(() {
      patientName = doc.data()?['username'];
      userRole = doc.data()?['role'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.departmentName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff11998e), Color(0xff38ef7d)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 30),

              /// Profile Card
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
                          backgroundColor: Colors.blue,
                          child: Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Text(
                          patientName ?? "Loading...",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          "Nurse",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
              
              Text(
                "Scroll down to scan patient's queue qr code",
                style: TextStyle(color: Colors.white, fontSize: 14
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                size: 30,
                color: Colors.white,
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 600,
                child: MobileScanner(
                  onDetect: (barcodeCapture) async {
                    if (isScanned) return;
                    isScanned = true;

                    final code = barcodeCapture.barcodes.first.rawValue;

                    if (code == null) return;

                    try {
                      final ref = FirebaseFirestore.instance
                          .collection('queues')
                          .doc(code);

                      final doc = await ref.get();

                      if (!doc.exists) {
                        throw Exception("ไม่พบคิว");
                      }

                      final data = doc.data()!;
                      final status = data['status'];
                      final department = data['department'];

                      // ✅ กันผิดแผนก
                      if (department != widget.departmentName) {
                        throw Exception("คนไข้ไม่ได้อยู่แผนกนี้");
                      }

                      String newStatus = status;

                      if (status == 'waiting') {
                        newStatus = 'in_progress';
                      } else if (status == 'in_progress') {
                        newStatus = 'done';

                        // ✅ เลื่อนคิว
                        await FirebaseFirestore.instance
                            .collection('departments')
                            .doc(department)
                            .update({'currentIndex': FieldValue.increment(1)});
                      } else {
                        throw Exception("เคสนี้เสร็จแล้ว");
                      }

                      await ref.update({
                        'status': newStatus,
                        'updatedAt': FieldValue.serverTimestamp(),
                      });

                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('สำเร็จ'),
                          content: Text('สถานะ: $newStatus'),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                isScanned = false;
                              },
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    } catch (e) {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Error'),
                          content: Text(e.toString()),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                isScanned = false;
                              },
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
