import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/srs/sm2.dart';

class LessonScreen extends StatefulWidget {
  final String level;
  const LessonScreen({super.key, required this.level});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  List<dynamic> _lessons = [];
  int _lessonIndex = 0;
  int _stepIndex = 0;
  String? _selectedOption;
  bool? _isCorrect;
  bool _loading = true;
  final List<ErrorEntry> _sessionErrors = [];

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  Future<void> _loadLessons() async {
    try {
      final raw = await rootBundle.loadString('assets/lessons/b1_unit1.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        _lessons = (data['lessons'] as List<dynamic>? ?? []);
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _checkAnswer(String option, Map<String, dynamic> step, String lessonId) {
    final correctAnswer = step['answer'] as String? ?? '';
    final isRight = option == correctAnswer;

    setState(() {
      _selectedOption = option;
      _isCorrect = isRight;
    });

    if (!isRight) {
      final entry = ErrorEntry(
        itemId: '${lessonId}_step_$_stepIndex',
        category: step['error_category'] as String? ?? 'general',
        userInput: option,
        correctOutput: correctAnswer,
        explanationAr: step['explanation_ar'] as String? ?? '',
      ).recordResult(false);
      _sessionErrors.add(entry);
    }
  }

  void _nextStep() {
    final currentLesson = _lessons[_lessonIndex] as Map<String, dynamic>;
    final steps = currentLesson['steps'] as List<dynamic>;

    setState(() {
      _selectedOption = null;
      _isCorrect = null;
      if (_stepIndex + 1 < steps.length) {
        _stepIndex++;
      } else if (_lessonIndex + 1 < _lessons.length) {
        _lessonIndex++;
        _stepIndex = 0;
      } else {
        Navigator.pop(context, _sessionErrors);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('دروس ${widget.level}'),
          actions: [
            if (_sessionErrors.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  child: Chip(
                    label: Text('أخطاء: ${_sessionErrors.length}'),
                  ),
                ),
              ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _lessons.isEmpty
                ? const Center(child: Text('لا توجد دروس متاحة حالياً'))
                : _buildStepBody(),
      ),
    );
  }

  Widget _buildStepBody() {
    final lesson = _lessons[_lessonIndex] as Map<String, dynamic>;
    final lessonId = lesson['id'] as String? ?? 'lesson';
    final steps = lesson['steps'] as List<dynamic>;
    final step = steps[_stepIndex] as Map<String, dynamic>;
    final type = step['type'] as String? ?? 'context';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            lesson['title'] as String? ?? '',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (type == 'context') ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('سياق (Kontext)', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(step['text_de'] ?? '', style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 8),
                    Text(step['text_ar'] ?? '', style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
            ),
          ] else if (type == 'rule_card') ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(step['focus'] ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(step['summary_ar'] ?? ''),
                  ],
                ),
              ),
            ),
          ] else if (type == 'exercise') ...[
            Text(step['prompt'] ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...((step['options'] as List<dynamic>? ?? []).map((opt) {
              final option = opt.toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: _selectedOption == null
                      ? () => _checkAnswer(option, step, lessonId)
                      : null,
                  child: Text(option),
                ),
              );
            })),
            if (_isCorrect != null) ...[
              const SizedBox(height: 12),
              Text(
                _isCorrect! ? 'إجابة صحيحة ✅' : 'إجابة غير صحيحة ❌ — الصحيح: ${step['answer']}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _isCorrect! ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 6),
              Text(step['explanation_ar'] ?? ''),
            ],
          ],
          const Spacer(),
          ElevatedButton(
            onPressed: (type == 'exercise' && _selectedOption == null) ? null : _nextStep,
            child: const Text('التالي'),
          ),
        ],
      ),
    );
  }
}
