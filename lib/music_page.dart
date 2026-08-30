
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

final AudioPlayer musicPlayer = AudioPlayer();

int currentSongIndex = 0;
bool isMusicPlaying = false;
// ============================================================
// SONG MODEL
// ============================================================

class Song {
  final String title;
  final String artist;
  final String emoji;
  final String vibe;
  final Color color;
  final String file;

  const Song({
    required this.title,
    required this.artist,
    required this.emoji,
    required this.vibe,
    required this.color,
    required this.file,
  });
}
// ==========================================================
  // 7 SONGS
  // ==========================================================

  final List<Song> songs = const [
    Song(
      title: '22',
      artist: 'Taylor Swift',
      emoji: '✨',
      vibe: 'Happy',
      color: Color(0xFFF4D9B8),
      file: 'assets/music/22.mp3',
    ),
    Song(
      title: 'Blank Space',
      artist: 'Taylor Swift',
      emoji: '💌',
      vibe: 'Romantic',
      color: Color(0xFFF2D7E1),
      file: 'assets/music/Blank Space.mp3',
    ),
    Song(
      title: 'Call It What You Want',
      artist: 'Taylor Swift',
      emoji: '🌙',
      vibe: 'Chill',
      color: Color(0xFFDCE5F2),
      file: 'assets/music/Call it what you want .mp3',
    ),
    Song(
      title: 'Daylight',
      artist: 'Taylor Swift',
      emoji: '🌅',
      vibe: 'Dreamy',
      color: Color(0xFFEBDDF3),
      file: 'assets/music/Daylight.mp3',
    ),
    Song(
      title: 'Delicate',
      artist: 'Taylor Swift',
      emoji: '🌷',
      vibe: 'Romantic',
      color: Color(0xFFF5E2E9),
      file: 'assets/music/Delicate .mp3',
    ),
    Song(
      title: 'Gorgeous',
      artist: 'Taylor Swift',
      emoji: '🎀',
      vibe: 'Happy',
      color: Color(0xFFE8D9ED),
      file: 'assets/music/Gorgeous.mp3',
    ),
    Song(
      title: 'London Boy',
      artist: 'Taylor Swift',
      emoji: '💂‍♂️',
      vibe: 'Cozy',
      color: Color(0xFFDCE9DF),
      file: 'assets/music/London Boy.mp3',
    ),
  ];

// ============================================================
// MUSIC PAGE
// ============================================================

class MusicPage extends StatefulWidget {
  const MusicPage({super.key});

  @override
  State<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends State<MusicPage> {
  // ==========================================================
  // AUDIO PLAYER
  // ==========================================================

  final AudioPlayer _player = musicPlayer;

  
  // ==========================================================
  // STATE
  // ==========================================================

  String selectedVibe = 'All';
bool isFavorite = false;
  // ==========================================================
  // VIBES
  // ==========================================================

  final List<String> vibes = const [
    'All',
    'Happy',
    'Dreamy',
    'Romantic',
    'Cozy',
    'Chill',
  ];

  List<Song> get filteredSongs {
    if (selectedVibe == 'All') {
      return songs;
    }

    return songs
        .where((song) => song.vibe == selectedVibe)
        .toList();
  }

  Song get currentSong => songs[currentSongIndex];

  // ==========================================================
  // PLAY SELECTED SONG
  // ==========================================================

 Future<void> playSong(int index) async {
  if (index < 0 || index >= songs.length) {
    return;
  }

  try {
    setState(() {
      currentSongIndex = index;
      isFavorite = false;
    });

    await _player.stop();

    await _player.setAsset(
      songs[index].file,
    );

    await _player.play();

    if (mounted) {
      setState(() {});
    }
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Could not play "${songs[index].title}".',
        ),
      ),
    );
  }
}
  // ==========================================================
  // PLAY / PAUSE
  // ==========================================================

  Future<void> togglePlayPause() async {
    try {
      if (_player.playing) {
        await _player.pause();
      } else {
        if (_player.audioSource == null) {
          await playSong(currentSongIndex);
        } else {
          await _player.play();
        }
      }

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to play this song.'),
        ),
      );
    }
  }

  // ==========================================================
  // NEXT SONG
  // ==========================================================

  Future<void> nextSong() async {
    final nextIndex =
        (currentSongIndex + 1) % songs.length;

    await playSong(nextIndex);
  }

  // ==========================================================
  // PREVIOUS SONG
  // ==========================================================

  Future<void> previousSong() async {
    final previousIndex =
        (currentSongIndex - 1 + songs.length) %
            songs.length;

    await playSong(previousIndex);
  }

  // ==========================================================
  // FORMAT TIME
  // ==========================================================

  String formatDuration(Duration duration) {
    final minutes =
        duration.inMinutes.toString();

    final seconds =
        duration.inSeconds
            .remainder(60)
            .toString()
            .padLeft(2, '0');

    return '$minutes:$seconds';
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

 
 @override
void dispose() {
  super.dispose();
}

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F3FC),

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F3FC),
        elevation: 0,
        title: const Text(
          'My Music',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF55445C),
          ),
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          24,
          8,
          24,
          40,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            // ==================================================
            // INTRO
            // ==================================================

            const Text(
              'A little soundtrack for your universe ♡',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF8A788F),
              ),
            ),

            const SizedBox(height: 24),

            // ==================================================
            // NOW PLAYING
            // ==================================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFEBDDF3),
                    Color(0xFFF3E8F8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color:
                        Colors.black.withValues(
                      alpha: 0.06,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Column(
                children: [

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'NOW PLAYING',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: Color(0xFF8A788F),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ALBUM ART
                  Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      color: currentSong.color,
                      borderRadius:
                          BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color:
                              Colors.black.withValues(
                            alpha: 0.10,
                          ),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        currentSong.emoji,
                        style:
                            const TextStyle(
                          fontSize: 75,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // TITLE
                  Text(
                    currentSong.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF55445C),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    currentSong.artist,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF8A788F),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ==================================================
                  // PROGRESS BAR
                  // ==================================================

                  StreamBuilder<Duration>(
                    stream: _player.positionStream,
                    builder:
                        (context, positionSnapshot) {
                      final position =
                          positionSnapshot.data ??
                              Duration.zero;

                      return StreamBuilder<
                          Duration?>(
                        stream:
                            _player.durationStream,
                        builder: (
                          context,
                          durationSnapshot,
                        ) {
                          final duration =
                              durationSnapshot.data ??
                                  Duration.zero;

                          final max =
                              duration.inMilliseconds >
                                      0
                                  ? duration
                                      .inMilliseconds
                                      .toDouble()
                                  : 1.0;

                          final value = position
                              .inMilliseconds
                              .toDouble()
                              .clamp(
                                0.0,
                                max,
                              );

                          return Column(
                            children: [

                              Slider(
                                value: value,
                                max: max,
                                activeColor:
                                    const Color(
                                  0xFF705B78,
                                ),
                                inactiveColor:
                                    Colors.white,
                                onChanged:
                                    duration.inMilliseconds >
                                            0
                                        ? (newValue) {
                                            _player.seek(
                                              Duration(
                                                milliseconds:
                                                    newValue
                                                        .round(),
                                              ),
                                            );
                                          }
                                        : null,
                              ),

                              Padding(
                                padding:
                                    const EdgeInsets
                                        .symmetric(
                                  horizontal: 5,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceBetween,
                                  children: [
                                    Text(
                                      formatDuration(
                                        position,
                                      ),
                                      style:
                                          const TextStyle(
                                        fontSize: 11,
                                        color:
                                            Color(
                                          0xFF8A788F,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      formatDuration(
                                        duration,
                                      ),
                                      style:
                                          const TextStyle(
                                        fontSize: 11,
                                        color:
                                            Color(
                                          0xFF8A788F,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 8),

                  // ==================================================
                  // CONTROLS
                  // ==================================================

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [

                      // PREVIOUS
                      IconButton(
                        onPressed: previousSong,
                        icon: const Icon(
                          Icons
                              .skip_previous_rounded,
                        ),
                        iconSize: 32,
                        color:
                            const Color(0xFF55445C),
                      ),

                      const SizedBox(width: 10),

                      // PLAY / PAUSE
                      StreamBuilder<bool>(
                        stream:
                            _player.playingStream,
                        builder: (
                          context,
                          snapshot,
                        ) {
                          final playing =
                              snapshot.data ??
                                  false;

                          return GestureDetector(
                            onTap:
                                togglePlayPause,
                            child: Container(
                              width: 62,
                              height: 62,
                              decoration:
                                  const BoxDecoration(
                                color:
                                    Color(0xFF705B78),
                                shape:
                                    BoxShape.circle,
                              ),
                              child: Icon(
                                playing
                                    ? Icons
                                        .pause_rounded
                                    : Icons
                                        .play_arrow_rounded,
                                color:
                                    Colors.white,
                                size: 32,
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(width: 10),

                      // NEXT
                      IconButton(
                        onPressed: nextSong,
                        icon: const Icon(
                          Icons
                              .skip_next_rounded,
                        ),
                        iconSize: 32,
                        color:
                            const Color(0xFF55445C),
                      ),

                      const SizedBox(width: 10),

                      // FAVORITE
                      IconButton(
                        onPressed: () {
                          setState(() {
                            isFavorite =
                                !isFavorite;
                          });
                        },
                        icon: Icon(
                          isFavorite
                              ? Icons
                                  .favorite_rounded
                              : Icons
                                  .favorite_border_rounded,
                        ),
                        color:
                            const Color(0xFF705B78),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ==================================================
            // VIBES
            // ==================================================

            const Text(
              'Choose your vibe',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF55445C),
              ),
            ),

            const SizedBox(height: 14),

            SizedBox(
              height: 42,
              child: ListView.builder(
                scrollDirection:
                    Axis.horizontal,
                itemCount: vibes.length,
                itemBuilder:
                    (context, index) {
                  final vibe = vibes[index];

                  final selected =
                      selectedVibe == vibe;

                  return Padding(
                    padding:
                        const EdgeInsets.only(
                      right: 10,
                    ),
                    child: ChoiceChip(
                      label: Text(vibe),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          selectedVibe = vibe;
                        });
                      },
                      selectedColor:
                          const Color(
                        0xFFD8C4E8,
                      ),
                      backgroundColor:
                          Colors.white,
                      labelStyle:
                          TextStyle(
                        color: selected
                            ? const Color(
                                0xFF55445C,
                              )
                            : const Color(
                                0xFF7A687F,
                              ),
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      side: BorderSide.none,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          20,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 30),

            // ==================================================
            // PLAYLIST
            // ==================================================

            const Text(
              'Your little playlist',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF55445C),
              ),
            ),

            const SizedBox(height: 14),

            ...filteredSongs.map(
              (item) {
                final actualIndex =
                    songs.indexOf(item);

                final selected =
                    actualIndex ==
                        currentSongIndex;

                return Padding(
                  padding:
                      const EdgeInsets.only(
                    bottom: 12,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      playSong(actualIndex);
                    },
                    child:
                        AnimatedContainer(
                      duration:
                          const Duration(
                        milliseconds: 200,
                      ),
                      padding:
                          const EdgeInsets.all(
                        14,
                      ),
                      decoration:
                          BoxDecoration(
                        color: selected
                            ? const Color(
                                0xFFEBDDF3,
                              )
                            : Colors.white,
                        borderRadius:
                            BorderRadius.circular(
                          22,
                        ),
                        border: selected
                            ? Border.all(
                                color:
                                    const Color(
                                  0xFFD8C4E8,
                                ),
                                width: 1.5,
                              )
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black
                                    .withValues(
                              alpha: 0.035,
                            ),
                            blurRadius: 8,
                            offset:
                                const Offset(
                              0,
                              3,
                            ),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [

                          // SONG ART
                          Container(
                            width: 58,
                            height: 58,
                            decoration:
                                BoxDecoration(
                              color:
                                  item.color,
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                16,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                item.emoji,
                                style:
                                    const TextStyle(
                                  fontSize: 28,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(
                            width: 14,
                          ),

                          // INFORMATION
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [

                                Text(
                                  item.title,
                                  style:
                                      const TextStyle(
                                    fontSize: 15,
                                    fontWeight:
                                        FontWeight
                                            .w600,
                                    color:
                                        Color(
                                      0xFF55445C,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 4,
                                ),

                                Text(
                                  item.artist,
                                  style:
                                      const TextStyle(
                                    fontSize: 12,
                                    color:
                                        Color(
                                      0xFF8A788F,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 7,
                                ),

                                Container(
                                  padding:
                                      const EdgeInsets
                                          .symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration:
                                      BoxDecoration(
                                    color:
                                        const Color(
                                      0xFFF3E8F8,
                                    ),
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                      8,
                                    ),
                                  ),
                                  child: Text(
                                    item.vibe,
                                    style:
                                        const TextStyle(
                                      fontSize: 9,
                                      color:
                                          Color(
                                        0xFF705B78,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // PLAY INDICATOR
                          StreamBuilder<bool>(
                            stream: _player
                                .playingStream,
                            builder: (
                              context,
                              snapshot,
                            ) {
                              final playing =
                                  snapshot.data ??
                                      false;

                              if (selected &&
                                  playing) {
                                return const Icon(
                                  Icons
                                      .equalizer_rounded,
                                  color:
                                      Color(
                                    0xFF705B78,
                                  ),
                                  size: 29,
                                );
                              }

                              return const Icon(
                                Icons
                                    .play_circle_outline_rounded,
                                color:
                                    Color(
                                  0xFF705B78,
                                ),
                                size: 29,
                              );
                            },
                          ),
                        ],
                      ),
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
