import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../models/song_model.dart';
import '../services/supabase_service.dart';
import '../providers/audio_provider.dart';
import '../widgets/musify_error_view.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  bool _isLoading = false;
  List<Song> _results = [];
  Object? _error;

  final List<String> recentSearches = [
    'Arijit Singh',
    'Synthwave Driver',
    'Top 50 Global',
    'Chill Vibes',
  ];

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _isSearching = true;
      _error = null;
    });

    try {
      final allSongs = await SupabaseService().fetchSongs();
      setState(() {
        _results = allSongs
            .where((s) =>
                s.title.toLowerCase().contains(query.toLowerCase()) ||
                s.artist.toLowerCase().contains(query.toLowerCase()))
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Search error: $e');
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: TextFormField(
                controller: _searchController,
                style: const TextStyle(color: AppTheme.textPrimary),
                textInputAction: TextInputAction.search,
                onFieldSubmitted: _performSearch,
                decoration: InputDecoration(
                  hintText: 'Songs, Artists...',
                  hintStyle: const TextStyle(color: AppTheme.textSecondary),
                  prefixIcon: const Icon(LucideIcons.search, color: AppTheme.textSecondary),
                  suffixIcon: _isSearching
                      ? IconButton(
                          icon: const Icon(LucideIcons.x, color: AppTheme.textSecondary),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _isSearching = false;
                              _results = [];
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppTheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.neonGreen),
                  ),
                ),
              ),
            ),
            if (!_isSearching) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: const Text(
                  'Recent Searches',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: recentSearches.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: const Icon(LucideIcons.history, color: AppTheme.textSecondary),
                      title: Text(
                        recentSearches[index],
                        style: const TextStyle(color: AppTheme.textPrimary),
                      ),
                      onTap: () {
                        _searchController.text = recentSearches[index];
                        _performSearch(recentSearches[index]);
                      },
                    );
                  },
                ),
              ),
            ] else if (_error != null) ...[
              Expanded(
                child: MusifyErrorView(
                  error: _error!,
                  onRetry: () => _performSearch(_searchController.text),
                ),
              ),
            ] else if (_isLoading) ...[
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.neonGreen),
                ),
              ),
            ] else ...[
              Expanded(
                child: _results.isEmpty
                    ? const Center(child: Text('No results found', style: TextStyle(color: AppTheme.textSecondary)))
                    : ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (context, index) {
                          final song = _results[index];
                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: song.imageUrl,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => Container(
                                  color: AppTheme.surface,
                                  child: const Icon(LucideIcons.music, color: AppTheme.textSecondary),
                                ),
                              ),
                            ),
                            title: Text(song.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            subtitle: Text(song.artist, style: const TextStyle(color: AppTheme.textSecondary)),
                            onTap: () {
                              ref.read(audioControllerProvider).playSong(song);
                            },
                          );
                        },
                      ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
