import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/forms/app_validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_date_time_field.dart';
import '../../../../core/widgets/app_selection_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast.dart';
import 'gallery_section.dart';

final class GalleryFormExamples extends StatefulWidget {
  const GalleryFormExamples({super.key});

  @override
  State<GalleryFormExamples> createState() => _GalleryFormExamplesState();
}

final class _GalleryFormExamplesState extends State<GalleryFormExamples> {
  final _formKey = GlobalKey<FormState>();
  bool _readOnly = false;
  bool _enabled = true;
  String _density = 'comfortable';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GallerySection(
            title: l10n.galleryForms,
            description: l10n.galleryFormsDescription,
            child: Column(
              children: [
                AppTextField(
                  label: l10n.demoName,
                  hint: l10n.galleryNameHint,
                  enabled: _enabled,
                  readOnly: _readOnly,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 60,
                  validator: AppValidators.required(l10n.demoRequired),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: l10n.demoEmail,
                  enabled: _enabled,
                  readOnly: _readOnly,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: AppValidators.compose([
                    AppValidators.required(l10n.demoRequired),
                    AppValidators.email(l10n.galleryValidationMessage),
                  ]),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: l10n.demoQuantity,
                  helperText: l10n.demoDigitsHint,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  maxLength: 4,
                  enabled: _enabled,
                  readOnly: _readOnly,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: l10n.demoAbout,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 250,
                  enabled: _enabled,
                  readOnly: _readOnly,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.galleryDisabled),
                  value: !_enabled,
                  onChanged: (value) => setState(() => _enabled = !value),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.demoReadOnly),
                  value: _readOnly,
                  onChanged: (value) => setState(() => _readOnly = value),
                ),
              ],
            ),
          ),
          GallerySection(
            title: l10n.demoSelection,
            child: Column(
              children: [
                AppSelectionField<String>(
                  label: l10n.demoCountry,
                  options: demoCountryOptions(l10n),
                  validator: (value) =>
                      value == null ? l10n.demoRequired : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppMultiSelectionField<String>(
                  label: l10n.demoInterests,
                  options: demoInterestOptions(l10n),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppDateField(
                  label: l10n.demoDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTimeField(label: l10n.demoTime),
              ],
            ),
          ),
          GallerySection(
            title: l10n.demoSegmented,
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'compact', label: Text(l10n.demoCompact)),
                ButtonSegment(
                  value: 'comfortable',
                  label: Text(l10n.demoComfortable),
                ),
              ],
              selected: {_density},
              onSelectionChanged: (value) =>
                  setState(() => _density = value.single),
            ),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton.primary(
                label: l10n.demoValidate,
                onPressed: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  if (_formKey.currentState!.validate()) {
                    AppToast.show(context, l10n.demoFormValid);
                  }
                },
              ),
              AppButton.outline(
                label: l10n.demoReset,
                onPressed: () {
                  _formKey.currentState!.reset();
                  setState(() {
                    _enabled = true;
                    _readOnly = false;
                    _density = 'comfortable';
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

List<AppSelectionOption<String>> demoCountryOptions(AppLocalizations l10n) => [
  AppSelectionOption(value: 'my', label: l10n.demoMalaysia),
  AppSelectionOption(value: 'id', label: l10n.demoIndonesia),
  AppSelectionOption(value: 'sg', label: l10n.demoSingapore),
];

List<AppSelectionOption<String>> demoInterestOptions(AppLocalizations l10n) => [
  AppSelectionOption(value: 'design', label: l10n.demoDesign),
  AppSelectionOption(value: 'technology', label: l10n.demoTechnology),
  AppSelectionOption(value: 'travel', label: l10n.demoTravel),
];
