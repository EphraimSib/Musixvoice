import 'upgrade_screen.dart';
import 'tips_screen.dart';
import 'legal_screen.dart';
import '../widgets/song_tile.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_info.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../services/ai_service.dart';
import '../services/device_media.dart';
import '../services/services.dart';
import '../theme/app_themes.dart';
import '../widgets/glass.dart';
import '../widgets/visualizer.dart';

// ---------------------------------------------------------------- themes

void showThemePicker(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final t = ThemeScope.of(ctx);
      return Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: t.background[1].withOpacity(0.97),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const SafeArea(child: ThemeGrid()),
      );
    },
  );
}

class ThemeGrid extends StatefulWidget {
  const ThemeGrid({super.key});

  @override
  State<ThemeGrid> createState() => _ThemeGridState();
}

class _ThemeGridState extends State<ThemeGrid> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Widget _tile(BuildContext context, MvTheme th, MvTheme t) {
    final locked = th.pro && !settings.isPro;
    return GestureDetector(
      onTap: () {
        if (th.pro && !requirePro(context)) return;
        themeController.set(th);
      },
      child: SizedBox(
        width: 84,
        child: Column(children: [
          Stack(children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: th.background),
                border: Border.all(
                    color: th.id == t.id ? Colors.white : Colors.white24,
                    width: th.id == t.id ? 3 : 1),
              ),
              child: Center(
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: th.accent,
                      boxShadow: [BoxShadow(color: th.accent.withOpacity(0.7), blurRadius: 12)]),
                ),
              ),
            ),
            if (locked)
              const Positioned(
                top: 6,
                right: 6,
                child: Icon(Icons.lock_rounded, size: 15, color: Colors.white70),
              ),
          ]),
          const SizedBox(height: 6),
          Text(th.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: t.subtext, fontSize: 12)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    const perPage = 6;
    final all = MvThemes.all;
    final pageCount = (all.length / perPage).ceil();
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text('Themes',
                  style: TextStyle(color: t.text, fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            Text(_page == 0 ? 'Swipe left for more' : '${_page + 1} / $pageCount',
                style: TextStyle(color: t.subtext, fontSize: 12)),
          ]),
          const SizedBox(height: 14),
          SizedBox(
            height: 228,
            child: PageView.builder(
              controller: _pages,
              itemCount: pageCount,
              onPageChanged: (p) => setState(() => _page = p),
              itemBuilder: (context, p) {
                final items = all.skip(p * perPage).take(perPage).toList();
                Widget row(int start) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (var k = start; k < start + 3; k++)
                          k < items.length
                              ? _tile(context, items[k], t)
                              : const SizedBox(width: 84),
                      ],
                    );
                return Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [row(0), const SizedBox(height: 14), row(3)]);
              },
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (var d = 0; d < pageCount; d++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: d == _page ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: d == _page ? t.accent : Colors.white24,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ]),
          ),
        ]);
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _items = <(IconData, String, String)>[
    (Icons.palette_outlined, 'Look & Feel', 'Themes, Colors, Animations'),
    (Icons.graphic_eq_rounded, 'Visualizer', 'Style, Type & Customization'),
    (Icons.volume_up_rounded, 'Advanced Audio', 'Equalizer, Pitch, Fade, Loudness (Pro)'),
    (Icons.dashboard_customize_outlined, 'User Interface', 'Customize UI, Tabs, Styles etc.'),
    (Icons.smartphone_rounded, 'Full Player', 'Customize Now Playing Screen'),
    (Icons.folder_outlined, 'Files & Folder', 'Music access, Include or Exclude Folder'),
    (Icons.tune_rounded, 'Advanced', 'Sleep timer, Reset, Advanced Options'),
    (Icons.auto_awesome_outlined, 'AI Assistant', 'API key for taste analysis & mood mixes'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(children: [
                GlassIcon(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.pop(context)),
                const SizedBox(width: 14),
                Text('Settings',
                    style: TextStyle(
                        color: t.text, fontSize: 26, fontWeight: FontWeight.w700)),
              ]),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                itemCount: _items.length + 1,
                itemBuilder: (context, i) {
                  if (i == _items.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Column(children: [
                        Text('$appName v$appVersion',
                            style: TextStyle(
                                color: t.text,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text('Built by $appAuthor',
                            style: TextStyle(color: t.subtext, fontSize: 12)),
                      ]),
                    );
                  }
                  final it = _items[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => SettingsPage(index: i, title: it.$2))),
                      child: Row(children: [
                        Icon(it.$1, color: t.accent, size: 30),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(it.$2,
                                    style: TextStyle(
                                        color: t.text,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text(it.$3,
                                    style: TextStyle(color: t.subtext, fontSize: 13)),
                              ]),
                        ),
                        Icon(Icons.chevron_right_rounded, color: t.subtext),
                      ]),
                    ),
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  final int index;
  final String title;
  const SettingsPage({super.key, required this.index, required this.title});

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(children: [
                GlassIcon(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.pop(context)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(title,
                      style: TextStyle(
                          color: t.text, fontSize: 24, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([settings, library, player]),
                builder: (context, _) => ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                  children: _body(context),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context) {
    switch (index) {
      case 0:
        return _lookAndFeel(context);
      case 1:
        return _visualizer(context);
      case 2:
        return _audio(context);
      case 3:
        return _userInterface(context);
      case 4:
        return _fullPlayer(context);
      case 5:
        return _files(context);
      case 6:
        return _advanced(context);
      default:
        return [const _AiKeyCard()];
    }
  }

  // ---- pages ----

  List<Widget> _lookAndFeel(BuildContext c) => [
        const GlassCard(child: ThemeGrid()),
        _gap,
        _slider(c, 'Glass blur', '${settings.blur.round()}', settings.blur, 0, 30, 30,
            (v) => settings.update(() => settings.blur = v)),
        _gap,
        _switch(c, 'Background glow', 'Soft coloured light behind the screens',
            settings.glow, (v) => settings.update(() => settings.glow = v)),
        _gap,
        _switch(c, 'Animations', 'Pulsing glow around the cover while playing',
            settings.animations, (v) => settings.update(() => settings.animations = v)),
      ];

  List<Widget> _visualizer(BuildContext c) {
    final t = ThemeScope.of(c);
    return [
      _switch(c, 'Show visualizer', 'On the Now Playing screen',
          settings.visualizerOn, (v) => settings.update(() => settings.visualizerOn = v)),
      _gap,
      _choice(
          c,
          'Style',
          const ['Bars', 'Wave', 'Dots', 'Radial (Pro)', 'Fill (Pro)'],
          settings.visualizerStyle, (i) {
        if (i >= 3 && !requirePro(c)) return;
        settings.update(() => settings.visualizerStyle = i);
      }),
      _gap,
      _slider(c, 'Detail', '${settings.visualizerBars}', settings.visualizerBars.toDouble(),
          12, 48, 36, (v) => settings.update(() => settings.visualizerBars = v.round())),
      _gap,
      GlassCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Preview',
              style: TextStyle(color: t.text, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          AudioVisualizer(
            playing: true,
            color: t.accent,
            color2: t.accent2,
            style: settings.visualizerStyle,
            bars: settings.visualizerBars,
            height: 60,
          ),
          const SizedBox(height: 6),
          Text('The visualizer moves while music plays. It does not read the sound itself.',
              style: TextStyle(color: t.subtext, fontSize: 12)),
        ]),
      ),
    ];
  }

  List<Widget> _audio(BuildContext c) => [
        _slider(c, 'Playback speed', '${settings.speed.toStringAsFixed(2)}x',
            settings.speed, 0.5, 2.0, 30, (v) {
          settings.update(() => settings.speed = double.parse(v.toStringAsFixed(2)));
        }, onEnd: (_) => player.applySettings()),
        _gap,
        _pro(
            c,
            'Pitch',
            'Raise or lower the key of songs',
            () => _slider(c, 'Pitch', '${settings.pitch.toStringAsFixed(2)}x',
                    settings.pitch, 0.8, 1.2, 40, (v) {
                  settings.update(
                      () => settings.pitch = double.parse(v.toStringAsFixed(2)));
                }, onEnd: (_) => player.applySettings())),
        _gap,
        _switch(c, 'Skip silence', 'Jump over quiet gaps in songs', settings.skipSilence,
            (v) {
          settings.update(() => settings.skipSilence = v);
          player.applySettings();
        }),
        _gap,
        _pro(
            c,
            'Fade in and out',
            'Smooth volume when you play or pause',
            () => _switch(c, 'Fade in and out', 'Smooth volume when you play or pause',
                settings.fadePlayPause,
                (v) => settings.update(() => settings.fadePlayPause = v))),
        _gap,
        _slider(
            c,
            settings.isPro ? 'Loudness boost (up to +12 dB)' : 'Loudness boost',
            '+${settings.loudnessGain.toStringAsFixed(1)} dB',
            settings.loudnessGain,
            0,
            settings.isPro ? 12.0 : 6.0,
            settings.isPro ? 24 : 12,
            (v) => settings.update(() => settings.loudnessGain = v),
            onEnd: (_) => player.applySettings()),
        _gap,
        _switch(c, 'Equalizer', 'Shape the sound with the bands below', settings.eqEnabled,
            (v) {
          settings.update(() => settings.eqEnabled = v);
          player.applySettings();
        }),
        _gap,
        const _EqualizerCard(),
        _gap,
        _pro(c, 'Saved equalizer presets', 'Save and reuse your own sound settings',
            () => const _SavedPresetsCard()),
      ];

  /// Shows a locked row for Pro features when the user is not Pro.
  Widget _pro(BuildContext c, String title, String sub, Widget Function() build) {
    if (settings.isPro) return build();
    final t = ThemeScope.of(c);
    return GlassCard(
      onTap: () => requirePro(c),
      child: Row(children: [
        Icon(Icons.lock_rounded, color: t.subtext),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(title,
                  style: TextStyle(
                      color: t.text, fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              const ProBadge(),
            ]),
            Text(sub, style: TextStyle(color: t.subtext, fontSize: 12)),
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: t.subtext),
      ]),
    );
  }

  Widget _tile(BuildContext c, IconData icon, String title, String sub, VoidCallback onTap) {
    final t = ThemeScope.of(c);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        onTap: onTap,
        child: Row(children: [
          Icon(icon, color: t.accent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(color: t.text)),
              Text(sub, style: TextStyle(color: t.subtext, fontSize: 12)),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: t.subtext),
        ]),
      ),
    );
  }

  List<Widget> _userInterface(BuildContext c) => [
        _switch(c, 'Explore tab', 'Online search and genres', settings.showExploreTab,
            (v) => settings.update(() => settings.showExploreTab = v)),
        _gap,
        _switch(c, 'AI tab', 'Taste profile and mood mixes', settings.showAiTab,
            (v) => settings.update(() => settings.showAiTab = v)),
        _gap,
        _switch(c, 'Compact song list', 'Smaller rows so more songs fit',
            settings.compactList, (v) => settings.update(() => settings.compactList = v)),
        _gap,
        _switch(c, 'Mini player', 'Small player at the bottom', settings.showMiniPlayer,
            (v) => settings.update(() => settings.showMiniPlayer = v)),
      ];

  List<Widget> _fullPlayer(BuildContext c) => [
        _choice(c, 'Cover shape', const ['Rounded', 'Circle', 'Square (Pro)', 'Soft (Pro)'],
            settings.artShape, (i) {
          if (i >= 2 && !requirePro(c)) return;
          settings.update(() => settings.artShape = i);
        }),
        _gap,
        _switch(c, 'Show visualizer', 'Under the cover', settings.visualizerOn,
            (v) => settings.update(() => settings.visualizerOn = v)),
        _gap,
        _switch(c, 'Quick actions', '"Up next" and "More like this" bar',
            settings.showQuickBar, (v) => settings.update(() => settings.showQuickBar = v)),
      ];

  List<Widget> _files(BuildContext c) {
    final t = ThemeScope.of(c);
    final folders = library.folders.entries.toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));
    return [
      GlassCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(library.permission ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
                color: library.permission ? t.accent : t.subtext),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                  library.permission ? 'Music access allowed' : 'Music access not allowed',
                  style: TextStyle(
                      color: t.text, fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(
              library.permission
                  ? '${library.local.length} songs shown, ${library.allDevice.length} found on this phone.'
                  : 'Allow access so Musixvoice can play all the music on your phone.',
              style: TextStyle(color: t.subtext, fontSize: 13)),
          const SizedBox(height: 12),
          if (!library.permission) ...[
            FilledButton(
                onPressed: library.requestAccess, child: const Text('Allow music access')),
            TextButton(
                onPressed: Access.openSettings, child: const Text('Open app settings')),
          ] else
            FilledButton.icon(
              onPressed: library.scanning ? null : library.scanDevice,
              icon: library.scanning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.refresh_rounded),
              label: Text(library.scanning ? 'Scanning...' : 'Scan music again'),
            ),
        ]),
      ),
      _gap,
      GlassCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Lock screen & notification controls',
              style: TextStyle(color: t.text, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
              'Android needs the notification permission to show the player on the lock screen and in the notification panel.',
              style: TextStyle(color: t.subtext, fontSize: 13)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            FilledButton(
                onPressed: () async {
                  final ok = await Access.requestNotifications();
                  if (!ok) await Access.openSettings();
                },
                child: const Text('Allow notifications')),
            TextButton(
                onPressed: Access.openSettings, child: const Text('Open app settings')),
          ]),
        ]),
      ),
      _gap,
      _slider(c, 'Ignore short tracks', '${settings.minTrackSeconds}s',
          settings.minTrackSeconds.toDouble(), 0, 120, 24, (v) {
        settings.update(() => settings.minTrackSeconds = v.round());
      }, onEnd: (_) => library.refilter()),
      _gap,
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text('Folders (switch off to hide a folder)',
            style: TextStyle(color: t.subtext, fontSize: 13)),
      ),
      if (folders.isEmpty)
        GlassCard(
            child: Text('No music folders found yet.', style: TextStyle(color: t.subtext))),
      for (final f in folders)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(children: [
              Icon(Icons.folder_outlined, color: t.subtext),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_folderName(f.key),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: t.text, fontWeight: FontWeight.w600)),
                  Text('${f.value} songs',
                      style: TextStyle(color: t.subtext, fontSize: 12)),
                ]),
              ),
              Switch(
                value: !settings.excludedFolders.contains(f.key),
                onChanged: (on) {
                  settings.update(() {
                    if (on) {
                      settings.excludedFolders.remove(f.key);
                    } else {
                      settings.excludedFolders.add(f.key);
                    }
                  });
                  library.refilter();
                },
              ),
            ]),
          ),
        ),
    ];
  }

  String _folderName(String path) {
    final parts = path.split('/').where((e) => e.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[parts.length - 2]}/${parts.last}';
    return parts.isEmpty ? path : parts.last;
  }

  List<Widget> _advanced(BuildContext c) {
    final t = ThemeScope.of(c);
    final at = player.sleepAt;
    String hhmm(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    const mins = [0, 15, 30, 45, 60];
    return [
      _choice(c, 'Sleep timer', const ['Off', '15 min', '30 min', '45 min', '60 min'],
          at == null ? 0 : -1, (i) {
        player.setSleepTimer(mins[i] == 0 ? null : Duration(minutes: mins[i]));
      }),
      if (at != null)
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 6),
          child: Text('Music will pause at ${hhmm(at)}',
              style: TextStyle(color: t.subtext, fontSize: 13)),
        ),
      _gap,
      GlassCard(
        onTap: () async {
          if (await _confirm(c, 'Clear history?',
              'This clears recently played songs and your taste profile.')) {
            await library.clearHistory();
          }
        },
        child: Row(children: [
          Icon(Icons.history_rounded, color: t.accent),
          const SizedBox(width: 14),
          Text('Clear listening history', style: TextStyle(color: t.text)),
        ]),
      ),
      _gap,
      GlassCard(
        onTap: () async {
          if (await _confirm(c, 'Reset settings?',
              'All settings go back to default. Your songs and playlists stay.')) {
            await settings.reset();
            library.refilter();
            player.applySettings();
          }
        },
        child: Row(children: [
          Icon(Icons.restart_alt_rounded, color: t.accent),
          const SizedBox(width: 14),
          Text('Reset all settings', style: TextStyle(color: t.text)),
        ]),
      ),
      _gap,
      _tile(c, Icons.workspace_premium_rounded, 'Musixvoice Pro',
          settings.isPro ? 'Active. Thank you!' : 'Unlock extra features', () {
        Navigator.push(c, MaterialPageRoute(builder: (_) => const UpgradeScreen()));
      }),
      _tile(c, Icons.lightbulb_outline_rounded, 'Show tips again',
          'The how-to-use guide', () {
        settings.update(() => settings.hideTips = false);
        showTipsIfNeeded(c, force: true);
      }),
      if (library.hidden.isNotEmpty)
        _tile(c, Icons.visibility_rounded, 'Restore removed songs',
            '${library.hidden.length} hidden from your list', () => library.unhideAll()),
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text('Legal',
            style: TextStyle(
                color: ThemeScope.of(c).subtext, fontWeight: FontWeight.w600)),
      ),
      for (var i = 0; i < legalDocs.length; i++)
        _tile(c, Icons.description_outlined, legalDocs[i].title, 'Read in the app',
            () => Navigator.push(c,
                MaterialPageRoute(builder: (_) => LegalScreen(doc: legalDocs[i])))),
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text('Contact',
            style: TextStyle(color: t.subtext, fontWeight: FontWeight.w600)),
      ),
      _link(c, Icons.email_outlined, 'Email us', 'ephraimsibale20@gmail.com',
          'mailto:ephraimsibale20@gmail.com?subject=Musixvoice%20feedback'),
      _gap,
      _link(c, Icons.code_rounded, 'Contact us on GitHub', 'github.com/EphraimSib',
          'https://github.com/EphraimSib'),
      _gap,
      _link(c, Icons.send_rounded, 'Telegram bot', '@musixvoicebot · download songs',
          'https://t.me/musixvoicebot'),
    ];
  }

  // ---- building blocks ----

  static const Widget _gap = SizedBox(height: 12);

  Widget _link(BuildContext c, IconData icon, String title, String sub, String url) {
    final t = ThemeScope.of(c);
    return GlassCard(
      onTap: () async {
        var ok = false;
        try {
          ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        } catch (_) {}
        if (!ok && c.mounted) {
          ScaffoldMessenger.of(c).showSnackBar(
              const SnackBar(content: Text('Could not open this link')));
        }
      },
      child: Row(children: [
        Icon(icon, color: t.accent),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(color: t.text)),
            Text(sub, style: TextStyle(color: t.subtext, fontSize: 12)),
          ]),
        ),
        Icon(Icons.open_in_new_rounded, color: t.subtext, size: 18),
      ]),
    );
  }

  Future<bool> _confirm(BuildContext c, String title, String text) async {
    final r = await showDialog<bool>(
      context: c,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('OK')),
        ],
      ),
    );
    return r == true;
  }

  Widget _switch(BuildContext c, String title, String sub, bool value,
      ValueChanged<bool> onChanged) {
    final t = ThemeScope.of(c);
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyle(color: t.text, fontSize: 16, fontWeight: FontWeight.w600)),
            Text(sub, style: TextStyle(color: t.subtext, fontSize: 12)),
          ]),
        ),
        Switch(value: value, onChanged: onChanged),
      ]),
    );
  }

  Widget _slider(BuildContext c, String title, String label, double value, double min,
      double max, int divisions, ValueChanged<double> onChanged,
      {ValueChanged<double>? onEnd}) {
    final t = ThemeScope.of(c);
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(children: [
        Row(children: [
          Expanded(
              child: Text(title,
                  style: TextStyle(
                      color: t.text, fontSize: 16, fontWeight: FontWeight.w600))),
          Text(label, style: TextStyle(color: t.accent, fontWeight: FontWeight.w600)),
        ]),
        Slider(
          value: value.clamp(min, max).toDouble(),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
          onChangeEnd: onEnd,
        ),
      ]),
    );
  }

  Widget _choice(BuildContext c, String title, List<String> labels, int selected,
      ValueChanged<int> onSelect) {
    final t = ThemeScope.of(c);
    return GlassCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: TextStyle(color: t.text, fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < labels.length; i++)
            ChoiceChip(
              label: Text(labels[i]),
              selected: selected == i,
              onSelected: (_) => onSelect(i),
            ),
        ]),
      ]),
    );
  }
}

// ----------------------------------------------------------- equalizer

class _EqualizerCard extends StatefulWidget {
  const _EqualizerCard();

  @override
  State<_EqualizerCard> createState() => _EqualizerCardState();
}

class _EqualizerCardState extends State<_EqualizerCard> {
  Future<AndroidEqualizerParameters>? _params;

  String _hz(double f) =>
      f >= 1000 ? '${(f / 1000).toStringAsFixed(f % 1000 == 0 ? 0 : 1)} kHz' : '${f.round()} Hz';

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    if (!player.effectsActive) {
      return GlassCard(
        child: Text(
            'To use the equalizer or loudness boost, switch them on above, then close and reopen Musixvoice once. Bands appear here after that.',
            style: TextStyle(color: t.subtext)),
      );
    }
    if (player.current == null) {
      return GlassCard(
        child: Text('Play a song first, then the equalizer bands appear here.',
            style: TextStyle(color: t.subtext)),
      );
    }
    _params ??= player.equalizer.parameters;
    return GlassCard(
      child: FutureBuilder<AndroidEqualizerParameters>(
        future: _params,
        builder: (context, snap) {
          final p = snap.data;
          if (p == null) {
            return const Center(
                child: Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(strokeWidth: 2)));
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text('Bands',
                      style: TextStyle(
                          color: t.text, fontSize: 16, fontWeight: FontWeight.w600))),
              TextButton(
                onPressed: () async {
                  for (final b in p.bands) {
                    await b.setGain(0);
                  }
                  settings.update(() => settings.eqGains = p.bands.map((b) => b.gain).toList());
                  setState(() {});
                },
                child: const Text('Reset'),
              ),
            ]),
            for (final b in p.bands)
              Row(children: [
                SizedBox(
                    width: 62,
                    child: Text(_hz(b.centerFrequency),
                        style: TextStyle(color: t.subtext, fontSize: 12))),
                Expanded(
                  child: Slider(
                    min: p.minDecibels,
                    max: p.maxDecibels,
                    value: b.gain.clamp(p.minDecibels, p.maxDecibels).toDouble(),
                    onChanged: (v) {
                      b.setGain(v);
                      setState(() {});
                    },
                    onChangeEnd: (_) => settings
                        .update(() => settings.eqGains = p.bands.map((x) => x.gain).toList()),
                  ),
                ),
              ]),
          ]);
        },
      ),
    );
  }
}

// -------------------------------------------------------------- AI key

class _AiKeyCard extends StatefulWidget {
  const _AiKeyCard();

  @override
  State<_AiKeyCard> createState() => _AiKeyCardState();
}

class _AiKeyCardState extends State<_AiKeyCard> {
  late String _id = ai.presetId;
  late final TextEditingController _key = TextEditingController(text: ai.apiKey);
  late final TextEditingController _model = TextEditingController(text: ai.model);
  late final TextEditingController _base = TextEditingController(text: ai.baseUrl);
  bool _show = false;
  bool _busy = false;
  bool _ok = false;
  String? _status;

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    _base.dispose();
    super.dispose();
  }

  AiPreset get _p => AiService.presets.firstWhere((x) => x.id == _id);

  void _pick(String id) {
    setState(() {
      _id = id;
      _base.text = _p.baseUrl;
      _model.text = _p.model;
      _status = null;
    });
  }

  Future<void> _save({bool test = false}) async {
    setState(() => _busy = true);
    await ai.save(_id, _key.text, base: _base.text, modelName: _model.text);
    final err = test ? await ai.test() : null;
    if (!mounted) return;
    setState(() {
      _busy = false;
      _ok = err == null;
      _status = test ? (err ?? 'Key works!') : 'Saved';
    });
  }

  InputDecoration _dec(dynamic t, String hint, {Widget? suffix}) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: t.subtext),
        filled: true,
        fillColor: Colors.black12,
        suffixIcon: suffix,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    return GlassCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('AI assistant',
            style: TextStyle(color: t.text, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
            'Optional. Choose your AI provider and paste your own API key. It powers the AI tab and the voice DJ. The key stays on this phone in secure storage. Without a key, simple voice commands still work.',
            style: TextStyle(color: t.subtext, fontSize: 13)),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: _id,
          isExpanded: true,
          dropdownColor: t.background[1],
          style: TextStyle(color: t.text),
          decoration: _dec(t, 'Provider'),
          items: [
            for (final p in AiService.presets)
              DropdownMenuItem(value: p.id, child: Text(p.name)),
          ],
          onChanged: (v) {
            if (v != null) _pick(v);
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _key,
          obscureText: !_show,
          autocorrect: false,
          enableSuggestions: false,
          style: TextStyle(color: t.text),
          onChanged: (_) => setState(() => _status = null),
          decoration: _dec(
            t,
            'API key',
            suffix: IconButton(
              icon: Icon(_show ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  color: t.subtext),
              onPressed: () => setState(() => _show = !_show),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _model,
          autocorrect: false,
          style: TextStyle(color: t.text),
          decoration: _dec(t, 'Model name'),
        ),
        if (_id == 'custom') ...[
          const SizedBox(height: 12),
          TextField(
            controller: _base,
            autocorrect: false,
            keyboardType: TextInputType.url,
            style: TextStyle(color: t.text),
            decoration: _dec(t, 'Provider web address, for example https://api.example.com/v1'),
          ),
        ],
        const SizedBox(height: 6),
        Text('Model names change over time. If the test fails, check the provider\'s website for the current name.',
            style: TextStyle(color: t.subtext, fontSize: 11)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: FilledButton(
              onPressed: _busy ? null : () => _save(),
              child: const Text('Save'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton(
              onPressed: _busy ? null : () => _save(test: true),
              child: _busy
                  ? const SizedBox(
                      width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Test key'),
            ),
          ),
        ]),
        if (_status != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(_status!,
                style: TextStyle(
                    color: _ok ? t.accent : Colors.redAccent, fontWeight: FontWeight.w600)),
          ),
      ]),
    );
  }
}

class _SavedPresetsCard extends StatelessWidget {
  const _SavedPresetsCard();

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    return GlassCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text('Saved equalizer presets',
                  style: TextStyle(
                      color: t.text, fontSize: 16, fontWeight: FontWeight.w600))),
          const ProBadge(),
        ]),
        const SizedBox(height: 8),
        if (settings.eqSaved.isEmpty)
          Text('No saved presets yet. Set the equalizer above, then save it here.',
              style: TextStyle(color: t.subtext, fontSize: 13)),
        for (final e in settings.eqSaved.entries)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(e.key, style: TextStyle(color: t.text)),
            onTap: () {
              settings.update(() {
                settings.eqGains = List.of(e.value);
                settings.eqPreset = 8;
                settings.eqEnabled = true;
              });
              player.applySettings();
              player.applyEqNow();
            },
            trailing: IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: t.subtext),
              onPressed: () => settings.update(() => settings.eqSaved.remove(e.key)),
            ),
          ),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: () async {
            if (settings.eqGains.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Set the equalizer first, then save it.')));
              return;
            }
            final name = await askName(context, 'Save preset');
            if (name == null || name.trim().isEmpty) return;
            settings.update(() => settings.eqSaved[name.trim()] = List.of(settings.eqGains));
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('Save current settings'),
        ),
      ]),
    );
  }
}
