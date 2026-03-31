import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:just_audio/just_audio.dart' as ja;
import '../providers/audio_provider.dart';
import '../models/song_model.dart';
import '../theme/app_theme.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';

class MusicPage extends ConsumerStatefulWidget {
  const MusicPage({super.key});

  @override
  ConsumerState<MusicPage> createState() => _MusicPageState();
}

class _MusicPageState extends ConsumerState<MusicPage> {
  List files = [];
  int currentIndex = 0;
  List<String> favoriteSongs = [];

  @override
  void initState() {
    super.initState();
    loadSongs();
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final response = await Supabase.instance.client
          .from('favorites')
          .select('song');
      
      if (mounted) {
        setState(() {
          favoriteSongs = List<String>.from(response.map((item) => item['song']));
        });
      }
    } catch (e) {
      debugPrint("Error fetching favorites: $e");
    }
  }

  Future<void> toggleFavorite(String fileName) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to favorite songs")),
      );
      return;
    }

    final isFav = favoriteSongs.contains(fileName);

    try {
      if (isFav) {
        await Supabase.instance.client
            .from('favorites')
            .delete()
            .eq('song', fileName)
            .eq('user_id', user.id);
        
        if (mounted) {
          setState(() {
            favoriteSongs.remove(fileName);
          });
        }
      } else {
        await Supabase.instance.client.from('favorites').insert({
          'song': fileName,
          'user_id': user.id,
        });
        
        if (mounted) {
          setState(() {
            favoriteSongs.add(fileName);
          });
        }
      }
    } catch (e) {
      debugPrint("Error toggling favorite: $e");
    }
  }

  Future<void> loadSongs() async {
    final data = await Supabase.instance.client.storage
        .from('songs')
        .list();

    if (mounted) {
      setState(() {
        files = data;
      });
    }
  }

  void playSong(int index) async {
    if (index < 0 || index >= files.length) return;

    final fileName = files[index].name;
    final url = Supabase.instance.client.storage
        .from('songs')
        .getPublicUrl(fileName);

    final song = Song(
      id: fileName,
      title: fileName.replaceAll('.mp3', '').replaceAll(RegExp(r'(_|-)'), ' '),
      artist: 'Unknown Artist',
      imageUrl: 'https://images.unsplash.com/photo-1614613535308-eb5fbd3d2c17?q=80&w=2670&auto=format&fit=crop',
      url: url,
    );

    setState(() {
      currentIndex = index;
    });

    final audioController = ref.read(audioControllerProvider);
    await audioController.playSong(song);
  }

  void togglePlay() {
    final audioController = ref.read(audioControllerProvider);
    final isPlaying = ref.read(isPlayingProvider);

    if (isPlaying) {
      audioController.pause();
    } else {
      if (files.isNotEmpty) {
        audioController.play();
      }
    }
  }

  void nextSong() {
    if (files.isNotEmpty) {
      int nextIndex = (currentIndex + 1) % files.length;
      playSong(nextIndex);
    }
  }

  void previousSong() {
    if (files.isNotEmpty) {
      int prevIndex = (currentIndex - 1 + files.length) % files.length;
      playSong(prevIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = ref.watch(isPlayingProvider);
    final currentSong = ref.watch(currentSongProvider);
    final processingState = ref.watch(processingStateProvider).value ?? ja.ProcessingState.idle;
    final audioController = ref.watch(audioControllerProvider);
    final player = audioController.player;

    ref.listen<String?>(playbackErrorProvider, (previous, next) {
      if (next != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text("My Music")),
      body: Column(
        children: [
          // Player Controls
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.black.withAlpha(26),
            child: Column(
              children: [
                if (currentSong != null)
                  Text(
                    "Playing: ${currentSong.title}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                StreamBuilder<Duration>(
                  stream: player.positionStream,
                  builder: (context, snapshot) {
                    final position = snapshot.data ?? Duration.zero;
                    final duration = player.duration ?? Duration.zero;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ProgressBar(
                        progress: position,
                        total: duration,
                        buffered: player.bufferedPosition,
                        progressBarColor: AppTheme.neonGreen,
                        baseBarColor: Colors.white12,
                        bufferedBarColor: Colors.white24,
                        thumbColor: AppTheme.neonGreen,
                        timeLabelTextStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                        onSeek: (duration) async {
                          await audioController.seek(duration);
                        },
                      ),
                    );
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous),
                      onPressed: previousSong,
                    ),
                    const SizedBox(width: 20),
                    if (processingState == ja.ProcessingState.loading || processingState == ja.ProcessingState.buffering)
                      const SizedBox(
                        width: 48,
                        height: 48,
                        child: CircularProgressIndicator(strokeWidth: 3, color: AppTheme.neonGreen),
                      )
                    else
                      IconButton(
                        iconSize: 48,
                        icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle),
                        color: AppTheme.neonGreen,
                        onPressed: togglePlay,
                      ),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: const Icon(Icons.skip_next),
                      onPressed: nextSong,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: files.length,
              itemBuilder: (context, index) {
                final file = files[index];
                final isCurrent = currentSong?.id == file.name;
                final isFav = favoriteSongs.contains(file.name);
                final cleanedTitle = file.name.replaceAll('.mp3', '').replaceAll(RegExp(r'(_|-)'), ' ');

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: isCurrent ? AppTheme.neonGreen.withAlpha(26) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: isCurrent ? Border.all(color: AppTheme.neonGreen.withAlpha(128), width: 1) : null,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: isCurrent
                        ? (processingState == ja.ProcessingState.loading || processingState == ja.ProcessingState.buffering
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.neonGreen),
                              )
                            : Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: AppTheme.neonGreen))
                        : const Icon(Icons.music_note, color: AppTheme.textSecondary),
                    title: Text(
                      cleanedTitle,
                      style: TextStyle(
                        color: isCurrent ? AppTheme.neonGreen : AppTheme.textPrimary,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      isCurrent ? 'Now Playing' : 'Storage Song',
                      style: TextStyle(
                        color: isCurrent ? AppTheme.neonGreen.withAlpha(179) : AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isCurrent && (processingState == ja.ProcessingState.loading || processingState == ja.ProcessingState.buffering))
                           const Padding(
                             padding: EdgeInsets.only(right: 8),
                             child: Text('Buffering...', style: TextStyle(color: AppTheme.neonGreen, fontSize: 10)),
                           ),
                        IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.red : AppTheme.textSecondary,
                            size: 20,
                          ),
                          onPressed: () => toggleFavorite(file.name),
                        ),
                      ],
                    ),
                    onTap: () => playSong(index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

}
