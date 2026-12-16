import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/song.dart';

class LyricLine {
  final Duration time;
  final String text;
  const LyricLine(this.time, this.text);
}

class LyricsResult {
  final List<LyricLine> synced;
  final String plain;
  const LyricsResult(this.synced, this.plain);
  bool get isSynced => synced.isNotEmpty;
}

/// Finds lyrics for any song (also music stored on the phone) using the free
/// LRCLIB database. No account or key needed.
class LyricsService {
  static final Map<String, LyricsResult> _cache = {};
  static const _headers = {
    'User-Agent': 'Musixvoice/1.0.6 (https://github.com/EphraimSib/Musixvoice)',
  };

  static String _clean(String s) {
    var t = s.replaceAll(
        RegExp(r'\.(mp3|m4a|flac|wav|ogg|opus|aac)$', caseSensitive: false), '');
    t = t.replaceAll(RegExp(r'[\(\[].*?[\)\]]'), ' ');
    return t.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static Future<LyricsResult?> fetch(Song s) async {
    final cached = _cache[s.id];
    if (cached != null) return cached;
    try {
      final r = await _lookup(s);
      if (r != null) _cache[s.id] = r;
      return r;
    } catch (_) {
      return null;
    }
  }

  static Future<LyricsResult?> _lookup(Song s) async {
    final title = _clean(s.title);
    final artist = s.artist == 'Unknown artist' ? '' : _clean(s.artist);
    final secs = s.durationMs != null ? (s.durationMs! / 1000).round() : null;
    const wait = Duration(seconds: 10);

    if (artist.isNotEmpty) {
      final res = await http
          .get(
              Uri.https('lrclib.net', '/api/get', {
                'track_name': title,
                'artist_name': artist,
                if (secs != null) 'duration': '$secs',
              }),
              headers: _headers)
          .timeout(wait);
      if (res.statusCode == 200) {
        final r = _fromJson(jsonDecode(res.body));
        if (r != null) return r;
      }
    }
    final res = await http
        .get(Uri.https('lrclib.net', '/api/search', {
          'q': artist.isEmpty ? title : '$title $artist',
        }), headers: _headers)
        .timeout(wait);
    if (res.statusCode == 200) {
      final list = jsonDecode(res.body);
      if (list is List) {
        for (final e in list) {
          final r = _fromJson(e);
          if (r != null) return r;
        }
      }
    }
    return null;
  }

  static LyricsResult? _fromJson(dynamic j) {
    if (j is! Map) return null;
    final synced = _parse((j['syncedLyrics'] as String?) ?? '');
    final plain = ((j['plainLyrics'] as String?) ?? '').trim();
    if (synced.isEmpty && plain.isEmpty) return null;
    return LyricsResult(synced, plain);
  }

  static List<LyricLine> _parse(String lrc) {
    final re = RegExp(r'^\[(\d+):(\d+(?:\.\d+)?)\]\s*(.*)$');
    final out = <LyricLine>[];
    for (final line in lrc.split('\n')) {
      final m = re.firstMatch(line.trim());
      if (m == null) continue;
      final ms = ((int.parse(m.group(1)!) * 60 + double.parse(m.group(2)!)) * 1000).round();
      out.add(LyricLine(Duration(milliseconds: ms), m.group(3)!.trim()));
    }
    return out;
  }
}
