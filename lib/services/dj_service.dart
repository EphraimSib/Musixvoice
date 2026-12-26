import 'dart:convert';
import '../models/song.dart';
import 'services.dart';

class DjReply {
  final String say;
  const DjReply(this.say);
}

/// The voice DJ. Simple commands are understood on the phone (no key, no
/// internet). Open questions and mood requests go to the user's AI.
class DjService {
  static String _norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r"[^a-z0-9\s]"), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static Future<DjReply> handle(String raw) async {
    final said = raw.trim();
    if (said.isEmpty) {
      return const DjReply('I did not hear anything. Tap the mic and try again.');
    }
    final local = await _local(_norm(said));
    if (local != null) return DjReply(local);
    if (!ai.hasKey) {
      return const DjReply(
          "I didn't understand that. Try: play [song name], pause, next, or add an AI key in Settings for questions and moods.");
    }
    return _askAi(said);
  }

  // ---------------------------------------------------------- local commands

  static Future<String?> _local(String q) async {
    final cur = player.current;

    if (const {'pause', 'stop', 'stop music', 'pause music', 'pause the music', 'stop the music'}
        .contains(q)) {
      if (player.playing) await player.toggle();
      return 'Paused.';
    }
    if (const {'play', 'resume', 'continue', 'play music', 'resume music', 'play the music'}
        .contains(q)) {
      if (cur == null) return 'Nothing is queued yet. Say: play and a song name.';
      if (!player.playing) await player.toggle();
      return 'Playing.';
    }
    if (q == 'next' || q == 'skip' || q.contains('next song') || q.contains('skip this')) {
      await player.next();
      return 'Next song.';
    }
    if (q == 'previous' || q == 'go back' || q.contains('previous song') || q.contains('last song')) {
      await player.previous();
      return 'Previous song.';
    }
    if (q.contains('what is playing') ||
        q.contains('whats playing') ||
        q.contains('what song') ||
        q.contains('who sings') ||
        q.contains('who is this')) {
      return cur == null ? 'Nothing is playing.' : 'Now playing ${cur.title} by ${cur.artist}.';
    }
    if (q.contains('favorite') || q.contains('favourite') || q.contains('like this')) {
      if (cur == null) return 'Nothing is playing.';
      if (!library.isFavorite(cur)) library.toggleFavorite(cur);
      return 'Added ${cur.title} to your favorites.';
    }
    final sleep = RegExp(r'sleep (?:in|after|for) (\d+) (?:minute|minutes|min)').firstMatch(q);
    if (sleep != null) {
      final n = int.parse(sleep.group(1)!);
      player.setSleepTimer(Duration(minutes: n));
      return 'Sleep timer set for $n minutes.';
    }
    if (q.contains('cancel sleep') || q.contains('stop sleep timer')) {
      player.setSleepTimer(null);
      return 'Sleep timer cancelled.';
    }
    if (q.contains('3d') || q.contains('three d') || q.contains('surround')) {
      await settings.update(() => settings.soundMode = 1);
      await player.applySound();
      return '3D sound is on.';
    }
    if (q.contains('normal sound') || q.contains('2d sound') || q.contains('sound off')) {
      await settings.update(() => settings.soundMode = 0);
      await player.applySound();
      return 'Normal sound.';
    }
    if (q.contains('more bass') || q.contains('bass boost') || q.contains('boost the bass')) {
      if (!player.effectsActive) {
        return 'Switch the equalizer on in Settings, Advanced Audio, then reopen the app to use bass boost.';
      }
      await settings.update(() => settings.bassBoost = (settings.bassBoost + 0.25).clamp(0.0, 1.0).toDouble());
      await player.applyEqNow();
      return 'More bass.';
    }
    if (q.contains('less bass')) {
      if (!player.effectsActive) return 'The equalizer is off.';
      await settings.update(() => settings.bassBoost = (settings.bassBoost - 0.25).clamp(0.0, 1.0).toDouble());
      await player.applyEqNow();
      return 'Less bass.';
    }

    final m = RegExp(r'^(?:play|put on|start)\s+(.+)$').firstMatch(q);
    if (m != null) {
      var rest = m.group(1)!.trim();
      var artistOnly = false;
      for (final p in const ['songs by ', 'music by ', 'something by ', 'anything by ', 'songs from ']) {
        if (rest.startsWith(p)) {
          rest = rest.substring(p.length);
          artistOnly = true;
        }
      }
      for (final p in const ['the song ', 'song ', 'the track ', 'track ']) {
        if (rest.startsWith(p)) rest = rest.substring(p.length);
      }
      final found = _find(rest, artistOnly);
      if (found != null) {
        await player.playQueue(found, 0);
        return found.length > 1
            ? 'Playing ${found.length} songs by ${found.first.artist}.'
            : 'Playing ${found.first.title} by ${found.first.artist}.';
      }
      // Mood or unknown words: let the AI try if there is a key.
      if (ai.hasKey) return null;
      return 'I couldn\'t find "$rest" on your phone. You can search for it in Explore.';
    }
    return null;
  }

  /// Best match from the songs on the phone, or null.
  static List<Song>? _find(String what, bool artistOnly) {
    final words = what.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return null;
    Song? best;
    var bestScore = 0.0;
    var artistMatch = false;
    for (final s in library.local) {
      final t = _norm(s.title);
      final a = _norm(s.artist);
      double score = 0;
      var byArtist = false;
      if (!artistOnly) {
        if (t == what) {
          score = 100;
        } else if (t.contains(what)) {
          score = 80;
        } else if (t.length >= 4 && what.contains(t)) {
          score = 70;
        }
      }
      if (a == what) {
        if (score < 60) {
          score = 60;
          byArtist = true;
        }
      } else if (a.contains(what) && what.length >= 3) {
        if (score < 50) {
          score = 50;
          byArtist = true;
        }
      }
      if (score == 0 && !artistOnly) {
        final hay = '$t $a';
        final hit = words.where(hay.contains).length;
        final ratio = hit / words.length;
        if (ratio >= 0.6) score = 40 * ratio;
      }
      if (score > bestScore) {
        bestScore = score;
        best = s;
        artistMatch = byArtist;
      }
    }
    if (best == null || bestScore < 24) return null;
    if (artistMatch) {
      final list = library.local.where((s) => s.artist == best!.artist).toList()
        ..sort((x, y) => x.title.compareTo(y.title));
      return list;
    }
    return [best];
  }

  // -------------------------------------------------------------------- AI

  static Future<DjReply> _askAi(String said) async {
    final all = library.local;
    final step = all.length > 80 ? (all.length / 80).ceil() : 1;
    final lib = <Song>[for (var i = 0; i < all.length; i += step) all[i]];
    final genres = (library.genreCounts.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(5)
        .map((e) => e.key)
        .join(', ');
    final cur = player.current;
    final prompt = StringBuffer()
      ..writeln('Now playing: ${cur == null ? 'nothing' : '${cur.title} by ${cur.artist}'}')
      ..writeln('Top genres: ${genres.isEmpty ? 'unknown' : genres}')
      ..writeln('LIBRARY:');
    for (var i = 0; i < lib.length; i++) {
      prompt.writeln('${i + 1}. ${lib[i].title} - ${lib[i].artist}');
    }
    prompt.writeln('Request: $said');
    const system =
        'You are the DJ inside the Musixvoice music player. Reply with JSON only, no other text: '
        '{"play":[numbers],"say":"reply"}. "play" lists song numbers from LIBRARY to play, in order '
        '(empty list if none). "say" is a friendly reply of at most 2 short sentences. For questions '
        'about music, answer in "say" and leave "play" empty. Only use numbers that exist in LIBRARY. '
        'Never quote song lyrics.';
    try {
      final text = await ai.ask(prompt.toString(), system: system, maxTokens: 400);
      final a = text.indexOf('{');
      final b = text.lastIndexOf('}');
      if (a < 0 || b <= a) return DjReply(text.length > 400 ? text.substring(0, 400) : text);
      final j = jsonDecode(text.substring(a, b + 1)) as Map<String, dynamic>;
      final say = (j['say'] as String?)?.trim() ?? '';
      final picks = <Song>[];
      final raw = j['play'];
      if (raw is List) {
        for (final n in raw) {
          final i = (n as num).toInt() - 1;
          if (i >= 0 && i < lib.length) picks.add(lib[i]);
        }
      }
      if (picks.isNotEmpty) {
        await player.playQueue(picks, 0);
        return DjReply(say.isEmpty ? 'Playing ${picks.length} songs for you.' : say);
      }
      return DjReply(say.isEmpty ? "I couldn't find a match in your library." : say);
    } catch (e) {
      return DjReply(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}
