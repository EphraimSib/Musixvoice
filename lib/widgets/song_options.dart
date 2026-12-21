import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/song.dart';
import '../services/services.dart';
import '../theme/app_themes.dart';
import 'glass.dart';
import 'song_tile.dart';

void _snack(BuildContext c, String m) {
  if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));
}

/// The panel that opens when a song is held down.
void showSongOptions(BuildContext context, Song song) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) {
      final t = ThemeScope.of(ctx);
      Widget item(IconData icon, String label, VoidCallback onTap, {Color? color}) =>
          ListTile(
            leading: Icon(icon, color: color ?? t.accent),
            title: Text(label, style: TextStyle(color: color ?? t.text)),
            onTap: () {
              Navigator.pop(ctx);
              onTap();
            },
          );
      return Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.background[1].withOpacity(0.97),
          borderRadius: BorderRadius.circular(24),
        ),
        child: SafeArea(
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(8), children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Row(children: [
                Artwork(song: song, size: 48, radius: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: t.text, fontSize: 16, fontWeight: FontWeight.w700)),
                    Text(song.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: t.subtext, fontSize: 13)),
                  ]),
                ),
              ]),
            ),
            item(Icons.skip_next_rounded, 'Play next', () {
              player.playNext(song);
              _snack(context, 'Playing next');
            }),
            item(Icons.queue_music_rounded, 'Add to queue', () {
              player.addToQueue(song);
              _snack(context, 'Added to queue');
            }),
            item(Icons.playlist_add_rounded, 'Add to playlist',
                () => showAddToPlaylist(context, song)),
            item(
                library.isFavorite(song)
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                library.isFavorite(song) ? 'Remove from favorites' : 'Add to favorites',
                () => library.toggleFavorite(song)),
            item(Icons.person_rounded, 'Artist info', () => showArtistInfo(context, song)),
            item(Icons.info_outline_rounded, 'Song info', () => _songInfo(context, song)),
            if (song.isLocal) ...[
              item(Icons.visibility_off_rounded, 'Remove from list', () async {
                await library.hideSong(song);
                player.removeFromQueue(song.id);
                _snack(context, 'Removed from Musixvoice. The file is still on your phone.');
              }),
              item(Icons.delete_forever_rounded, 'Delete from storage',
                  () => _confirmDelete(context, song),
                  color: Colors.redAccent),
            ],
          ]),
        ),
      );
    },
  );
}

Future<void> _confirmDelete(BuildContext context, Song song) async {
  if (player.current?.id == song.id) {
    _snack(context, 'This song is playing. Skip it first, then delete it.');
    return;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete from phone?'),
      content: Text(
          '"${song.title}" will be deleted from your phone\'s storage. This cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final done = await library.deleteFromStorage(song);
  if (done) player.removeFromQueue(song.id);
  _snack(context, done ? 'Deleted from your phone' : 'Could not delete this song');
}

void _songInfo(BuildContext context, Song s) {
  final secs = s.durationMs == null ? null : (s.durationMs! / 1000).round();
  final lines = <String>[
    'Title: ${s.title}',
    'Artist: ${s.artist}',
    if (s.album != null) 'Album: ${s.album}',
    if (secs != null) 'Length: ${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}',
    if (s.filePath != null) 'File: ${s.filePath}',
    s.isLocal ? 'Source: this phone' : 'Source: online',
  ];
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Song info'),
      content: Text(lines.join('\n')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
    ),
  );
}

// ------------------------------------------------------------- artist info

/// Short biography from Wikipedia, only if the page is about a musician.
Future<String?> _bio(String artist) async {
  if (artist.trim().isEmpty || artist == 'Unknown artist') return null;
  try {
    final name = artist.split(RegExp(r'\s+(feat\.?|ft\.?|x|&)\s+', caseSensitive: false)).first;
    final r = await http
        .get(
            Uri.https('en.wikipedia.org', '/api/rest_v1/page/summary/${Uri.encodeComponent(name.trim())}'),
            headers: {'User-Agent': 'Musixvoice/1.0.7 (https://github.com/EphraimSib/Musixvoice)'})
        .timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) return null;
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    if (j['type'] == 'disambiguation') return null;
    final desc = ((j['description'] as String?) ?? '').toLowerCase();
    const words = ['singer', 'rapper', 'musician', 'band', 'producer', 'dj', 'composer', 'songwriter', 'vocal', 'duo', 'group'];
    if (!words.any(desc.contains)) return null;
    final text = (j['extract'] as String?)?.trim();
    return (text == null || text.isEmpty) ? null : text;
  } catch (_) {
    return null;
  }
}

void showArtistInfo(BuildContext context, Song song) {
  final artist = song.artist;
  final mine = library.local.where((s) => s.artist == artist).toList();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final t = ThemeScope.of(ctx);
      return Container(
        height: MediaQuery.of(ctx).size.height * 0.75,
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: t.background[1].withOpacity(0.97),
          borderRadius: BorderRadius.circular(24),
        ),
        child: ListView(children: [
          Text(artist,
              style: TextStyle(color: t.text, fontSize: 24, fontWeight: FontWeight.w700)),
          Text('${mine.length} song${mine.length == 1 ? '' : 's'} in your library',
              style: TextStyle(color: t.subtext)),
          const SizedBox(height: 14),
          FutureBuilder<String?>(
            future: _bio(artist),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                    padding: EdgeInsets.all(10),
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
              }
              final b = snap.data;
              if (b == null) {
                return Text('No online biography found for this artist.',
                    style: TextStyle(color: t.subtext));
              }
              return GlassCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(b, style: TextStyle(color: t.text, height: 1.4)),
                  const SizedBox(height: 8),
                  Text('From Wikipedia. It may not always match the right artist.',
                      style: TextStyle(color: t.subtext, fontSize: 11)),
                ]),
              );
            },
          ),
          if (mine.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Songs on your phone',
                style: TextStyle(color: t.text, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (var i = 0; i < mine.length; i++)
              SongTile(
                song: mine[i],
                onTap: () {
                  player.playQueue(mine, i);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ]),
      );
    },
  );
}
