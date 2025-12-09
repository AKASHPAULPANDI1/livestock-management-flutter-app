import 'package:flutter/material.dart';
import 'capture_screen_new.dart';

class CaptureInstructionsScreen extends StatelessWidget {
  // We need this callback to pass it to CaptureScreenNew, which uses it 
  // after image upload to switch the tab to Analysis.
  final Function(String) onNavigateToAnalysis;

  const CaptureInstructionsScreen({
    super.key, 
    required this.onNavigateToAnalysis
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "Capture Cow Image" /* [cite: 3] */,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),

              /// --- Instructions List ---
              Expanded(
                child: ListView(
                  children: [
                    InstructionCard(
                      icon: Icons.accessibility_new_rounded,
                      title: "1. Position the Cow" /* [cite: 5] */,
                      description:
                          "Ensure the cow is standing still on flat ground." /*  */,
                    ),
                    InstructionCard(
                      icon: Icons.crop_free_rounded,
                      title: "2. Maintain Distance" /* [cite: 7, 8] */,
                      description:
                          "Stand 3–5 meters away so the whole cow fits in frame." /*  */,
                    ),
                    InstructionCard(
                      icon: Icons.camera_alt_rounded,
                      title: "3. Required Angles" /* [cite: 9] */,
                      description:
                          "Capture clear side view and rear view without obstructions." /*  */,
                    ),
                    InstructionCard(
                      icon: Icons.wb_sunny_rounded,
                      title: "4. Proper Lighting" /* [cite: 11] */,
                      description:
                          "Use natural daylight and avoid shadows or backlight." /* [cite: 11] */,
                    ),
                    InstructionCard(
                      icon: Icons.image_rounded,
                      title: "5. Clean Background" /* [cite: 12] */,
                      description:
                          "Ensure the background is free of clutter or other animals." /* [cite: 13] */,
                    ),
                  ],
                ),
              ),

              /// --- Button ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to CaptureScreenNew, replacing the current screen
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CaptureScreenNew(
                          onNavigateToAnalysis: onNavigateToAnalysis,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A), // Green button
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 3,
                  ),
                  child: const Text(
                    "Start Capturing",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

/// --- Reusable Instruction Card Widget ---
class InstructionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const InstructionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey.shade100,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: Colors.black87),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}