import 'package:flutter/material.dart';
import 'package:flutter_med_admin/views/opdinfoscreen.dart';

class DepartmentScreen extends StatelessWidget {
  const DepartmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final departments = [
      {"name": "General", "icon": Icons.local_hospital, "description": "General medical care"},
      {"name": "Pediatrics", "icon": Icons.child_care, "description": "Medical care for children"},
      {"name": "Dental", "icon": Icons.medical_services, "description": "Dental health services"},
      {"name": "Surgery", "icon": Icons.healing, "description": "Surgical procedures"},
      {"name": "Dermatology", "icon": Icons.spa, "description": "Skin health services"},
      {"name": "Eye", "icon": Icons.visibility, "description": "Eye care and vision services"},
      {"name": "Cardiology", "icon": Icons.favorite, "description": "Heart health services"},
      {"name": "Orthopedics", "icon": Icons.accessibility_new, "description": "Bone and joint health services"},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Select Department",style: TextStyle(fontWeight: FontWeight.bold),), centerTitle: true),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff11998e), Color(0xff38ef7d)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.builder(
            itemCount: departments.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemBuilder: (context, index) {
              final dept = departments[index];

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          Opdinfoscreen(departmentName: dept["name"] as String),
                    ),
                  );
                },
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        dept["icon"] as IconData,
                        size: 50,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        dept["name"] as String,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      
                      ),
                        Text(
                        dept["description"] as String,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
