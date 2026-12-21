import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../services/lyrics_service.dart';
import '../services/services.dart';
import '../services/sound_service.dart';
import '../theme/app_themes.dart';
import 'glass.dart';

void _open(BuildContext context, double height, Widget child) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) {
      final t = ThemeScope.of(ctx);
      return Container(
        height: MediaQuery.of(ctx).size.height * height,
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.background[1].withOpacity(0.97),
          borderRadius: BorderRadius.circular(24),
        ),
        child: child,
      );
    },
  );
}

void showSoundSheet(BuildContext c) => _open(c, 0.72, const _SoundSheet());
void showLyricsSheet(BuildContext c) => _open(c, 0.8, const _LyricsSheet());
void showLoopSheet(BuildContext c) => _open(c, 0.5, const _LoopSheet());
void showEqualizerSheet(BuildContext c) => _open(c, 0.85, const _EqSheet());

TextStyle _h(dynamic t) =>
    TextStyle(color: t.text, fontSize: 20, fontWeight: FontWeight.w700);

// ---------------------------------------------------------------- sound modes

class _SoundSheet extends StatefulWidget {
  const _SoundSheet();
  @override
  State<_SoundSheet> createState() => _SoundSheetState();
}

class _SoundSheetState extends State<_SoundSheet> {
  @override
  void initState() {
    super.initState();
    SoundService.refreshOutput().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Sound modes', style: _h(t)),
          const SizedBox(height: 4),
          Text('Output: ${SoundService.outputLabel(SoundService.output)}',
              style: TextStyle(color: t.subtext)),
          const SizedBox(height: 12),
          for (var i = 0; i < SoundService.modes.length; i++) ...[
            GlassCard(
              onTap: () {
                settings.update(() => settings.soundMode = i);
                player.applySound();
              },
              child: Row(children: [
                Icon(SoundService.modes[i].icon,
                    color: settings.soundMode == i ? t.accent : t.subtext),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(SoundService.modes[i].name,
                        style: TextStyle(color: t.text, fontWeight: FontWeight.w600)),
                    Text(SoundService.modes[i].desc,
                        style: TextStyle(color: t.subtext, fontSize: 12)),
                  ]),
                ),
                if (settings.soundMode == i) Icon(Icons.check_rounded, color: t.accent),
              ]),
            ),
            const SizedBox(height: 10),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: settings.soundAuto,
            onChanged: (v) {
              settings.update(() => settings.soundAuto = v);
              player.applySound();
            },
            title: Text('Adapt to my output', style: TextStyle(color: t.text)),
            subtitle: Text('Lighter effect on the phone speaker, full effect on headphones',
                style: TextStyle(color: t.subtext, fontSize: 12)),
          ),
          Text(
              'Tip: 3D sound is strongest with headphones, AirPods or Beats. The effect depends on your phone.',
              style: TextStyle(color: t.subtext, fontSize: 12)),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------- lyrics

class _LyricsSheet extends StatefulWidget {
  const _LyricsSheet();
  @override
  State<_LyricsSheet> createState() => _LyricsSheetState();
}

class _LyricsSheetState extends State<_LyricsSheet> {
  static const double _row = 54;
  final _sc = ScrollController();
  String? _id;
  Future<LyricsResult?>? _fut;
  int _last = -1;

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final s = player.current;
        if (s == null) {
          return Center(
              child: Text('Play a song to see its lyrics',
                  style: TextStyle(color: t.subtext)));
        }
        if (_id != s.id) {
          _id = s.id;
          _last = -1;
          _fut = LyricsService.fetch(s);
        }
        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _h(t)),
                  Text(s.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: t.subtext)),
                ]),
              ),
            ]),
          ),
          Expanded(
            child: FutureBuilder<LyricsResult?>(
              future: _fut,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                }
                final r = snap.data;
                if (r == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                          'No lyrics found for this song.\nCheck your internet connection and that the song title and artist are correct.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: t.subtext)),
                    ),
                  );
                }
                if (!r.isSynced) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Text(r.plain,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: t.text, fontSize: 17, height: 1.7)),
                  );
                }
                return StreamBuilder<Duration>(
                  stream: player.positionStream,
                  builder: (context, ps) {
                    final pos = ps.data ?? Duration.zero;
                    var cur = -1;
                    for (var i = 0; i < r.synced.length; i++) {
                      if (r.synced[i].time <= pos) {
                        cur = i;
                      } else {
                        break;
                      }
                    }
                    if (cur != _last) {
                      _last = cur;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!_sc.hasClients || cur < 0) return;
                        final target = cur * _row - _sc.position.viewportDimension / 2 + _row;
                        _sc.animateTo(
                          target.clamp(0.0, _sc.position.maxScrollExtent).toDouble(),
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut,
                        );
                      });
                    }
                    return ListView.builder(
                      controller: _sc,
                      itemExtent: _row,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: r.synced.length,
                      itemBuilder: (_, i) => Center(
                        child: Text(
                          r.synced[i].text.isEmpty ? '•' : r.synced[i].text,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: i == cur ? t.accent : t.subtext,
                            fontSize: i == cur ? 20 : 16,
                            fontWeight: i == cur ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('Lyrics from LRCLIB',
                style: TextStyle(color: t.subtext, fontSize: 11)),
          ),
        ]);
      },
    );
  }
}

// ---------------------------------------------------------------------- loop

class _LoopSheet extends StatefulWidget {
  const _LoopSheet();
  @override
  State<_LoopSheet> createState() => _LoopSheetState();
}

class _LoopSheetState extends State<_LoopSheet> {
  RangeValues? _r;

  Duration _d(double ms) => Duration(milliseconds: ms.round());

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    return StreamBuilder<Duration?>(
      stream: player.durationStream,
      builder: (context, snap) {
        final total = (snap.data ?? Duration.zero).inMilliseconds.toDouble();
        return ListenableBuilder(
          listenable: player,
          builder: (context, _) {
            if (player.current == null || total <= 0) {
              return Center(
                  child: Text('Play a song first, then pick the part to loop',
                      style: TextStyle(color: t.subtext)));
            }
            final a = (_r?.start ?? player.loopA?.inMilliseconds.toDouble() ?? 0.0)
                .clamp(0.0, total)
                .toDouble();
            final b = (_r?.end ?? player.loopB?.inMilliseconds.toDouble() ?? total)
                .clamp(0.0, total)
                .toDouble();
            final vals = RangeValues(a, b < a ? a : b);
            void apply(RangeValues v) {
              _r = v;
              if (player.abActive) player.setLoop(_d(v.start), _d(v.end));
            }

            return ListView(padding: const EdgeInsets.all(16), children: [
              Text('Loop a part', style: _h(t)),
              const SizedBox(height: 4),
              Text('Drag the first and last handle, then start the loop.',
                  style: TextStyle(color: t.subtext, fontSize: 13)),
              const SizedBox(height: 14),
              RangeSlider(
                values: vals,
                min: 0,
                max: total,
                activeColor: t.accent,
                onChanged: (v) => setState(() => apply(v)),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(formatDuration(_d(vals.start)), style: TextStyle(color: t.text)),
                Text(formatDuration(_d(vals.end)), style: TextStyle(color: t.text)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      final p = player.position.inMilliseconds.toDouble();
                      setState(() => apply(RangeValues(
                          p, vals.end > p + 1000 ? vals.end : (p + 1000).clamp(0, total).toDouble())));
                    },
                    child: const Text('Start = now'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      final p = player.position.inMilliseconds.toDouble();
                      setState(() => apply(RangeValues(
                          vals.start < p - 1000 ? vals.start : (p - 1000).clamp(0, total).toDouble(), p)));
                    },
                    child: const Text('End = now'),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  if (player.abActive) {
                    player.clearLoop();
                  } else {
                    player.setLoop(_d(vals.start), _d(vals.end));
                  }
                  setState(() {});
                },
                icon: Icon(player.abActive
                    ? Icons.stop_rounded
                    : Icons.all_inclusive_rounded),
                label: Text(player.abActive ? 'Stop loop' : 'Loop this part'),
              ),
              if (player.abActive)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text('Looping this part until you stop it.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: t.accent, fontSize: 13)),
                ),
            ]);
          },
        );
      },
    );
  }
}

// ----------------------------------------------------------------- equalizer

const _presetNames = [
  'Flat', 'Pop', 'Rock', 'Classical', 'Club', 'Hall', 'Bass', 'Treble', 'Custom'
];
const List<List<double>> _curves = [
  [0, 0, 0, 0, 0],
  [-1, 3, 4, 2, -1],
  [5, 3, -1, 3, 5],
  [3, 2, 0, 2, 3],
  [0, 3, 4, 3, 0],
  [4, 3, 0, 2, 3],
  [7, 5, 1, 0, 0],
  [0, 0, 1, 5, 7],
];

class _EqSheet extends StatefulWidget {
  const _EqSheet();
  @override
  State<_EqSheet> createState() => _EqSheetState();
}

class _EqSheetState extends State<_EqSheet> {
  Future<AndroidEqualizerParameters>? _params;

  String _hz(double f) => f >= 1000
      ? '${(f / 1000).toStringAsFixed(f % 1000 == 0 ? 0 : 1)} kHz'
      : '${f.round()} Hz';

  List<double> _gainsFor(int preset, int n, double min, double max) {
    final c = _curves[preset];
    return List.generate(n, (i) {
      final x = n == 1 ? 0.0 : i / (n - 1) * 4;
      final lo = x.floor().clamp(0, 3).toInt();
      final f = x - lo;
      final v = c[lo] * (1 - f) + c[lo + 1] * f;
      return v.clamp(min, max).toDouble();
    });
  }

  Widget _slider(dynamic t, String label, String value, double v, double min,
      double max, ValueChanged<double> onChanged, ValueChanged<double> onEnd) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(label, style: TextStyle(color: t.text))),
        Text(value, style: TextStyle(color: t.subtext, fontSize: 13)),
      ]),
      Slider(
        value: v.clamp(min, max).toDouble(),
        min: min,
        max: max,
        activeColor: t.accent,
        onChanged: onChanged,
        onChangeEnd: onEnd,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([settings, player]),
      builder: (context, _) {
        final kids = <Widget>[
          Text('Equalizer', style: _h(t)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: settings.eqEnabled,
            onChanged: (v) {
              settings.update(() => settings.eqEnabled = v);
              player.applySettings();
            },
            title: Text('Equalizer on', style: TextStyle(color: t.text)),
          ),
        ];
        if (!player.effectsActive) {
          kids.add(Text(
              'To use the equalizer, bass boost and volume booster: switch the equalizer on above, then close and reopen Musixvoice once.',
              style: TextStyle(color: t.subtext)));
        } else if (player.current == null) {
          kids.add(Text('Play a song first, then the controls appear here.',
              style: TextStyle(color: t.subtext)));
        } else {
          _params ??= player.equalizer.parameters;
          kids.add(FutureBuilder<AndroidEqualizerParameters>(
            future: _params,
            builder: (context, snap) {
              final p = snap.data;
              if (p == null) {
                return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
              }
              final n = p.bands.length;
              final gains = List<double>.generate(
                  n, (i) => i < settings.eqGains.length ? settings.eqGains[i] : 0.0);
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Presets', style: TextStyle(color: t.subtext)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (var i = 0; i < _presetNames.length; i++)
                    GestureDetector(
                      onTap: () {
                        settings.update(() {
                          settings.eqPreset = i;
                          settings.eqEnabled = true;
                          if (i < _curves.length) {
                            settings.eqGains =
                                _gainsFor(i, n, p.minDecibels, p.maxDecibels);
                          }
                        });
                        player.applySettings();
                        player.applyEqNow();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: settings.eqPreset == i
                              ? t.accent.withOpacity(0.25)
                              : Colors.transparent,
                          border: Border.all(
                              color: settings.eqPreset == i ? t.accent : t.glassBorder),
                        ),
                        child: Text(_presetNames[i],
                            style: TextStyle(
                                color: settings.eqPreset == i ? t.accent : t.text)),
                      ),
                    ),
                ]),
                const SizedBox(height: 16),
                _slider(
                  t,
                  'Bass boost',
                  '${(settings.bassBoost * 100).round()}%',
                  settings.bassBoost,
                  0,
                  1,
                  (v) => settings.update(() => settings.bassBoost = v),
                  (_) => player.applyEqNow(),
                ),
                _slider(
                  t,
                  'Volume booster',
                  '+${settings.loudnessGain.toStringAsFixed(1)} dB',
                  settings.loudnessGain,
                  0,
                  9,
                  (v) => settings.update(() => settings.loudnessGain = v),
                  (_) => player.applySettings(),
                ),
                Text('High volume boost can distort some songs.',
                    style: TextStyle(color: t.subtext, fontSize: 11)),
                const SizedBox(height: 14),
                Text('Fine tune (Custom)', style: TextStyle(color: t.subtext)),
                for (var i = 0; i < n; i++)
                  Row(children: [
                    SizedBox(
                        width: 64,
                        child: Text(_hz(p.bands[i].centerFrequency),
                            style: TextStyle(color: t.text, fontSize: 12))),
                    Expanded(
                      child: Slider(
                        value: gains[i].clamp(p.minDecibels, p.maxDecibels).toDouble(),
                        min: p.minDecibels,
                        max: p.maxDecibels,
                        activeColor: t.accent,
                        onChanged: (v) {
                          gains[i] = v;
                          settings.update(() {
                            settings.eqGains = List.of(gains);
                            settings.eqPreset = _presetNames.length - 1;
                            settings.eqEnabled = true;
                          });
                          unawaited(p.bands[i].setGain(v));
                        },
                      ),
                    ),
                    SizedBox(
                        width: 44,
                        child: Text('${gains[i].toStringAsFixed(1)}',
                            textAlign: TextAlign.end,
                            style: TextStyle(color: t.subtext, fontSize: 12))),
                  ]),
              ]);
            },
          ));
        }
        return ListView(padding: const EdgeInsets.all(16), children: kids);
      },
    );
  }
}
