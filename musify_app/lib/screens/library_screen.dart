import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/audio_provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/recent_songs_provider.dart';
import 'playlist_detail_screen.dart';
import '../widgets/musify_error_view.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlistsAsync = ref.watch(playlistsProvider);
    final favoritesAsync = ref.watch(favoritesProvider);
    final recentSongsAsync = ref.watch(recentSongsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Your Library',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(icon: const Icon(LucideIcons.search), onPressed: () {}),
            IconButton(icon: const Icon(LucideIcons.plus), onPressed: () {}),
          ],
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: AppTheme.neonGreen,
            labelColor: AppTheme.neonGreen,
            unselectedLabelColor: AppTheme.textSecondary,
            tabs: [
              Tab(text: 'Playlists'),
              Tab(text: 'Favorites'),
              Tab(text: 'Recent'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
             // Playlists
            playlistsAsync.when(
              data: (data) => ListView.builder(
                itemCount: data.length,
                itemBuilder: (context, index) {
                  final item = data[index];
                  return ListTile(
                    leading: const Icon(LucideIcons.listMusic, color: AppTheme.neonGreen),
                    title: Text(item.name, style: const TextStyle(color: Colors.white)),
                    subtitle: Text('${item.songs.length} songs', style: const TextStyle(color: Colors.grey)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlaylistDetailScreen(playlist: item),
                        ),
                      );
                    },
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.neonGreen)),
              error: (err, stack) => MusifyErrorView(
                error: err,
                onRetry: () => ref.refresh(playlistsProvider),
              ),
            ),
            
            // Favorites
            favoritesAsync.when(
              data: (favorites) => favorites.isEmpty 
                ? const Center(child: Text('No favorites yet', style: TextStyle(color: AppTheme.textSecondary)))
                : ListView.builder(
                    itemCount: favorites.length,
                    itemBuilder: (context, index) {
                      final item = favorites[index];
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: (item.imageUrl.startsWith('http')) 
                              ? Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover)
                              : Container(color: AppTheme.surface, width: 50, height: 50, child: const Icon(LucideIcons.music)),
                        ),
                        title: Text(item.title, style: const TextStyle(color: Colors.white)),
                        subtitle: Text(item.artist, style: TextStyle(color: Colors.grey[400])),
                        onTap: () {
                          ref.read(audioControllerProvider).playSong(item);
                        },
                      );
                    },
                ),
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.neonGreen)),
              error: (err, stack) => MusifyErrorView(
                error: err,
                onRetry: () => ref.refresh(favoritesProvider),
              ),
            ),

            // Recent
            recentSongsAsync.when(
              data: (songs) => songs.isEmpty 
                ? const Center(child: Text('No history yet', style: TextStyle(color: AppTheme.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    itemCount: songs.length,
                    itemBuilder: (context, index) {
                      final item = songs[index];
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: (item.imageUrl.startsWith('http')) 
                              ? CachedNetworkImage(imageUrl: item.imageUrl, width: 50, height: 50, fit: BoxFit.cover)
                              : Container(
                                  color: AppTheme.surface, 
                                  width: 50, 
                                  height: 50, 
                                  child: const Icon(LucideIcons.music, color: AppTheme.neonGreen)
                                ),
                        ),
                        title: Text(item.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: Text(item.artist, style: TextStyle(color: Colors.grey[400])),
                        trailing: const Icon(LucideIcons.playCircle, color: AppTheme.neonGreen, size: 28),
                        onTap: () {
                          ref.read(audioControllerProvider).playSong(item);
                        },
                      );
                    },
                ),
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.neonGreen)),
              error: (err, stack) => MusifyErrorView(
                error: err,
                onRetry: () => ref.refresh(recentSongsProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
