import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:just_audio/just_audio.dart' as ja;
import '../models/song_model.dart';
import '../theme/app_theme.dart';
import '../providers/audio_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/favorites_provider.dart';
import 'create_playlist_dialog.dart';

class SongCard extends ConsumerWidget {
  final Song song;
  final VoidCallback onTap;

  const SongCard({
    super.key,
    required this.song,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);
    final processingState = ref.watch(processingStateProvider).value ?? ja.ProcessingState.idle;
    final isThisSongPlaying = currentSong?.id == song.id;
    final isBuffering = isThisSongPlaying && (processingState == ja.ProcessingState.loading || processingState == ja.ProcessingState.buffering);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(77),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                   ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: song.imageUrl.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: song.imageUrl,
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            song.imageUrl,
                            fit: BoxFit.cover,
                          ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withAlpha(102),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                   if (isThisSongPlaying)
                      Center(
                       child: Container(
                         padding: const EdgeInsets.all(12),
                         decoration: BoxDecoration(
                           color: AppTheme.neonGreen.withAlpha(51),
                           shape: BoxShape.circle,
                           boxShadow: [
                             BoxShadow(
                               color: AppTheme.neonGreen.withAlpha(128),
                               blurRadius: 15,
                               spreadRadius: 2,
                             ),
                           ],
                         ),
                         child: isBuffering
                             ? const SizedBox(
                                 width: 32,
                                 height: 32,
                                 child: CircularProgressIndicator(strokeWidth: 3, color: AppTheme.neonGreen),
                               )
                             : Icon(
                                 isPlaying ? LucideIcons.pause : LucideIcons.play,
                                 color: AppTheme.neonGreen,
                                 size: 32,
                               ),
                       ),
                     )
                   else
                      Center(
                       child: Container(
                         padding: const EdgeInsets.all(12),
                         decoration: BoxDecoration(
                           color: AppTheme.neonGreen.withAlpha(153),
                           shape: BoxShape.circle,
                         ),
                         child: const Icon(
                           LucideIcons.play,
                           color: Colors.black,
                           size: 24,
                         ),
                       ),
                     ),
                    // Favorite Toggle
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          debugPrint('Song Card Heart-Tapped: ${song.title}');
                          ref.read(favoritesProvider.notifier).toggleFavorite(song);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(100),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              ref.watch(favoritesProvider).value?.any((s) => s.id == song.id) ?? false
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: ref.watch(favoritesProvider).value?.any((s) => s.id == song.id) ?? false
                                  ? Colors.redAccent
                                  : Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // More Options Toggle
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => _showPlaylistMenu(context, ref),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(150),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(LucideIcons.moreVertical, size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            song.title,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            song.artist,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showPlaylistMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(LucideIcons.listPlus, color: AppTheme.neonGreen),
            title: const Text('Add to Playlist', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              // Show playlist selection dialog
              _showPlaylistSelectionDialog(context, ref);
            },
          ),
          ListTile(
            leading: const Icon(LucideIcons.share2, color: AppTheme.neonGreen),
            title: const Text('Share Song', style: TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _showPlaylistSelectionDialog(BuildContext context, WidgetRef ref) {
    final playlistsAsync = ref.watch(playlistsProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add to Playlist', style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: double.maxFinite,
          child: playlistsAsync.when(
            data: (playlists) => ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  leading: const Icon(LucideIcons.plus, color: AppTheme.neonGreen),
                  title: const Text('Create New Playlist', style: TextStyle(color: AppTheme.neonGreen)),
                  onTap: () {
                    Navigator.pop(context);
                    showDialog(
                      context: context,
                      builder: (context) => const CreatePlaylistDialog(),
                    );
                  },
                ),
                ...playlists.map((playlist) => ListTile(
                      leading: const Icon(LucideIcons.list, color: AppTheme.textSecondary),
                      title: Text(playlist.name, style: const TextStyle(color: Colors.white)),
                      onTap: () async {
                        await ref.read(playlistsProvider.notifier).addSongToPlaylist(playlist.id, song.id);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added to ${playlist.name}')),
                        );
                      },
                    )),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.neonGreen)),
            error: (err, stack) => Text('Error: $err', style: const TextStyle(color: Colors.red)),
          ),
        ),
      ),
    );
  }
}
