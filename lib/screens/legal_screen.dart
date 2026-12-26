import 'package:flutter/material.dart';
import '../theme/app_themes.dart';
import '../widgets/glass.dart';

class LegalDoc {
  final String title;
  final List<(String, String)> sections;
  const LegalDoc(this.title, this.sections);
}

const legalDocs = <LegalDoc>[
  LegalDoc(r'''Terms & Conditions''', [
    (r'''1. Agreement''', r'''These terms are between you and Ephraim Sibale, the developer of Musixvoice (Blantyre, Malawi). By installing or using Musixvoice you agree to them. If you do not agree, please do not use the app.'''),
    (r'''2. What Musixvoice is''', r'''Musixvoice is a music player. It plays music stored on your phone and can also stream music from Audius, show lyrics, and use optional AI features. Musixvoice does not host or sell music.'''),
    (r'''3. Music and content''', r'''Use Musixvoice only with music you have the right to listen to. Online songs, lyrics and artist information come from other services (such as Audius, LRCLIB and Wikipedia) and belong to their owners. We are not responsible for that content or for its accuracy. Do not use the app to copy, share or download content in a way that breaks the law or another service's rules.'''),
    (r'''4. Deleting songs''', r'''The option Delete from storage removes the song file from your phone. This cannot be undone. Android will ask you to allow it. You are responsible for the files you choose to delete. Remove from list only hides a song inside Musixvoice.'''),
    (r'''5. AI features''', r'''The AI assistant and AI DJ are optional and use an API key that you provide. Any cost charged by the AI provider is yours. AI answers can be wrong, so do not rely on them for important decisions.'''),
    (r'''6. Musixvoice Pro''', r'''Pro unlocks extra features such as themes, visualizers and Advanced Audio. Prices are shown in the app (currently 1 year and Lifetime plans) and may change for future purchases. Payments are handled by our payment provider (PayChangu) and are charged in Malawian Kwacha. Lifetime means for as long as the Pro feature exists in the app. If you were charged but Pro did not unlock, email us with your payment reference and we will fix it or refund you.'''),
    (r'''7. Acceptable use''', r'''Do not try to break, overload or reverse-engineer the app or our payment systems, and do not use it for anything illegal.'''),
    (r'''8. No warranty''', r'''Musixvoice is provided as it is. We work to keep it reliable, but we do not promise that it will always work, be error-free, or work on every phone or earphone.'''),
    (r'''9. Limit of liability''', r'''To the extent the law allows, we are not responsible for lost files, lost data, or indirect damage that comes from using the app. Back up music you care about.'''),
    (r'''10. Changes and ending''', r'''We may update these terms and the app. Using the app after an update means you accept the new terms. You can stop using the app at any time by uninstalling it.'''),
    (r'''11. Law''', r'''These terms follow the laws of the Republic of Malawi.'''),
    (r'''12. Contact''', r'''Questions? Email ephraimsibale20@gmail.com.'''),
  ]),
  LegalDoc(r'''Privacy Policy''', [
    (r'''Who we are''', r'''Musixvoice is made by Ephraim Sibale, Blantyre, Malawi. Contact: ephraimsibale20@gmail.com. Last updated: 26 December 2026.'''),
    (r'''What stays on your phone''', r'''Musixvoice has no user accounts. These things are stored only on your phone: the list of music found on your device (titles, artists, albums, file locations and cover art), favorites, playlists, recently played songs, genre counts used for your taste profile, songs you hid, your settings, your AI key (if you add one) and your Pro status. We do not keep a copy of this on our servers.'''),
    (r'''Information sent to other services''', r'''Some features send information over the internet. Explore and streaming: your search words and genre requests go to Audius. Lyrics: the song title, artist and length go to LRCLIB. Artist info: the artist name goes to Wikipedia. AI assistant and AI DJ (optional): when you use them, your words, your top genres, the song that is playing and the titles and artists of up to 80 songs from your library are sent to the AI provider you chose (for example DeepSeek, Anthropic, OpenAI or Google, or another provider you add) using your own key. Each of these services also sees your IP address, as with any internet request, and has its own privacy policy.'''),
    (r'''Payments''', r'''When Pro payments are available, you pay on PayChangu's secure page with Airtel Money, TNM Mpamba or a card. We never see your PIN or card number. Our payment server receives the payment result and a payment reference so that it can unlock Pro for you.'''),
    (r'''Permissions the app asks for''', r'''Music and audio access, to find and play your songs. Microphone, for the voice DJ: your phone's speech service turns your voice into text, and only that text is used. Internet, for streaming, lyrics, AI and payments. Notifications and background play, for the playback controls and for music with the screen off. Audio settings, for the equalizer and sound effects. Deleting a song always needs your approval from Android.'''),
    (r'''Ads and tracking''', r'''At the time of writing, Musixvoice shows no ads and has no analytics or tracking tools. If that changes, we will update this policy before the change reaches you.'''),
    (r'''Your choices''', r'''You can clear your listening history in Settings, Advanced. You can restore hidden songs, change or remove your AI key, and delete everything the app stores by clearing the app's data or uninstalling it. To ask about a payment record, email us.'''),
    (r'''Children''', r'''Musixvoice is not made for children under 13 and we do not knowingly collect information from them.'''),
    (r'''Changes''', r'''We will post any change to this policy in the app and on our website, with a new date.'''),
    (r'''Contact''', r'''Email ephraimsibale20@gmail.com.'''),
  ]),
  LegalDoc(r'''User Data Policy''', [
    (r'''Overview''', r'''This page explains what data Musixvoice keeps, where it lives and how you control it. Last updated: 26 December 2026.'''),
    (r'''Data kept on your phone''', r'''Favorites, playlists, recently played songs, genre counts, hidden songs, settings, your optional AI key and your Pro status. It lives in the app's private storage on your phone and is not uploaded to us.'''),
    (r'''Data kept by our payment server''', r'''When you buy Pro, the server keeps a payment reference, the plan you bought, the date and the Pro expiry. This lets us unlock Pro again if you reinstall the app and helps us answer payment questions. We do not store card numbers or mobile money PINs.'''),
    (r'''How long we keep it''', r'''On your phone: until you clear it or uninstall the app. Payment records: for as long as needed to give you support and to keep our accounts.'''),
    (r'''Your control''', r'''Clear history in Settings, Advanced. Restore or hide songs from the list. Delete the app data in Android settings. To ask for access to or deletion of a payment record, email us and we aim to reply within 30 days.'''),
    (r'''Sharing''', r'''We do not sell your data. Data goes to other services only as described in the Privacy Policy, such as Audius, LRCLIB, Wikipedia, your chosen AI provider and PayChangu.'''),
    (r'''Contact''', r'''Email ephraimsibale20@gmail.com.'''),
  ]),
  LegalDoc(r'''Security Policy''', [
    (r'''Our approach''', r'''We try to keep Musixvoice and your information safe, and to keep what we collect to a minimum. Last updated: 26 December 2026.'''),
    (r'''On your phone''', r'''Your data is kept in the app's private storage, which other apps cannot normally read. Your AI key is kept on the phone only, in Android's secure storage where the phone supports it, and is sent only to the AI provider you picked. Keep your phone updated and locked, and do not share your key.'''),
    (r'''Network''', r'''The app talks to online services over secure (HTTPS) connections.'''),
    (r'''Payments''', r'''Card details and mobile money PINs are entered on PayChangu's page, not in Musixvoice. Pro is unlocked only after our server confirms the payment with PayChangu. Secret payment keys are kept on the server, never inside the app.'''),
    (r'''Getting the app''', r'''Install Musixvoice only from our official GitHub page or a store listing we publish. Apps from other places may be changed and unsafe.'''),
    (r'''Report a problem''', r'''If you find a security problem, please email ephraimsibale20@gmail.com with the subject Security. Give us time to fix it before sharing it publicly. We aim to reply within 7 days.'''),
    (r'''No guarantee''', r'''No system is perfectly secure, but we work to fix problems quickly when we find them.'''),
  ]),
];

class LegalScreen extends StatelessWidget {
  final LegalDoc doc;
  const LegalScreen({super.key, required this.doc});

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
                GlassIcon(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(doc.title,
                      style: TextStyle(color: t.text, fontSize: 22, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 30), children: [
                for (final s in doc.sections) ...[
                  Text(s.$1,
                      style: TextStyle(color: t.accent, fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(s.$2, style: TextStyle(color: t.text, height: 1.5)),
                  const SizedBox(height: 18),
                ],
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
