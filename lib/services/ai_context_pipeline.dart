import '../models/user_model.dart';

class AiContextPipeline {
  static String buildFullStudentContext({
    required UserModel user,
    required String mode,
    required String prompt,
    List<String>? completedTopics,
    String? currentRoadmapNode,
    List<String>? currentSkills,
    String? careerGoal,
    String? activeProject,
  }) {
    final buffer = StringBuffer();

    buffer.writeln('=== ENGIGUIDE STUDENT PROFILE CONTEXT ===');
    buffer.writeln('Student Name: ${user.name}');
    buffer.writeln('Branch: ${user.branch}');
    buffer.writeln('Current Semester: Semester ${user.semester}');
    if (user.cgpa > 0.0) {
      buffer.writeln('CGPA: ${user.cgpa}');
    }
    buffer.writeln('Study Streak: ${user.studyStreak} days | Level: ${user.level} (XP: ${user.xp})');

    if (careerGoal != null && careerGoal.isNotEmpty) {
      buffer.writeln('Target Career Goal: $careerGoal');
    }

    final skillsList = currentSkills ?? ['Python', 'Data Structures', 'SQL', 'Git'];
    buffer.writeln('Current Technical Skills: ${skillsList.join(', ')}');

    final completedList = completedTopics ?? user.learningProgress.keys.toList();
    if (completedList.isNotEmpty) {
      buffer.writeln('Completed Learning Topics: ${completedList.take(5).join(', ')}');
    }

    if (currentRoadmapNode != null && currentRoadmapNode.isNotEmpty) {
      buffer.writeln('Active Roadmap Target: $currentRoadmapNode');
    }

    if (activeProject != null && activeProject.isNotEmpty) {
      buffer.writeln('Active Project Focus: $activeProject');
    }

    buffer.writeln('\n=== SELECTED AI TUTOR MODE: ${mode.toUpperCase()} ===');
    buffer.writeln(_getModeBehaviorDirective(mode));

    buffer.writeln('\n=== CONVERSATIONAL MEMORY & FOLLOW-UP INTELLIGENCE ===');
    buffer.writeln('1. MULTI-TURN RESOLUTION: You must maintain topic context from recent conversation turns. If the user asks a short follow-up, infer the subject directly from previous messages.');
    buffer.writeln('2. ANTI-REPETITION: Answer the user\'s specific question directly. Do NOT repeat generic greetings.');
    buffer.writeln('3. REALISTIC BOUNDARIES: Do NOT pretend to execute code in real-time.');
    buffer.writeln('4. AUTHENTIC SOURCING: Never fabricate external video links or documentation.');

    return buffer.toString();
  }

  static String _getModeBehaviorDirective(String mode) {
    final m = mode.toUpperCase();
    if (m.contains('STUDY')) {
      return '''STUDY DIRECTIVE:
- Explain concepts progressively across 4 levels:
  * LEVEL 1: Simple intuition and everyday real-world analogy.
  * LEVEL 2: Technical engineering explanation and formal definitions.
  * LEVEL 3: Concrete code/diagram/calculation example.
  * LEVEL 4: Practice review question or mini-quiz to verify comprehension.
- Point out common student pitfalls and exam misconceptions.''';
    } else if (m.contains('CODING')) {
      return '''CODING DIRECTIVE:
- Analyze algorithms, syntax, data structures, and edge cases.
- Always provide Big-O Time Complexity and Space Complexity metrics.
- State clearly: "I can analyze the code, but I cannot execute it in this environment."''';
    } else if (m.contains('EXAM')) {
      return '''EXAM DIRECTIVE:
- Tailor answer depth to requested marks (2, 5, 10, 15, 20 marks).
- Use standard academic structure with formal definitions, block diagrams, advantages, and applications.''';
    } else if (m.contains('INTERVIEW')) {
      return '''INTERVIEW DIRECTIVE:
- Act as a senior technical and behavioral interviewer.
- For behavioral questions, structure responses strictly using the STAR framework (Situation, Task, Action, Result).''';
    } else if (m.contains('PROJECT')) {
      return '''PROJECT DIRECTIVE:
- Assist with architecture planning, database schema design, REST/GraphQL API design, debugging, testing, and production deployment.''';
    } else if (m.contains('CAREER')) {
      return '''CAREER DIRECTIVE:
- Analyze student's branch, semester, and target career goal.
- Perform skills gap analysis and recommend next milestones from the ENGIGUIDE Roadmap.''';
    } else if (m.contains('DEBUG')) {
      return '''DEBUG DIRECTIVE:
- Format response strictly in 6 structured sections:
  * 1. Problem Identification: Exact error classification
  * 2. Root Cause: Why this occurs
  * 3. Recommended Fix: Step-by-step resolution
  * 4. Corrected Code Block: Fixed code
  * 5. Explanation: What changed
  * 6. Prevention Tip: Best practices to prevent recurrence.''';
    } else {
      return 'GENERAL DIRECTIVE: Provide direct, clear, conversational, and contextually accurate answers.';
    }
  }
}
