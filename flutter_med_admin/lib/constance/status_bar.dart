import 'package:flutter/material.dart';

class QueueStatusBar extends StatelessWidget {
  final String status;

  const QueueStatusBar({super.key, required this.status});

  int getCurrentStep() {
    switch (status) {
      case "waiting":
        return 0;
      case "in_progress":
        return 1;
      case "done":
        return 2;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    int step = getCurrentStep();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          _buildStep("Waiting", 0, step),
          _buildLine(step >= 1),
          _buildStep("In Progress", 1, step),
          _buildLine(step >= 2),
          _buildStep("Completed", 2, step),
        ],
      ),
    );
  }

  Widget _buildStep(String title, int index, int currentStep) {
    bool done = currentStep > index;
    bool active = currentStep == index;

    Color color = done || active ? Colors.black : Colors.black;

    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: done ? Colors.green : Colors.white,
            border: Border.all(color: color, width: 2),
            shape: BoxShape.circle,
          ),
          child: done
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : active
                  ? Container(
                      margin: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(fontSize: 12, color: color),
        )
      ],
    );
  }

  Widget _buildLine(bool active) {
    return Expanded(
      child: Container(
        height: 2,
        color: active ? Colors.green : Colors.grey.shade300,
      ),
    );
  }
}