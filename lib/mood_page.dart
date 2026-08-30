// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// ============================================================
// MOOD ENTRY MODEL
// ============================================================

class MoodEntry {
  final String emoji;
  final String mood;
  final String diary;
  final DateTime date;

  MoodEntry({
    required this.emoji,
    required this.mood,
    required this.diary,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'emoji': emoji,
      'mood': mood,
      'diary': diary,
      'date': date.toIso8601String(),
    };
  }

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      emoji: json['emoji'] ?? '😊',
      mood: json['mood'] ?? 'Happy',
      diary: json['diary'] ?? 'No diary note today.',
      date: DateTime.parse(json['date']),
    );
  }
}

// ============================================================
// MOOD PAGE
// ============================================================

class MoodPage extends StatefulWidget {
  const MoodPage({super.key});

  @override
  State<MoodPage> createState() => _MoodPageState();
}

class _MoodPageState extends State<MoodPage> {
  // Shared storage keys matching main.dart
  static const String moodHistoryKey = 'mood_history';
  static const String currentEmojiKey = 'home_mood_emoji';
  static const String currentMoodKey = 'home_mood_text';

  final List<Map<String, String>> moods = [
    {'emoji': '😊', 'name': 'Feeling happy'},
    {'emoji': '🥰', 'name': 'Feeling loved'},
    {'emoji': '😌', 'name': 'Feeling calm'},
    {'emoji': '😴', 'name': 'Feeling sleepy'},
    {'emoji': '🥺', 'name': 'Feeling sad'},
    {'emoji': '😭', 'name': 'Need comfort'},
    {'emoji': '😡', 'name': 'Feeling annoyed'},
    {'emoji': '🤩', 'name': 'Feeling excited'},
  ];

  final List<MoodEntry> moodHistory = [];
  String selectedEmoji = '😊';
  String selectedMood = 'Feeling happy';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadMoodData();
  }

  Future<void> loadMoodData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedEmoji = prefs.getString(currentEmojiKey);
    final savedMood = prefs.getString(currentMoodKey);
    final savedHistory = prefs.getStringList(moodHistoryKey);

    if (savedHistory != null) {
      moodHistory.clear();
      for (final entryString in savedHistory) {
        try {
          final decoded = jsonDecode(entryString);
          moodHistory.add(
            MoodEntry.fromJson(Map<String, dynamic>.from(decoded)),
          );
        } catch (e) {
          debugPrint('Could not load mood entry: $e');
        }
      }
    }

    if (!mounted) return;

    setState(() {
      if (savedEmoji != null) selectedEmoji = savedEmoji;
      if (savedMood != null) selectedMood = savedMood;
      isLoading = false;
    });
  }

  Future<void> saveCurrentMood() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(currentEmojiKey, selectedEmoji);
    await prefs.setString(currentMoodKey, selectedMood);
  }

  Future<void> saveMoodHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final encodedHistory = moodHistory.map((entry) {
      return jsonEncode(entry.toJson());
    }).toList();

    await prefs.setStringList(moodHistoryKey, encodedHistory);
  }

  void addMoodEntry() {
    final diaryController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFF9FF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (modalContext) {
        String modalEmoji = selectedEmoji;
        String modalMood = selectedMood;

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
                        'A little check-in ♡',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF55445C),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text(
                        'How are you feeling right now?',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF8A788F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: moods.map((mood) {
                        final emoji = mood['emoji']!;
                        final name = mood['name']!;
                        final selected = modalEmoji == emoji;

                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              modalEmoji = emoji;
                              modalMood = name;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 78,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFEBDDF3)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: selected
                                  ? Border.all(
                                      color: const Color(0xFFD8C4E8),
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  emoji,
                                  style: const TextStyle(fontSize: 30),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  name.replaceFirst('Feeling ', ''),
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
                    const SizedBox(height: 25),
                    const Text(
                      'A little note',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF55445C),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: diaryController,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'What is on your mind today? ♡',
                        hintStyle: const TextStyle(color: Color(0xFFB1A3B5)),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.all(18),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          final diary = diaryController.text.trim();
                          final newEntry = MoodEntry(
                            emoji: modalEmoji,
                            mood: modalMood,
                            diary: diary.isEmpty
                                ? 'No diary note today.'
                                : diary,
                            date: DateTime.now(),
                          );

                          setState(() {
                            selectedEmoji = modalEmoji;
                            selectedMood = modalMood;
                            moodHistory.insert(0, newEntry);
                          });

                          await saveCurrentMood();
                          await saveMoodHistory();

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
                        child: const Text('Save today\'s feeling ♡'),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> deleteEntry(int index) async {
    setState(() {
      moodHistory.removeAt(index);
    });
    await saveMoodHistory();
  }

  String formatDate(DateTime date) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String formatTime(DateTime date) {
    final hour = date.hour == 0
        ? 12
        : date.hour > 12
            ? date.hour - 12
            : date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F3FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F3FC),
        elevation: 0,
        title: const Text(
          'My Feelings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF55445C),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isLoading ? null : addMoodEntry,
        backgroundColor: const Color(0xFFD8C4E8),
        foregroundColor: const Color(0xFF55445C),
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Write today'),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFD8C4E8)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'A tiny diary for your feelings ♡',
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
                        colors: [Color(0xFFEBDDF3), Color(0xFFF3E8F8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text('☁️', style: TextStyle(fontSize: 28)),
                        const SizedBox(height: 5),
                        const Text(
                          'Right now I feel...',
                          style: TextStyle(
                            fontSize: 17,
                            color: Color(0xFF7A687F),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          selectedEmoji,
                          style: const TextStyle(fontSize: 58),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          selectedMood,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF55445C),
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: addMoodEntry,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF55445C),
                            side: const BorderSide(color: Color(0xFFB9A3C5)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text('Update my mood'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Little diary',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF55445C),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'A collection of tiny moments from your universe.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF8A788F),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (moodHistory.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Column(
                        children: [
                          Text('📔', style: TextStyle(fontSize: 45)),
                          SizedBox(height: 12),
                          Text(
                            'Your diary is empty',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF55445C),
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Write down how you feel today.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF8A788F),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...List.generate(
                      moodHistory.length,
                      (index) {
                        final entry = moodHistory[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      Colors.black.withValues(alpha: 0.035),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 55,
                                      height: 55,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3E8F8),
                                        borderRadius:
                                            BorderRadius.circular(17),
                                      ),
                                      child: Center(
                                        child: Text(
                                          entry.emoji,
                                          style: const TextStyle(fontSize: 30),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.mood,
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF55445C),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${formatDate(entry.date)} • ${formatTime(entry.date)}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF9B899F),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => deleteEntry(index),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 20,
                                      ),
                                      color: const Color(0xFF9B899F),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF8FC),
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                  child: Text(
                                    entry.diary,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.5,
                                      color: Color(0xFF6F6074),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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