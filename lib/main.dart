// ignore_for_file: unnecessary_const, use_build_context_synchronously

import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'music_page.dart';
import 'mood_page.dart';
import 'splash_screen.dart';

void main() {
  runApp(const MyApp());
}

// ============================================================
// APP
// ============================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Little Universe',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9F3FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD8C4E8),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ============================================================
// HOME PAGE
// ============================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  AudioPlayer get player => musicPlayer;
  String currentMood = '😊';
  String moodText = 'Feeling happy';

  final List<Map<String, String>> moods = [
    {'emoji': '😊', 'text': 'Feeling happy'},
    {'emoji': '🥰', 'text': 'Feeling loved'},
    {'emoji': '😴', 'text': 'Feeling sleepy'},
    {'emoji': '😭', 'text': 'Need comfort'},
    {'emoji': '😡', 'text': 'Feeling annoyed'},
    {'emoji': '🤩', 'text': 'Feeling excited'},
  ];

  final List<String> activities = [
    'Make yourself a cup of tea ☕',
    'Read a few pages of a book 📖',
    'Listen to your favorite song 🎧',
    'Go outside for a little while 🌿',
    'Watch something cozy 🍿',
    'Draw something random 🎨',
    'Clean one tiny corner of your room ✨',
    'Take a few cute photos 📸',
  ];

  String currentActivity = 'Tap the button and let the universe decide ✨';

  @override
  void initState() {
    super.initState();
    loadHomeMood();
  }

  // ==========================================================
  // LOAD & SAVE HOME MOOD
  // ==========================================================

  Future<void> loadHomeMood() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmoji = prefs.getString('home_mood_emoji');
    final savedText = prefs.getString('home_mood_text');

    if (savedEmoji != null && savedText != null) {
      if (!mounted) return;
      setState(() {
        currentMood = savedEmoji;
        moodText = savedText;
      });
    }
  }

  Future<void> saveHomeMood(String emoji, String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('home_mood_emoji', emoji);
    await prefs.setString('home_mood_text', text);
  }

  // ==========================================================
  // CHANGE MOOD
  // ==========================================================

  void changeMood() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFF9FF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      builder: (bottomSheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'How are you feeling?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF55445C),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: moods.map((mood) {
                  return GestureDetector(
                    onTap: () async {
                      final chosenEmoji = mood['emoji']!;
                      final chosenText = mood['text']!;

                      setState(() {
                        currentMood = chosenEmoji;
                        moodText = chosenText;
                      });

                      await saveHomeMood(chosenEmoji, chosenText);

                      if (!mounted) return;
                      Navigator.pop(bottomSheetContext);
                    },
                    child: Container(
                      width: 82,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E8F8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Text(
                            mood['emoji']!,
                            style: const TextStyle(
                              fontSize: 34,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            mood['text']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF7A687F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // ==========================================================
  // RANDOM ACTIVITY
  // ==========================================================

  void chooseActivity() {
    final random = Random();
    setState(() {
      currentActivity = activities[random.nextInt(activities.length)];
    });
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F3FC),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                24,
                24,
                24,
                110,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '✦ My Little Universe',
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF55445C),
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Good evening ♡',
                            style: TextStyle(
                              fontSize: 17,
                              color: Color(0xFF8A788F),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE9DDF2),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            '✦',
                            style: TextStyle(
                              fontSize: 22,
                              color: Color(0xFF705B78),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // MOOD CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFEBDDF3),
                          Color(0xFFF3E8F8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.07),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text('☁️', style: TextStyle(fontSize: 32)),
                        const Text(
                          "Today's Mood",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF55445C),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          currentMood,
                          style: const TextStyle(fontSize: 58),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          moodText,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF7A687F),
                          ),
                        ),
                        const SizedBox(height: 18),
                        OutlinedButton(
                          onPressed: changeMood,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF55445C),
                            side: const BorderSide(color: Color(0xFFB9A3C5)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text('Change Mood'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Your little spaces',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF55445C),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // BOOKS + MUSIC
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const BooksPage(),
                              ),
                            );
                          },
                          child: const _FeatureCard(
                            emoji: '📖',
                            title: 'Books',
                            subtitle: 'Your reading corner',
                            color: Color(0xFFF2E4DA),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MusicPage(),
                              ),
                            );
                          },
                          child: const _FeatureCard(
                            emoji: '🎧',
                            title: 'Music',
                            subtitle: 'Your current vibe',
                            color: Color(0xFFE1E9F5),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // MOOD + GOALS
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const MoodPage(),
                              ),
                            );
                            loadHomeMood();
                          },
                          child: const _FeatureCard(
                            emoji: '🌷',
                            title: 'Mood',
                            subtitle: 'See your feelings',
                            color: Color(0xFFF5E2E9),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const GoalsPage(),
                              ),
                            );
                          },
                          child: const _FeatureCard(
                            emoji: '✨',
                            title: 'Goals',
                            subtitle: 'Tiny steps forward',
                            color: Color(0xFFF3EACF),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // RANDOM ACTIVITY
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8EC),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: const Color(0xFFE8DCC4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text('🎲', style: TextStyle(fontSize: 25)),
                            SizedBox(width: 10),
                            Text(
                              'What should I do?',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF55445C),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          currentActivity,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.4,
                            color: Color(0xFF7A687F),
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: chooseActivity,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFD8C4E8),
                              foregroundColor: const Color(0xFF55445C),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Text('✨ Let the universe decide'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: const MiniMusicPlayer(),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// FEATURE CARD
// ============================================================

class _FeatureCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;

  const _FeatureCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF55445C),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              height: 1.3,
              color: Color(0xFF7A687F),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// BOOK MODEL
// ============================================================

class Book {
  String title;
  String author;
  String status;
  double progress;

  Book({
    required this.title,
    required this.author,
    required this.status,
    required this.progress,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      'status': status,
      'progress': progress,
    };
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      title: json['title'] ?? '',
      author: json['author'] ?? 'Unknown author',
      status: json['status'] ?? 'Want to read',
      progress: (json['progress'] ?? 0).toDouble(),
    );
  }
}

// ============================================================
// BOOKS PAGE
// ============================================================

class BooksPage extends StatefulWidget {
  const BooksPage({super.key});

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  final TextEditingController searchController = TextEditingController();
  List<Book> books = [];

  @override
  void initState() {
    super.initState();
    loadBooks();
  }

  Future<void> loadBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBooks = prefs.getStringList('books');

    if (savedBooks == null) {
      setState(() {
        books = [
          Book(
            title: 'The Secret Garden',
            author: 'Frances Hodgson Burnett',
            status: 'Reading',
            progress: 0.45,
          ),
          Book(
            title: 'Pride and Prejudice',
            author: 'Jane Austen',
            status: 'Want to read',
            progress: 0,
          ),
          Book(
            title: 'The Little Prince',
            author: 'Antoine de Saint-Exupéry',
            status: 'Finished',
            progress: 1,
          ),
        ];
      });
      await saveBooks();
      return;
    }

    setState(() {
      books = savedBooks
          .map((book) => Book.fromJson(jsonDecode(book)))
          .toList();
    });
  }

  Future<void> saveBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBooks =
        books.map((book) => jsonEncode(book.toJson())).toList();
    await prefs.setStringList('books', savedBooks);
  }

  void addBook() {
    final titleController = TextEditingController();
    final authorController = TextEditingController();
    String selectedStatus = 'Want to read';
    double selectedProgress = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF9FF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(modalContext).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text(
                        'Add a little story 📖',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF55445C),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: 'Book title',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: authorController,
                      decoration: InputDecoration(
                        labelText: 'Author',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Status',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF55445C),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedStatus,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Want to read',
                          child: Text('Want to read'),
                        ),
                        DropdownMenuItem(
                          value: 'Reading',
                          child: Text('Reading'),
                        ),
                        DropdownMenuItem(
                          value: 'Finished',
                          child: Text('Finished'),
                        ),
                      ],
                      onChanged: (value) {
                        setModalState(() {
                          selectedStatus = value!;
                          if (selectedStatus == 'Finished') {
                            selectedProgress = 1;
                          } else if (selectedStatus == 'Want to read') {
                            selectedProgress = 0;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Reading progress',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF55445C),
                      ),
                    ),
                    Slider(
                      value: selectedProgress,
                      onChanged: selectedStatus == 'Finished'
                          ? null
                          : (value) {
                              setModalState(() {
                                selectedProgress = value;
                              });
                            },
                      activeColor: const Color(0xFFD8C4E8),
                    ),
                    Center(
                      child: Text(
                        '${(selectedProgress * 100).round()}%',
                        style: const TextStyle(
                          color: Color(0xFF7A687F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          if (titleController.text.trim().isEmpty) return;

                          setState(() {
                            books.add(
                              Book(
                                title: titleController.text.trim(),
                                author: authorController.text.trim().isEmpty
                                    ? 'Unknown author'
                                    : authorController.text.trim(),
                                status: selectedStatus,
                                progress: selectedProgress,
                              ),
                            );
                          });

                          await saveBooks();

                          if (!mounted) return;
                          Navigator.pop(modalContext);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD8C4E8),
                          foregroundColor: const Color(0xFF55445C),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text('Add to my universe'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void editBook(int index) {
    final book = books[index];
    final titleController = TextEditingController(text: book.title);
    final authorController = TextEditingController(text: book.author);
    String selectedStatus = book.status;
    double selectedProgress = book.progress;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF9FF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(modalContext).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text(
                        'Edit your little story ✏️',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF55445C),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: 'Book title',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: authorController,
                      decoration: InputDecoration(
                        labelText: 'Author',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Reading status',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF55445C),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedStatus,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Want to read',
                          child: Text('Want to read'),
                        ),
                        DropdownMenuItem(
                          value: 'Reading',
                          child: Text('Reading'),
                        ),
                        DropdownMenuItem(
                          value: 'Finished',
                          child: Text('Finished'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setModalState(() {
                          selectedStatus = value;
                          if (selectedStatus == 'Finished') {
                            selectedProgress = 1;
                          } else if (selectedStatus == 'Want to read') {
                            selectedProgress = 0;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Reading progress',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF55445C),
                      ),
                    ),
                    Slider(
                      value: selectedProgress,
                      onChanged: selectedStatus == 'Finished'
                          ? null
                          : (value) {
                              setModalState(() {
                                selectedProgress = value;
                              });
                            },
                      activeColor: const Color(0xFFD8C4E8),
                    ),
                    Center(
                      child: Text(
                        '${(selectedProgress * 100).round()}%',
                        style: const TextStyle(
                          color: Color(0xFF7A687F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          if (titleController.text.trim().isEmpty) return;

                          setState(() {
                            book.title = titleController.text.trim();
                            book.author = authorController.text.trim().isEmpty
                                ? 'Unknown author'
                                : authorController.text.trim();
                            book.status = selectedStatus;
                            book.progress = selectedProgress;
                          });

                          await saveBooks();

                          if (!mounted) return;
                          Navigator.pop(modalContext);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD8C4E8),
                          foregroundColor: const Color(0xFF55445C),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text('Save changes'),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> deleteBook(int index) async {
    setState(() {
      books.removeAt(index);
    });
    await saveBooks();
  }

  List<Book> get filteredBooks {
    final query = searchController.text.trim().toLowerCase();
    if (query.isEmpty) return books;
    return books.where((book) {
      return book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);
    }).toList();
  }

  int get wantToReadCount =>
      books.where((book) => book.status == 'Want to read').length;

  int get readingCount =>
      books.where((book) => book.status == 'Reading').length;

  int get finishedCount =>
      books.where((book) => book.status == 'Finished').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F3FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F3FC),
        title: const Text(
          'My Books',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF55445C),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addBook,
        backgroundColor: const Color(0xFFD8C4E8),
        foregroundColor: const Color(0xFF55445C),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add book'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'A little corner for your stories ♡',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF8A788F),
              ),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: searchController,
              onChanged: (value) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search your books...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 25),
            Row(
              children: [
                _BookCategory(
                  title: 'Want to read',
                  count: wantToReadCount.toString(),
                  color: const Color(0xFFEBDDF3),
                ),
                const SizedBox(width: 10),
                _BookCategory(
                  title: 'Reading',
                  count: readingCount.toString(),
                  color: const Color(0xFFE1E9F5),
                ),
                const SizedBox(width: 10),
                _BookCategory(
                  title: 'Finished',
                  count: finishedCount.toString(),
                  color: const Color(0xFFF2E4DA),
                ),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              'Your library',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF55445C),
              ),
            ),
            const SizedBox(height: 15),
            if (filteredBooks.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Column(
                  children: [
                    Text('📚', style: TextStyle(fontSize: 45)),
                    SizedBox(height: 12),
                    Text(
                      'Your library is empty',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF55445C),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Add your first book!',
                      style: TextStyle(color: Color(0xFF8A788F)),
                    ),
                  ],
                ),
              )
            else
              ...List.generate(
                filteredBooks.length,
                (index) {
                  final book = filteredBooks[index];
                  final actualIndex = books.indexOf(book);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _BookCard(
                      book: book,
                      onEdit: () => editBook(actualIndex),
                      onDelete: () => deleteBook(actualIndex),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// BOOK CARD & CATEGORY WIDGETS
// ============================================================

class _BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BookCard({
    required this.book,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 65,
            height: 90,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD8C4E8), Color(0xFFEBDDF3)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('📖', style: TextStyle(fontSize: 30)),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        book.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF55445C),
                        ),
                      ),
                    ),
                    PopupMenuButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.more_vert_rounded, size: 20),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 19),
                              SizedBox(width: 10),
                              Text('Edit book'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline_rounded, size: 19),
                              SizedBox(width: 10),
                              Text('Delete'),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'edit') {
                          onEdit();
                        } else if (value == 'delete') {
                          onDelete();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  book.author,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF8A788F),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8F8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    book.status,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF705B78),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: book.progress,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFF0E8F4),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFD8C4E8),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${(book.progress * 100).round()}% completed',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF8A788F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookCategory extends StatelessWidget {
  final String title;
  final String count;
  final Color color;

  const _BookCategory({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF55445C),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF7A687F),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// GOAL MODEL
// ============================================================

class Goal {
  String title;
  String category;
  bool completed;

  Goal({
    required this.title,
    required this.category,
    required this.completed,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'category': category,
      'completed': completed,
    };
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      title: json['title'] ?? '',
      category: json['category'] ?? 'Other',
      completed: json['completed'] ?? false,
    );
  }
}

// ============================================================
// GOALS PAGE
// ============================================================

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  List<Goal> goals = [];
  bool isLoading = true;

  final List<String> categories = [
    'Study',
    'Personal',
    'Creative',
    'Health',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    loadGoals();
  }

  Future<void> loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final savedGoals = prefs.getStringList('saved_goals_list');

    if (savedGoals == null) {
      final defaultGoals = [
        Goal(title: 'Read 10 pages', category: 'Study', completed: true),
        Goal(title: 'Practice Flutter', category: 'Study', completed: false),
        Goal(title: 'Draw something', category: 'Creative', completed: false),
        Goal(title: 'Drink more water', category: 'Personal', completed: true),
      ];

      if (!mounted) return;
      setState(() {
        goals = defaultGoals;
        isLoading = false;
      });
      await saveGoals();
      return;
    }

    try {
      final loadedGoals = savedGoals
          .map((item) => Goal.fromJson(jsonDecode(item)))
          .toList();

      if (!mounted) return;
      setState(() {
        goals = loadedGoals;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading goals: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> saveGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedGoals =
          goals.map((goal) => jsonEncode(goal.toJson())).toList();
      await prefs.setStringList('saved_goals_list', encodedGoals);
    } catch (e) {
      debugPrint('Error saving goals: $e');
    }
  }

  void addGoal() {
    final controller = TextEditingController();
    String selectedCategory = 'Personal';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF9FF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(modalContext).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text(
                        'Create a little goal ✨',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF55445C),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        labelText: 'What do you want to do?',
                        hintText: 'e.g. Read for 20 minutes',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Category',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF55445C),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setModalState(() {
                          selectedCategory = value;
                        });
                      },
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          final text = controller.text.trim();
                          if (text.isEmpty) return;

                          setState(() {
                            goals.add(
                              Goal(
                                title: text,
                                category: selectedCategory,
                                completed: false,
                              ),
                            );
                          });

                          await saveGoals();

                          if (!mounted) return;
                          Navigator.pop(modalContext);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD8C4E8),
                          foregroundColor: const Color(0xFF55445C),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text('Add goal'),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> toggleGoal(int index) async {
    setState(() {
      goals[index].completed = !goals[index].completed;
    });
    await saveGoals();
  }

  Future<void> deleteGoal(int index) async {
    setState(() {
      goals.removeAt(index);
    });
    await saveGoals();
  }

  double get progress => goals.isEmpty ? 0 : completedCount / goals.length;
  int get completedCount => goals.where((goal) => goal.completed).length;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF9F3FC),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFD8C4E8)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9F3FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F3FC),
        title: const Text(
          'My Goals',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF55445C),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addGoal,
        backgroundColor: const Color(0xFFD8C4E8),
        foregroundColor: const Color(0xFF55445C),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New goal'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tiny steps still count ♡',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF8A788F),
              ),
            ),
            const SizedBox(height: 22),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF3EACF), Color(0xFFFFF8EC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                children: [
                  const Text('✨', style: TextStyle(fontSize: 30)),
                  const SizedBox(height: 5),
                  const Text(
                    'Your progress',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF55445C),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF705B78),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor: Colors.white,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFD8C4E8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$completedCount of ${goals.length} goals completed',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF8A788F),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Your goals',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF55445C),
              ),
            ),
            const SizedBox(height: 15),
            if (goals.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Column(
                  children: [
                    Text('🌱', style: TextStyle(fontSize: 45)),
                    SizedBox(height: 12),
                    Text(
                      'No goals yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF55445C),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Start with something tiny.',
                      style: TextStyle(color: Color(0xFF8A788F)),
                    ),
                  ],
                ),
              )
            else
              ...List.generate(
                goals.length,
                (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _GoalCard(
                      goal: goals[index],
                      onToggle: () => toggleGoal(index),
                      onDelete: () => deleteGoal(index),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// GOAL CARD
// ============================================================

class _GoalCard extends StatelessWidget {
  final Goal goal;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _GoalCard({
    required this.goal,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: goal.completed ? const Color(0xFFD8C4E8) : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFD8C4E8),
                  width: 2,
                ),
              ),
              child: goal.completed
                  ? const Icon(
                      Icons.check_rounded,
                      size: 19,
                      color: Color(0xFF55445C),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF55445C),
                    decoration:
                        goal.completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8F8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    goal.category,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF705B78),
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 21,
              color: Color(0xFF9B899F),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MINI MUSIC PLAYER
// ============================================================

class MiniMusicPlayer extends StatelessWidget {
  const MiniMusicPlayer({super.key});

  Future<void> playCurrentSong() async {
    try {
      if (musicPlayer.audioSource == null) {
        await musicPlayer.setAsset(songs[currentSongIndex].file);
      }
      await musicPlayer.play();
    } catch (e) {
      debugPrint('Music error: $e');
    }
  }

  Future<void> nextSong() async {
    currentSongIndex = (currentSongIndex + 1) % songs.length;
    try {
      await musicPlayer.stop();
      await musicPlayer.setAsset(songs[currentSongIndex].file);
      await musicPlayer.play();
    } catch (e) {
      debugPrint('Next song error: $e');
    }
  }

  Future<void> previousSong() async {
    currentSongIndex = (currentSongIndex - 1 + songs.length) % songs.length;
    try {
      await musicPlayer.stop();
      await musicPlayer.setAsset(songs[currentSongIndex].file);
      await musicPlayer.play();
    } catch (e) {
      debugPrint('Previous song error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: musicPlayer.playingStream,
      builder: (context, snapshot) {
        final isPlaying = snapshot.data ?? false;
        final song = songs[currentSongIndex];

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: song.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(song.emoji, style: const TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF55445C),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      song.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF8A788F),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: previousSong,
                icon: const Icon(Icons.skip_previous_rounded),
                color: const Color(0xFF705B78),
                iconSize: 25,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
              GestureDetector(
                onTap: () async {
                  if (isPlaying) {
                    await musicPlayer.pause();
                  } else {
                    await playCurrentSong();
                  }
                },
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: Color(0xFF705B78),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
              ),
              IconButton(
                onPressed: nextSong,
                icon: const Icon(Icons.skip_next_rounded),
                color: const Color(0xFF705B78),
                iconSize: 25,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            ],
          ),
        );
      },
    );
  }
}