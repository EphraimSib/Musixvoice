import 'package:flutter/material.dart';
import '../services/services.dart';
import '../theme/app_themes.dart';
import '../widgets/glass.dart';

/// Shows the how-to-use guide. [force] shows it even if the user hid it.
void showTipsIfNeeded(BuildContext context, {bool force = false}) {
  if (!force && settings.hideTips) return;
  Navigator.of(context).push(PageRouteBuilder(
    opaque: true,
    pageBuilder: (_, __, ___) => const TipsScreen(),
    transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
  ));
}

class _Tip {
  final IconData icon;
  final String title;
  final String body;
  const _Tip(this.icon, this.title, this.body);
}

const _tips = <_Tip>[
  _Tip(Icons.waving_hand_rounded, 'Welcome to Musixvoice',
      'A quick tour of how to use the app. It only takes a minute.'),
  _Tip(Icons.tab_rounded, 'Move around',
      'Home, Explore, Library and AI are at the top of every screen. Tap one to switch.'),
  _Tip(Icons.settings_rounded, 'Open Settings',
      'Swipe left anywhere on the screen, or long-press the "Musixvoice" title on Home.'),
  _Tip(Icons.key_rounded, 'Add your AI key',
      'Go to Settings, then AI Assistant. Pick your provider (DeepSeek, Claude, OpenAI, Gemini and more, or your own), paste your key and tap Test key. It stays on your phone.'),
  _Tip(Icons.mic_rounded, 'Talk to your AI DJ',
      'Tap the microphone in the Home search bar and say: play [song or artist], pause, next, what is playing, or ask for a mood like play something chill.'),
  _Tip(Icons.touch_app_rounded, 'Hold a song for more',
      'Press and hold any song to play it next, add it to a playlist or queue, see the artist, or delete it.'),
  _Tip(Icons.queue_music_rounded, 'Now Playing tools',
      'In the full player: sound modes (3D), lyrics, loop a part of the song, equalizer and the heart.'),
  _Tip(Icons.play_circle_rounded, 'Mini player',
      'The bar at the bottom controls the music. Tap it to open the full player.'),
  _Tip(Icons.workspace_premium_rounded, 'Pro features',
      'Extra themes, visualizers and Advanced Audio are marked PRO. You can look at them free.'),
];

class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    final tip = _tips[_i];
    final last = _i == _tips.length - 1;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(children: [
            Row(children: [
              IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 30)),
              const SizedBox(width: 8),
              const Text('Musixvoice tips',
                  style: TextStyle(
                      color: Colors.white, fontSize: 24, fontWeight: FontWeight.w500)),
              const Spacer(),
              Text('${_i + 1}/${_tips.length}',
                  style: const TextStyle(color: Colors.white54)),
            ]),
            Expanded(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: t.accent.withOpacity(0.15),
                      border: Border.all(color: t.accent, width: 3),
                    ),
                    child: Icon(tip.icon, color: t.accent, size: 54),
                  ),
                  const SizedBox(height: 36),
                  Text(tip.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 28, fontWeight: FontWeight.w400)),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(tip.body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 17, height: 1.4)),
                  ),
                ]),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: t.accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              onPressed: () {
                if (last) {
                  Navigator.pop(context);
                } else {
                  setState(() => _i++);
                }
              },
              child: Text(last ? 'START LISTENING' : 'NEXT',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () {
                settings.update(() => settings.hideTips = true);
                Navigator.pop(context);
              },
              child: const Text("Don't show again",
                  style: TextStyle(color: Colors.white54, fontSize: 15)),
            ),
          ]),
        ),
      ),
    );
  }
}
