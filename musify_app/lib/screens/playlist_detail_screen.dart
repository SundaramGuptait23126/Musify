import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/playlist_model.dart';
import '../providers/audio_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/song_tile.dart';
import 'player_screen.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  final Playlist playlist;

  const PlaylistDetailScreen({
    super.key,
    required this.playlist,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(playlist.name, style: const TextStyle(color: AppTheme.neonGreen)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.neonGreen.withAlpha(150),
                    AppTheme.neonGreen.withAlpha(0),
                  ],
                  stops: const [0.2, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: playlist.songs.length,
                      itemBuilder: (context, index) {
                        final song = playlist.songs[index];
                        final isThisSongPlaying = currentSong?.id == song.id && isPlaying;

                        return SongTile(
                          song: song,
                          isPlaying: isThisSongPlaying,
                          onTap: () async {
                            final controller = ref.read(audioControllerProvider);
                            if (currentSong == null) {
                              await controller.initPlaylist(playlist.songs);
                              await controller.seekToIndex(index);
                            } else if (currentSong.id != song.id) {
                              // If changing playlists entirely, re-init.
                              final currentQueue = ref.read(currentQueueProvider);
                              if (currentQueue != playlist.songs) {
                                await controller.initPlaylist(playlist.songs);
                              }
                              await controller.seekToIndex(index);
                            }
                            await controller.play();

                            if (context.mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const PlayerScreen()),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
