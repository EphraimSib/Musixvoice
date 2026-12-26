import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../services/dj_service.dart';
import '../theme/app_themes.dart';
import 'glass.dart';

void showDjSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _DjSheet(),
  );
}

class _DjSheet extends StatefulWidget {
  const _DjSheet();
  @override
  State<_DjSheet> createState() => _DjSheetState();
}

class _DjSheetState extends State<_DjSheet> {
  final stt.SpeechToText _stt = stt.SpeechToText();
  final TextEditingController _typed = TextEditingController();
  bool _ready = false;
  bool _listening = false;
  bool _busy = false;
  String _heard = '';
  String? _reply;
  String? _note;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _stt.cancel();
    _typed.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      _ready = await _stt.initialize(
        onError: (e) {
          if (mounted) {
            setState(() {
              _listening = false;
              _note = 'I could not hear you. Tap the mic to try again.';
            });
          }
        },
        onStatus: (s) {
          if ((s == 'done' || s == 'notListening') && mounted) {
            setState(() => _listening = false);
          }
        },
      );
    } catch (_) {
      _ready = false;
    }
    if (!mounted) return;
    if (_ready) {
      _listen();
    } else {
      setState(() => _note =
          'Voice is not available. Allow the microphone, or type your request below.');
    }
  }

  Future<void> _listen() async {
    if (!_ready || _listening || _busy) return;
    setState(() {
      _listening = true;
      _heard = '';
      _reply = null;
      _note = null;
    });
    await _stt.listen(
      onResult: (r) {
        if (!mounted) return;
        setState(() => _heard = r.recognizedWords);
        if (r.finalResult && r.recognizedWords.trim().isNotEmpty) _run(r.recognizedWords);
      },
      listenFor: const Duration(seconds: 15),
      pauseFor: const Duration(seconds: 3),
    );
  }

  Future<void> _run(String text) async {
    if (_busy) return;
    await _stt.stop();
    if (!mounted) return;
    setState(() {
      _busy = true;
      _listening = false;
      _heard = text;
    });
    final r = await DjService.handle(text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _reply = r.say;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    final status = _busy
        ? 'Thinking…'
        : _listening
            ? 'Listening…'
            : _ready
                ? 'Tap the mic and speak'
                : 'Type your request';
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: t.background[1].withOpacity(0.98),
          borderRadius: BorderRadius.circular(24),
        ),
        child: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('AI DJ',
                style: TextStyle(color: t.text, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _listen,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _listening ? 96 : 84,
                height: _listening ? 96 : 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: t.accent.withOpacity(_listening ? 0.35 : 0.18),
                  border: Border.all(color: t.accent, width: 3),
                  boxShadow: _listening
                      ? [BoxShadow(color: t.accent.withOpacity(0.5), blurRadius: 24)]
                      : null,
                ),
                child: Icon(_listening ? Icons.mic_rounded : Icons.mic_none_rounded,
                    color: t.accent, size: 40),
              ),
            ),
            const SizedBox(height: 12),
            Text(status, style: TextStyle(color: t.subtext)),
            if (_heard.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('"$_heard"',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: t.text, fontSize: 17, fontStyle: FontStyle.italic)),
            ],
            if (_reply != null) ...[
              const SizedBox(height: 12),
              GlassCard(child: Text(_reply!, style: TextStyle(color: t.text, height: 1.4))),
            ],
            if (_note != null) ...[
              const SizedBox(height: 10),
              Text(_note!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: t.subtext, fontSize: 13)),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _typed,
              style: TextStyle(color: t.text),
              textInputAction: TextInputAction.send,
              onSubmitted: (v) {
                final s = v.trim();
                if (s.isNotEmpty) {
                  _typed.clear();
                  _run(s);
                }
              },
              decoration: InputDecoration(
                hintText: 'Or type: play [song], next, what is playing…',
                hintStyle: TextStyle(color: t.subtext, fontSize: 13),
                filled: true,
                fillColor: Colors.black12,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
