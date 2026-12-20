import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';

/// A simple read-only page of titled paragraphs (Help & FAQ, Privacy & data).
class InfoScreen extends StatelessWidget {
  final String title;
  final String intro;
  final List<(String, String)> sections;

  const InfoScreen({
    super.key,
    required this.title,
    required this.intro,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(title, style: AppTypography.headlineSmall),
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(intro, style: AppTypography.bodyMedium),
          const SizedBox(height: 16),
          for (final (heading, body) in sections)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: AppRadii.radiusXl,
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(heading, style: AppTypography.titleMedium),
                  const SizedBox(height: 6),
                  Text(body, style: AppTypography.bodyMedium),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

const helpSections = <(String, String)>[
  (
    'I found something. What do I do?',
    'Tap Report Item, choose "I Found an Item", add a photo, a title, the '
        'place and a description, then publish. Keep the item safe. You will '
        'get an alert when someone claims it.',
  ),
  (
    'I lost something. What do I do?',
    'Tap Report Item and choose "I Lost an Item" so others can recognise it. '
        'If someone finds it they will message you and the note appears in '
        'your Alerts tab.',
  ),
  (
    'How do I claim an item?',
    'Open the item and tap "This is mine, claim it". Describe marks or '
        'contents only the owner would know. Only the finder and campus staff '
        'can read your answers.',
  ),
  (
    'How do I get my item back?',
    'When the finder approves your claim you get an alert with pickup '
        'instructions. Meet them, collect the item, and the finder marks it '
        'returned.',
  ),
  (
    'I am the finder. How do I review claims?',
    'My Reports → ⋮ on your report → Review claims. Approve with a pickup '
        'note, or decline with a reason the claimant will see.',
  ),
  (
    'Why are alerts not instant?',
    'Alerts refresh about once a minute while the app is open. There are no '
        'phone push notifications yet.',
  ),
  (
    'How do I report a bad post?',
    'Open the item, tap ⋮ and choose Flag Report. Campus moderators review '
        'flagged posts.',
  ),
];

const privacySections = <(String, String)>[
  (
    'What we store',
    'Your name, campus email and student ID, the reports you post, the '
        'claims you make and your alerts. They are kept on the campus lost & '
        'found server.',
  ),
  (
    'What others can see',
    'Reports are visible to signed-in students, including the item photo, '
        'place and your name as the reporter.',
  ),
  (
    'Claim answers are private',
    'What you write when claiming an item is shown only to the finder and to '
        'campus moderators or administrators.',
  ),
  (
    'Your session',
    'You stay signed in on this phone until you log out. Logging out removes '
        'the saved session from the device.',
  ),
  (
    'Removing your data',
    'Ask the app administrator to remove your account or a report.',
  ),
];
