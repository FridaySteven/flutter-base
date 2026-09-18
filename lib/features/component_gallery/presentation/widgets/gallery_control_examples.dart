import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_checkbox.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast.dart';
import 'gallery_section.dart';

final class GalleryButtonExamples extends StatelessWidget {
  const GalleryButtonExamples({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void onPressed() => AppToast.show(context, l10n.galleryActionComplete);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final variant in AppButtonVariant.values)
          GallerySection(
            title: 'AppButton.${variant.name}',
            description: variant == AppButtonVariant.compact
                ? l10n.galleryCompactNote
                : null,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.md,
              children: [
                AppButton(
                  variant: variant,
                  label: l10n.galleryDefault,
                  onPressed: onPressed,
                ),
                AppButton(
                  variant: variant,
                  label: l10n.galleryWithIcon,
                  icon: Icons.add,
                  onPressed: onPressed,
                ),
                AppButton(
                  variant: variant,
                  label: l10n.galleryWidgetIcon,
                  icon: const Icon(Icons.check_circle_outline),
                  onPressed: onPressed,
                ),
                AppButton(
                  variant: variant,
                  label: l10n.galleryDisabled,
                  onPressed: null,
                ),
                AppButton(
                  variant: variant,
                  label: l10n.galleryLoading,
                  isLoading: true,
                  onPressed: onPressed,
                ),
              ],
            ),
          ),
        GallerySection(
          title: l10n.gallerySizing,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GalleryExample(
                label: l10n.galleryFullWidth,
                child: AppButton.primary(
                  label: l10n.galleryFullWidth,
                  width: double.infinity,
                  onPressed: onPressed,
                ),
              ),
              GalleryExample(
                label: l10n.galleryCustomSize,
                child: AppButton(
                  variant: AppButtonVariant.outline,
                  label: l10n.galleryCustomSize,
                  height: 64,
                  width: 220,
                  borderRadius: AppRadius.pill,
                  onPressed: onPressed,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class GalleryInputExamples extends StatefulWidget {
  const GalleryInputExamples({super.key});

  @override
  State<GalleryInputExamples> createState() => _GalleryInputExamplesState();
}

final class _GalleryInputExamplesState extends State<GalleryInputExamples> {
  final _search = TextEditingController(text: 'Flutter');
  final _password = TextEditingController(text: 'Flutter123!');
  bool _checked = true;
  bool _unchecked = false;
  bool _on = true;
  bool _off = false;

  @override
  void dispose() {
    _search.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          title: 'AppTextField',
          child: Column(
            children: [
              GalleryExample(
                label: l10n.galleryDefault,
                child: AppTextField(hint: l10n.galleryNameHint),
              ),
              GalleryExample(
                label: l10n.galleryDecoratedField,
                child: AppTextField(
                  hint: l10n.galleryNameHint,
                  leading: const Icon(Icons.person_outline),
                  prefix: const Text('@'),
                  trailing: const Icon(Icons.verified_outlined),
                ),
              ),
              GalleryExample(
                label: l10n.galleryEmailField,
                child: AppTextField(
                  hint: l10n.galleryEmailHint,
                  leading: const Icon(Icons.mail_outline),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                ),
              ),
              GalleryExample(
                label: l10n.galleryValidation,
                child: AppTextField(
                  hint: l10n.galleryEmailHint,
                  errorText: l10n.galleryValidationMessage,
                ),
              ),
              GalleryExample(
                label: 'AppTextField.search',
                child: AppTextField.search(
                  hint: l10n.gallerySearchHint,
                  controller: _search,
                ),
              ),
              GalleryExample(
                label: 'AppTextField.password',
                child: AppTextField.password(
                  hint: l10n.galleryPasswordHint,
                  controller: _password,
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'AppCheckbox',
          child: Column(
            children: [
              _SelectionRow(
                label: l10n.gallerySelected,
                child: AppCheckbox(
                  value: _checked,
                  onChanged: (value) => setState(() => _checked = value),
                ),
              ),
              _SelectionRow(
                label: l10n.galleryUnselected,
                child: AppCheckbox(
                  value: _unchecked,
                  onChanged: (value) => setState(() => _unchecked = value),
                ),
              ),
              _SelectionRow(
                label: '${l10n.galleryDisabled} · ${l10n.gallerySelected}',
                child: const AppCheckbox(value: true, onChanged: null),
              ),
              _SelectionRow(
                label: '${l10n.galleryDisabled} · ${l10n.galleryUnselected}',
                child: const AppCheckbox(value: false, onChanged: null),
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'AppSwitch',
          description: l10n.gallerySwitchHint,
          child: Column(
            children: [
              _SelectionRow(
                label: l10n.gallerySelected,
                child: AppSwitch(
                  value: _on,
                  onChanged: (value) => setState(() => _on = value),
                ),
              ),
              _SelectionRow(
                label: l10n.galleryUnselected,
                child: AppSwitch(
                  value: _off,
                  onChanged: (value) => setState(() => _off = value),
                ),
              ),
              _SelectionRow(
                label: '${l10n.galleryDisabled} · ${l10n.gallerySelected}',
                child: const AppSwitch(value: true, onChanged: null),
              ),
              _SelectionRow(
                label: '${l10n.galleryDisabled} · ${l10n.galleryUnselected}',
                child: const AppSwitch(value: false, onChanged: null),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _SelectionRow extends StatelessWidget {
  const _SelectionRow({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: MergeSemantics(
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: AppSpacing.md),
          child,
        ],
      ),
    ),
  );
}
