import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game_screen.dart';
import 'pool.dart';

const ink = Color(0xff101b2a);
const panel = Color(0xff192838);
const copper = Color(0xffefaa73);
const cream = Color(0xfff6eee5);
const muted = Color(0xffbec9d3);
const supportEmail = 'munazzadevv@gmail.com';

void main() => runApp(const Copperbreak());

class Copperbreak extends StatelessWidget {
  const Copperbreak({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Copperbreak Pool',
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: copper,
          onPrimary: ink,
          surface: panel,
          onSurface: cream,
        ),
        scaffoldBackgroundColor: ink,
        appBarTheme: const AppBarTheme(
          backgroundColor: ink,
          foregroundColor: cream,
        ),
        useMaterial3: true,
      ),
      home: const PoolHome(),
    );
  }
}

class PoolHome extends StatelessWidget {
  const PoolHome({super.key});

  void open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.75),
            radius: 1.05,
            colors: [Color(0xff294355), ink],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
                shrinkWrap: true,
                children: [
                  Image.asset(
                    'assets/branding/copperbreak-logo.png',
                    height: 178,
                    fit: BoxFit.contain,
                    semanticLabel: 'Copperbreak Pool',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Offline billiards',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(letterSpacing: 1.5, color: muted),
                  ),
                  const SizedBox(height: 32),
                  _ModeCard(
                    icon: Icons.sports_esports_outlined,
                    title: 'Free Play',
                    subtitle: 'Clear a full rack at your own pace',
                    onTap: () => open(context, const GameScreen()),
                    primary: true,
                  ),
                  const SizedBox(height: 12),
                  _ModeCard(
                    icon: Icons.adjust,
                    title: 'Shot Challenges',
                    subtitle: 'Six layouts with a shot limit',
                    onTap: () => open(context, const ChallengeMenu()),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => open(
                      context,
                      const InfoPage(
                        title: 'How to Play',
                        paragraphs: howToPlay,
                      ),
                    ),
                    icon: const Icon(Icons.help_outline),
                    label: const Text('How to Play'),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => open(
                          context,
                          const InfoPage(
                            title: 'Terms and Conditions',
                            paragraphs: terms,
                          ),
                        ),
                        child: const Text('Terms and Conditions'),
                      ),
                      TextButton(
                        onPressed: () => open(
                          context,
                          const InfoPage(
                            title: 'Privacy Policy',
                            paragraphs: privacy,
                          ),
                        ),
                        child: const Text('Privacy Policy'),
                      ),
                      TextButton(
                        onPressed: () => open(
                          context,
                          const InfoPage(
                            title: 'Contact Us',
                            paragraphs: contact,
                            showEmail: true,
                          ),
                        ),
                        child: const Text('Contact Us'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.primary = false,
  });

  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final foreground = primary ? ink : cream;
    return Material(
      color: primary ? copper : panel,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        leading: Icon(icon, color: foreground),
        title: Text(
          title,
          style: TextStyle(color: foreground, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: primary ? ink : muted),
        ),
        trailing: Icon(Icons.arrow_forward, color: foreground),
      ),
    );
  }
}

class ChallengeMenu extends StatelessWidget {
  const ChallengeMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shot Challenges')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: drills.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final drill = drills[index];
          return _ModeCard(
            icon: Icons.adjust,
            title: drill.title,
            subtitle: '${drill.description} · ${drill.shots} shots',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => GameScreen(drillIndex: index),
              ),
            ),
          );
        },
      ),
    );
  }
}

class InfoPage extends StatelessWidget {
  const InfoPage({
    super.key,
    required this.title,
    required this.paragraphs,
    this.showEmail = false,
  });

  final String title;
  final List<String> paragraphs;
  final bool showEmail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              for (final paragraph in paragraphs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Text(
                    paragraph,
                    style: const TextStyle(
                      color: cream,
                      fontSize: 16,
                      height: 1.55,
                    ),
                  ),
                ),
              if (showEmail) ...[
                const SelectableText(
                  supportEmail,
                  style: TextStyle(color: copper),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      const ClipboardData(text: supportEmail),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Support email copied')),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy email address'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

const howToPlay = [
  'Aim by tapping or dragging on the table. Use the two rotation buttons for small adjustments.',
  'Set the power with the slider, then tap Shoot. The dotted line shows the cue ball’s initial path.',
  'In Free Play, pocket all 15 numbered balls in any order. In Shot Challenges, clear the layout within its shot limit.',
  'If the cue ball drops into a pocket, it returns to an open spot when the balls stop. The shot still counts.',
];

const terms = [
  'Copperbreak Pool is an offline billiards game for personal entertainment.',
  'Every rack starts fresh when you leave the table or close the app. You can restart a rack from the game screen.',
  'For support or questions about these terms, use Contact Us from the main menu.',
];

const privacy = [
  'Copperbreak Pool runs offline and requires no account. This version contains no ads, analytics, or tracking SDKs.',
  'The game does not transmit your shots, game results, or device identifiers. Rack state stays in memory while you play.',
  'The Contact Us screen copies the support address to your clipboard when you choose Copy email address. If you email support yourself, your email provider handles delivery and the support recipient can read what you send.',
];

const contact = [
  'For questions, feedback, or bug reports, copy the address below and send a message from your email app. Please include your device model and what happened if you are reporting a bug.',
];
