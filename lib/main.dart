import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';

class Level {
  final int id;
  final String emoji1;
  final String emoji2;
  final String answer;
  final List<String> letterGrid;

  Level({
    this.id = 0,
    this.emoji1 = '',
    this.emoji2 = '',
    this.answer = '',
    this.letterGrid = const [],
  });

  Level copyWith({
    int? id,
    String? emoji1,
    String? emoji2,
    String? answer,
    List<String>? letterGrid,
  }) {
    return Level(
      id: id ?? this.id,
      emoji1: emoji1 ?? this.emoji1,
      emoji2: emoji2 ?? this.emoji2,
      answer: answer ?? this.answer,
      letterGrid: letterGrid ?? this.letterGrid,
    );
  }

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      id: json['id'] ?? 0,
      emoji1: json['emoji1'] ?? '',
      emoji2: json['emoji2'] ?? '',
      answer: json['answer'] ?? '',
      letterGrid: List<String>.from(json['letterGrid'] ?? []),
    );
  }
}

class GameProvider extends ChangeNotifier {
  Level? _currentLevel = null;
  List<String> _userAnswer = [];
  int _score = 0;
  bool _isLevelComplete = false;
  List<int> _unlockedLevels = [1];

  Level? get currentLevel => _currentLevel;
  List<String> get userAnswer => _userAnswer;
  int get score => _score;
  bool get isLevelComplete => _isLevelComplete;
  List<int> get unlockedLevels => _unlockedLevels;

  void loadLevel(int levelId) {
    // Mock implementation for level loading
    _currentLevel = Level(
      id: levelId,
      emoji1: '🍎',
      emoji2: '🥧',
      answer: 'APPLEPIE',
      letterGrid: ['A', 'P', 'P', 'L', 'E', 'P', 'I', 'E', 'X', 'Y', 'Z'],
    );
    _userAnswer = [];
    _isLevelComplete = false;
    notifyListeners();
  }

  void addLetter(String letter) {
    _userAnswer.add(letter);
    notifyListeners();
  }

  void removeLetter(int index) {
    if (index >= 0 && index < _userAnswer.length) {
      _userAnswer.removeAt(index);
      notifyListeners();
    }
  }

  void checkAnswer() {
    if (_currentLevel == null) return;
    
    final currentGuess = _userAnswer.join('').toUpperCase();
    if (currentGuess == _currentLevel!.answer.toUpperCase()) {
      _isLevelComplete = true;
      _score += 10;
      unlockNextLevel();
    }
    notifyListeners();
  }

  void unlockNextLevel() {
    if (_currentLevel == null) return;
    
    int nextLevelId = _currentLevel!.id + 1;
    if (!_unlockedLevels.contains(nextLevelId)) {
      _unlockedLevels.add(nextLevelId);
      notifyListeners();
    }
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6C63FF),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6C63FF),
              Color(0xFF4B45B2),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Text(
                '🧩',
                style: TextStyle(fontSize: 80),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'EMOJI\nEQUATION',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Combine emojis to find the word!',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 18,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 64),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: ElevatedButton(
                onPressed: () {
                  context.read<GameProvider>().loadLevel(1);
                  Navigator.pushNamed(context, '/game');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF6C63FF),
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 8,
                ),
                child: const Text(
                  'START GAME',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Select Level',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<GameProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
              ),
              itemCount: 10,
              itemBuilder: (context, index) {
                final levelId = index + 1;
                final isUnlocked = provider.unlockedLevels.contains(levelId);

                return GestureDetector(
                  onTap: isUnlocked
                      ? () {
                          provider.loadLevel(levelId);
                          // Navigation is handled by the app assembly
                        }
                      : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isUnlocked 
                          ? Colors.orangeAccent 
                          : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: isUnlocked
                          ? Text(
                              '$levelId',
                              style: TextStyle(
                                fontSize: 24,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : Icon(
                              Icons.lock,
                              color: Colors.grey.shade600,
                              size: 30,
                            ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<GameProvider>();
      if (provider.currentLevel == null) {
        provider.loadLevel(1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, provider, child) {
        final level = provider.currentLevel;

        if (level == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Score: ${provider.score}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            centerTitle: true,
          ),
          body: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          level.emoji1,
                          style: const TextStyle(fontSize: 64),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '+',
                            style: TextStyle(fontSize: 40, fontWeight: FontWeight.w300),
                          ),
                        ),
                        Text(
                          level.emoji2,
                          style: const TextStyle(fontSize: 64),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '=',
                            style: TextStyle(fontSize: 40, fontWeight: FontWeight.w300),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 48),
                    SizedBox(
                      height: 60,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(
                          level.answer.length,
                          (index) {
                            final char = index < provider.userAnswer.length
                                ? provider.userAnswer[index]
                                : '';
                            return GestureDetector(
                              onTap: () => provider.removeLetter(index),
                              child: Container(
                                width: 45,
                                height: 45,
                                decoration: BoxDecoration(
                                  color: Colors.grey.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  char,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 64),
                    Expanded(
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                        ),
                        itemCount: level.letterGrid.length,
                        itemBuilder: (context, index) {
                          final letter = level.letterGrid[index];
                          return GestureDetector(
                            onTap: () => provider.addLetter(letter),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.blue),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                letter,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () => provider.checkAnswer(),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'CHECK ANSWER',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              if (provider.isLevelComplete)
                Container(
                  color: Colors.black54,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            '🎉 Correct!',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'You completed level ${level.id}!',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () {
                                provider.loadLevel(level.id + 1);
                              },
                              child: const Text(
                                'NEXT LEVEL',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class WinScreen extends StatelessWidget {
  const WinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<GameProvider>(
        builder: (context, provider, child) {
          final level = provider.currentLevel;
          final nextLevelId = (level?.id ?? 0) + 1;

          return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.yellow.shade700, Colors.orange.shade900],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '🎉',
                  style: TextStyle(fontSize: 80),
                ),
                const SizedBox(height: 20),
                const Text(
                  'LEVEL COMPLETE!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${level?.emoji1 ?? ''} + ${level?.emoji2 ?? ''}',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        ' = ',
                        style: const TextStyle(
                          fontSize: 32,
                          color: Colors.white,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      Text(
                        level?.answer.toUpperCase() ?? '',
                        style: const TextStyle(
                          fontSize: 36,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  'TOTAL SCORE: ${provider.score}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 60),
                SizedBox(
                  width: 200,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.orange.shade900,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 10,
                    ),
                    onPressed: () {
                      provider.loadLevel(nextLevelId);
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'NEXT LEVEL',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emoji Equation Game',
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings?.name) {
          case '/':
            return MaterialPageRoute(builder: (context) => const SplashScreen());
          case '/levelSelect':
            return MaterialPageRoute(builder: (context) => const LevelSelectScreen());
          case '/game':
            return MaterialPageRoute(builder: (context) => const GameScreen());
          case '/win':
            return MaterialPageRoute(builder: (context) => const WinScreen());
          default:
            return null;
        }
      },
    );
  }
}
