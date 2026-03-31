import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:just_audio/just_audio.dart' as ja;
import '../providers/audio_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../providers/favorites_provider.dart';
import '../widgets/glass_container.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);
    final audioController = ref.watch(audioControllerProvider);
    final shuffleMode = ref.watch(shuffleModeProvider);
    final loopMode = ref.watch(loopModeProvider);
    final processingState = ref.watch(processingStateProvider).value ?? ja.ProcessingState.idle;
    final player = audioController.player;
    
    // Favorites watch
    final favoritesAsync = ref.watch(favoritesProvider);
    final isFav = favoritesAsync.value?.any((s) => s.id == currentSong?.id) ?? false;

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

    if (currentSong == null) {
      return const Scaffold(body: Center(child: Text("No song playing")));
    }

    final user = ref.read(authStateProvider).value;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronDown, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('NOW PLAYING', style: TextStyle(letterSpacing: 2, fontSize: 14, color: AppTheme.textSecondary)),
        centerTitle: true,
        actions: [
          if (user != null)
            IconButton(
              icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
              ),
              onPressed: () {
                debugPrint('Player Heart-Tapped: ${currentSong.title}');
                ref.read(favoritesProvider.notifier).toggleFavorite(currentSong);
              },
              color: isFav ? Colors.redAccent : AppTheme.textSecondary,
             ),
          IconButton(icon: const Icon(LucideIcons.moreVertical), onPressed: () {}),
        ],
      ),
      body: Stack(
        children: [
          // Background ambient blur layer based on cover art
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: currentSong.imageUrl.startsWith('http')
                    ? CachedNetworkImageProvider(currentSong.imageUrl) as ImageProvider
                    : AssetImage(currentSong.imageUrl),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(AppTheme.background.withAlpha(204), BlendMode.darken),
              ),
            ),
          ),
          Positioned(
            top: 200,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.neonGreen.withAlpha(128),
                    AppTheme.neonGreen.withAlpha(0),
                  ],
                  stops: const [0.2, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // Album Art Glass Card
                  Hero(
                    tag: 'album_art_${currentSong.id}',
                    child: GlassContainer(
                      padding: const EdgeInsets.all(12),
                      width: 300,
                      height: 300,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: currentSong.imageUrl.startsWith('http')
                            ? CachedNetworkImage(
                                imageUrl: currentSong.imageUrl,
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                currentSong.imageUrl,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                  // Song Info
                  Text(
                    currentSong.title,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentSong.artist,
                    style: const TextStyle(fontSize: 18, color: AppTheme.neonGreen),
                    maxLines: 1,
                  ),
                  const SizedBox(height: 40),
                  // Progress Bar
                  StreamBuilder<Duration>(
                    stream: player.positionStream,
                    builder: (context, snapshot) {
                      final position = snapshot.data ?? Duration.zero;
                      final total = player.duration ?? Duration.zero;
                      return ProgressBar(
                        progress: position,
                        total: total,
                        progressBarColor: AppTheme.neonGreen,
                        baseBarColor: Colors.white24,
                        thumbColor: Colors.white,
                        timeLabelTextStyle: const TextStyle(color: Colors.white54),
                        onSeek: (duration) {
                          audioController.seek(duration);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: Icon(
                          LucideIcons.shuffle,
                          size: 24,
                          color: shuffleMode ? AppTheme.neonGreen : AppTheme.textSecondary,
                        ),
                        onPressed: audioController.toggleShuffle,
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.skipBack, size: 36),
                        onPressed: audioController.seekToPrevious,
                      ),
                      if (processingState == ja.ProcessingState.loading || processingState == ja.ProcessingState.buffering)
                        const SizedBox(
                          width: 76,
                          height: 76,
                          child: CircularProgressIndicator(strokeWidth: 4, color: AppTheme.neonGreen),
                        )
                      else
                        GestureDetector(
                          onTap: () {
                            if (isPlaying) {
                              audioController.pause();
                            } else {
                              audioController.play();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.neonGreen,
                              boxShadow: [
                                BoxShadow(color: AppTheme.neonGreen.withAlpha(128), blurRadius: 20, spreadRadius: 5),
                              ],
                            ),
                            child: Icon(
                              isPlaying ? LucideIcons.pause : LucideIcons.play,
                              size: 36,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      IconButton(
                        icon: const Icon(LucideIcons.skipForward, size: 36),
                        onPressed: audioController.seekToNext,
                      ),
                      IconButton(
                        icon: Icon(
                          loopMode == ja.LoopMode.one ? LucideIcons.repeat1 : LucideIcons.repeat,
                          size: 24,
                          color: loopMode != ja.LoopMode.off ? AppTheme.neonGreen : AppTheme.textSecondary,
                        ),
                        onPressed: audioController.toggleLoopMode,
                      ),
                    ],
                  ),
                  const SizedBox(height: 60),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
