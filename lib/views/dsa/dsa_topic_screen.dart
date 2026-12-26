import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/dsa_provider.dart';
import '../../widgets/custom_card.dart';

class DsaTopicScreen extends StatelessWidget {
  final String topicId;

  const DsaTopicScreen({super.key, required this.topicId});

  @override
  Widget build(BuildContext context) {
    final dsa = context.watch<DsaProvider>();
    final topic = dsa.topics.firstWhere((t) => t.id == topicId);

    return Scaffold(
      appBar: AppBar(
        title: Text(topic.title),
        actions: [
          IconButton(
            icon: Icon(
              topic.isCompleted ? Icons.check_circle : Icons.check_circle_outline,
              color: topic.isCompleted ? Colors.green : null,
            ),
            onPressed: () {
              context.read<DsaProvider>().toggleDsaTopicCompletion(topic.id);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Concept Card
              const Text('Core Concept', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              CustomCard(
                child: Text(topic.concept, style: const TextStyle(fontSize: 14, height: 1.5)),
              ),
              const SizedBox(height: 16),

              // Complexity Analysis Card
              Row(
                children: [
                  Expanded(
                    child: CustomCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Time Complexity', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text(topic.timeComplexity, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blue)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Space Complexity', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          const SizedBox(height: 4),
                          Text(topic.spaceComplexity, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.purple)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Polyglot Code Snippets (4 Languages)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Implementation Code', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  // Language Selector
                  DropdownButton<String>(
                    value: dsa.selectedLanguage,
                    items: ['Python', 'C', 'C++', 'Java'].map((lang) {
                      return DropdownMenuItem(value: lang, child: Text(lang, style: const TextStyle(fontWeight: FontWeight.bold)));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        context.read<DsaProvider>().setSelectedLanguage(val);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Code Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  topic.codeSnippets[dsa.selectedLanguage] ?? '// Code snippet unavailable',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    color: Color(0xFF38BDF8),
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Practice Questions
              const Text('LeetCode & Interview Questions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...topic.practiceQuestions.map(
                (q) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: CustomCard(
                    child: Row(
                      children: [
                        const Icon(Icons.code, color: Colors.orange, size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Text(q, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                        const Icon(Icons.open_in_new, size: 16, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
