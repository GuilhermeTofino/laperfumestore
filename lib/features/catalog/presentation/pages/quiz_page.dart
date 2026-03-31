import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/catalog_provider.dart';
import 'perfume_details_page.dart';
import 'package:la_perfume_store/core/presentation/widgets/fade_in.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int _currentStep = 0;
  String? _selectedVibe;
  String? _selectedOccasion;
  String? _selectedNote;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'Como você se sente hoje?',
      'options': ['SOFISTICADO', 'CASUAL', 'ROMÂNTICO', 'AUDACIOSO'],
      'key': 'vibe',
    },
    {
      'question': 'Qual o momento ideal?',
      'options': ['TRABALHO', 'NOITE', 'VERÃO', 'INVERNO'],
      'key': 'occasion',
    },
    {
      'question': 'Sua preferência olfativa?',
      'options': ['FLORAL', 'AMADEIRADO', 'CÍTRICO', 'ORIENTAL'],
      'key': 'note',
    },
  ];

  void _next(String value) {
    setState(() {
      if (_currentStep == 0) _selectedVibe = value;
      if (_currentStep == 1) _selectedOccasion = value;
      if (_currentStep == 2) _selectedNote = value;

      if (_currentStep < _questions.length - 1) {
        _currentStep++;
      } else {
        _showResults();
      }
    });
  }

  void _showResults() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuizResultsPage(
          vibe: _selectedVibe!,
          occasion: _selectedOccasion!,
          note: _selectedNote!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentStep];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'PASSO ${_currentStep + 1} DE ${_questions.length}',
          style: const TextStyle(
            color: Colors.black26,
            fontSize: 10,
            letterSpacing: 2.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FadeIn(
                  key: ValueKey(_currentStep),
                  child: Column(
                    children: [
                      Text(
                        question['question'],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w300,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 64),
                      ...List.generate(question['options'].length, (index) {
                        final option = question['options'][index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: OutlinedButton(
                            onPressed: () => _next(option),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 60),
                              side: BorderSide(color: Colors.grey.shade200),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            child: Text(
                              option,
                              style: const TextStyle(
                                color: Colors.black87,
                                letterSpacing: 2.0,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class QuizResultsPage extends ConsumerWidget {
  final String vibe;
  final String occasion;
  final String note;

  const QuizResultsPage({
    super.key,
    required this.vibe,
    required this.occasion,
    required this.note,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogState = ref.watch(catalogProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'SUA ESSÊNCIA',
          style: TextStyle(color: Colors.black, fontSize: 14, letterSpacing: 4.0),
        ),
        centerTitle: true,
      ),
      body: catalogState.when(
        data: (perfumes) {
          // Lógica simples de matching (pode ser refinada no futuro)
          final matches = perfumes.where((p) {
            final contentTitle = p.name.toLowerCase() + p.description.toLowerCase();
            return contentTitle.contains(note.toLowerCase()) || 
                   contentTitle.contains(vibe.toLowerCase()) || 
                   contentTitle.contains(occasion.toLowerCase());
          }).toList();

          if (matches.isEmpty) {
            return const Center(child: Text('Nenhuma essência encontrada para essa combinação.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const FadeIn(
                  child: Text(
                    'CURADO ESPECIALMENTE PARA VOCÊ',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 2.0,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                  ),
                  itemCount: matches.length > 2 ? 2 : matches.length,
                  itemBuilder: (context, index) {
                    final perfume = matches[index];
                    final heroTag = 'quiz_${perfume.id}';
                    return FadeIn(
                      delay: Duration(milliseconds: index * 200),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PerfumeDetailsPage(
                                perfume: perfume,
                                heroTag: heroTag,
                              ),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Expanded(
                              child: Hero(
                                tag: heroTag,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(perfume.imageUrl, fit: BoxFit.cover),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(perfume.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text(perfume.brand.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.black45)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 64),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('REFAZER QUIZ', style: TextStyle(color: Colors.black38, letterSpacing: 2.0)),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Erro ao buscar resultados.')),
      ),
    );
  }
}
