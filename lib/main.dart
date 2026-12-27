import 'package:flutter/material.dart';
import 'core/srs/sm2.dart';
import 'features/lesson_player/lesson_screen.dart';

void main() => runApp(const DeutschTrainerApp());

class DeutschTrainerApp extends StatelessWidget {
  const DeutschTrainerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Deutsch Trainer',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<ErrorEntry> _allErrors = [];

  final List> levels = const [
    {
      'code': 'A1',
      'title': 'الأساسيات والحياة اليومية',
      'subtitle': 'التعارف • الأرقام • ترتيب الجملة',
      'progress': 1.0,
      'color': Color(0xFF2E7D32),
    },
    {
      'code': 'A2',
      'title': 'التواصل والمواقف اليومية',
      'subtitle': 'Perfekt • حروف الجر • الوصف',
      'progress': 0.8,
      'color': Color(0xFF1565C0),
    },
    {
      'code': 'B1',
      'title': 'التعبير عن الرأي والخطط',
      'subtitle': 'Konjunktiv II • أفعال مع حروف جر',
      'progress': 0.45,
      'color': Color(0xFF6A1B9A),
    },
    {
      'code': 'B1+',
      'title': 'تثبيت B1 والجسر نحو B2',
      'subtitle': 'مختبر الكتابة • تحليل الأخطاء',
      'progress': 0.2,
      'color': Color(0xFFE65100),
    },
  ];

  Future<void> _openLevel(String code) async {
    final result = await Navigator.push<List<ErrorEntry>>(
      context,
      MaterialPageRoute(
        builder: (_) => LessonScreen(level: code),
      ),
    );

    if (result != null && result.isNotEmpty && mounted) {
      setState(() => _allErrors.addAll(result));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ ${result.length} خطأ في سجل المراجعة ($code).'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Deutsch Trainer',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Chip(
                  label: Text('سجل الأخطاء: ${_allErrors.length}'),
                ),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أهلاً بك يا ياسين 👋',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'هدف اليوم: درس واحد + مراجعة الأخطاء المتكررة',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'المستويات الدراسية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: levels.length,
                  itemBuilder: (context, index) {
                    final item = levels[index];
                    final code = item['code'] as String;
                    final title = item['title'] as String;
                    final subtitle = item['subtitle'] as String;
                    final progress = (item['progress'] as num).toDouble();
                    final color = item['color'] as Color;

                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        leading: CircleAvatar(
                          radius: 26,
                          backgroundColor: color,
                          child: Text(
                            code,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(subtitle),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                backgroundColor: Colors.grey.shade200,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _openLevel(code),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
