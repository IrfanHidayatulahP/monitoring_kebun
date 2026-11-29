import 'package:flutter/material.dart';

class EmptyUserPlaceholder extends StatelessWidget {
  const EmptyUserPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 70, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            "Tidak ada data user di database.",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
