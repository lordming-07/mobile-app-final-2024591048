import 'package:flutter/material.dart';

import '../constants.dart';

/// Shows the student's name, student ID and photo.
/// The photo file is assets/profile.jpg (declared in pubspec.yaml).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: Image.asset(
                  'assets/profile.jpg',
                  width: 140.0,
                  height: 140.0,
                  fit: BoxFit.cover,
                  // If the photo is missing, show an icon instead of crashing.
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.account_circle, size: 140.0),
                ),
              ),
              const SizedBox(height: 24.0),
              Text(studentName, style: textTheme.headlineSmall),
              const SizedBox(height: 8.0),
              Text('Student ID: $studentId', style: textTheme.titleMedium),
              const SizedBox(height: 24.0),
              Text(appName, style: textTheme.titleLarge),
              const SizedBox(height: 4.0),
              Text(
                'Recipes from TheMealDB',
                style: textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
