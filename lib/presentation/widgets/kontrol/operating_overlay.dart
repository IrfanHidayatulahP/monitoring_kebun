import 'package:flutter/material.dart';

class OperatingOverlay extends StatelessWidget {
  const OperatingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.15),
      child: const Center(
        child: Card(
          elevation: 4,
          shape: CircleBorder(),
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }
}
