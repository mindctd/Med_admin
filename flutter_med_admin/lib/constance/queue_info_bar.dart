import 'package:flutter/material.dart';

class QueueInfoBar extends StatelessWidget {
  final int currentQueue;
  final int myQueue;

  const QueueInfoBar({
    super.key,
    required this.currentQueue,
    required this.myQueue,
  });

  int getRemainingQueue() {
    int remaining = myQueue - currentQueue;
    return remaining < 0 ? 0 : remaining;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            blurRadius: 6,
            color: Colors.black12,
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _infoItem("Current", currentQueue.toString()),
          _infoItem("My Queue", myQueue.toString()),
          _infoItem("Remaining", getRemainingQueue().toString()),
        ],
      ),
    );
  }

  Widget _infoItem(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}