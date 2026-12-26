import 'package:flutter/material.dart';
import '../app_config.dart';
import '../services/services.dart';
import '../theme/app_themes.dart';
import '../widgets/glass.dart';

/// Returns true when the user has Pro. Otherwise opens the Upgrade screen.
bool requirePro(BuildContext context) {
  if (settings.isPro) return true;
  Navigator.push(context, MaterialPageRoute(builder: (_) => const UpgradeScreen()));
  return false;
}

/// Small "PRO" badge used next to locked features.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: t.accent.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: t.accent),
      ),
      child: Text('PRO',
          style: TextStyle(color: t.accent, fontSize: 10, fontWeight: FontWeight.w800)),
    );
  }
}

class UpgradeScreen extends StatefulWidget {
  const UpgradeScreen({super.key});

  @override
  State<UpgradeScreen> createState() => _UpgradeScreenState();
}

class _UpgradeScreenState extends State<UpgradeScreen> {
  int _plan = 1; // 0 = 1 year, 1 = lifetime

  @override
  Widget build(BuildContext context) {
    final t = ThemeScope.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 30), children: [
            Row(children: [
              GlassIcon(icon: Icons.close_rounded, onTap: () => Navigator.pop(context)),
              const SizedBox(width: 14),
              Text('Musixvoice Pro',
                  style: TextStyle(color: t.text, fontSize: 24, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 18),
            GlassCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final line in const [
                  '15 extra themes',
                  '2 extra visualizer styles',
                  '2 extra cover shapes in the full player',
                  'Advanced Audio: pitch, fade in/out, saved equalizer presets, extra loudness',
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.check_circle_rounded, color: t.accent, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(line, style: TextStyle(color: t.text))),
                    ]),
                  ),
              ]),
            ),
            const SizedBox(height: 14),
            _plan_(t, 0, '1 year', '\$${priceYearUsd.toStringAsFixed(2)}', 'Pay again after a year'),
            const SizedBox(height: 10),
            _plan_(t, 1, 'Lifetime', '\$${priceLifetimeUsd.toStringAsFixed(2)}',
                'Launch price. Pay once, keep Pro'),
            const SizedBox(height: 18),
            if (settings.isPro)
              Center(
                  child: Text('You already have Pro. Thank you!',
                      style: TextStyle(color: t.accent, fontWeight: FontWeight.w600)))
            else
              FilledButton(
                onPressed: _continue,
                child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Continue to payment')),
              ),
            const SizedBox(height: 10),
            Text(
                'Pay with Airtel Money, TNM Mpamba or card. Prices are charged in Malawian Kwacha at the day\'s rate.',
                textAlign: TextAlign.center,
                style: TextStyle(color: t.subtext, fontSize: 12)),
          ]),
        ),
      ),
    );
  }

  Widget _plan_(MvTheme t, int i, String name, String price, String sub) {
    final on = _plan == i;
    return GlassCard(
      onTap: () => setState(() => _plan = i),
      child: Row(children: [
        Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
            color: on ? t.accent : t.subtext),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name,
                style: TextStyle(color: t.text, fontSize: 16, fontWeight: FontWeight.w700)),
            Text(sub, style: TextStyle(color: t.subtext, fontSize: 12)),
          ]),
        ),
        Text(price,
            style: TextStyle(color: t.accent, fontSize: 18, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  void _continue() {
    if (paymentServerUrl.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Payments are being set up'),
          content: const Text(
              'Pro payments will open in the next update. Thank you for your patience.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))
          ],
        ),
      );
      return;
    }
    // Part 2: ask the payment server for a payment link, open it, then verify.
  }
}
