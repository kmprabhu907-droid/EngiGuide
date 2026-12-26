import 'package:flutter/material.dart';
import 'college_explorer_screen.dart';

/// Legacy entry point for College Directory that directs to the upgraded India-Wide College Explorer
class CollegeDirectoryScreen extends StatelessWidget {
  const CollegeDirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CollegeExplorerScreen();
  }
}
