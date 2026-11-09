import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radii.dart';
import '../../../../core/constants/app_typography.dart';
import '../../data/models/user_profile.dart';

/// Bottom sheet for the editable part of the profile (phone + sharing).
/// Returns the updated profile, or null when cancelled.
Future<UserProfile?> showEditContactSheet(
  BuildContext context,
  UserProfile profile,
) {
  return showModalBottomSheet<UserProfile>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surfaceCard,
    shape: const RoundedRectangleBorder(borderRadius: AppRadii.radiusTopSheet),
    builder: (_) => _EditContactSheet(profile: profile),
  );
}

class _EditContactSheet extends StatefulWidget {
  final UserProfile profile;

  const _EditContactSheet({required this.profile});

  @override
  State<_EditContactSheet> createState() => _EditContactSheetState();
}

class _EditContactSheetState extends State<_EditContactSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phone = TextEditingController(
    text: widget.profile.phone ?? '',
  );
  late bool _sharePhone = widget.profile.sharePhoneWithClaimants;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      widget.profile.copyWith(
        phone: _phone.text.trim(),
        sharePhoneWithClaimants: _sharePhone && _phone.text.trim().isNotEmpty,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: AppRadii.radiusLg,
      borderSide: const BorderSide(color: AppColors.outline),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: AppRadii.radiusPill,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Contact details', style: AppTypography.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Your name, email and student ID come from the campus directory and can\'t be changed here.',
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: 20),
            Text('Phone number', style: AppTypography.labelMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: '+880 1XXX-XXXXXX',
                hintStyle: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary.withValues(alpha: 0.5),
                ),
                prefixIcon: const Icon(
                  Icons.phone_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                filled: true,
                fillColor: AppColors.surface,
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
              ),
              validator: (value) {
                final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.isNotEmpty && digits.length < 7) {
                  return 'Enter a valid phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _sharePhone,
              activeTrackColor: AppColors.primary,
              onChanged: (v) => setState(() => _sharePhone = v),
              title: Text(
                'Share with approved claimants',
                style: AppTypography.labelLarge,
              ),
              subtitle: Text(
                'Only people whose claim you approve can see your number.',
                style: AppTypography.bodySmall,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  'Save changes',
                  style: AppTypography.labelLarge.copyWith(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
