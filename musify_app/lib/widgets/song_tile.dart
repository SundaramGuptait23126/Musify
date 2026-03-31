import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/song_model.dart';
import '../theme/app_theme.dart';
import '../providers/favorites_provider.dart';
import 'glass_container.dart';

class SongTile extends ConsumerWidget {
  final Song song;
  final VoidCallback onTap;
  final bool isPlaying;

  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.isPlaying = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);
    final isFav = favoritesAsync.value?.any((s) => s.id == song.id) ?? false;

    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            splashColor: AppTheme.neonGreen.withAlpha(50),
            highlightColor: AppTheme.neonGreen.withAlpha(20),
            child: GlassContainer(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: song.imageUrl.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: song.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[900],
                              child: const Icon(LucideIcons.music, color: Colors.white54),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[900],
                              child: const Icon(LucideIcons.music, color: Colors.red),
                            ),
                          )
                        : Image.asset(
                            song.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          style: TextStyle(
                            color: isPlaying ? AppTheme.neonGreen : Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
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
                  ),
                  IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                    ),
                    onPressed: () {
                      ref.read(favoritesProvider.notifier).toggleFavorite(song);
                    },
                    color: isFav ? Colors.redAccent : AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  if (isPlaying)
                    const Icon(
                      LucideIcons.play,
                      color: AppTheme.neonGreen,
                      size: 20,
                    )
                  else
                    const Icon(
                      LucideIcons.play,
                      color: Colors.white54,
                      size: 20,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
