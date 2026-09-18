import 'package:flutter/material.dart';

import '../../../../app/localization/failure_localization.dart';
import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/theme/app_component_sizes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/forms/app_validators.dart';
import '../../../../core/media/app_image_source.dart';
import '../../../../core/media/app_media_file.dart';
import '../../../../core/media/app_media_picker_factory.dart';
import '../../../../core/media/app_media_preset.dart';
import '../../../../core/responsive/max_width_container.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_confirmation_dialog.dart';
import '../../../../core/widgets/app_media_field.dart';
import '../../../../core/widgets/app_selection_field.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../data/demo_profile_repository.dart';
import '../../domain/demo_profile.dart';
import '../widgets/gallery_form_examples.dart';

final class GalleryProfilePage extends StatefulWidget {
  const GalleryProfilePage({super.key});

  @override
  State<GalleryProfilePage> createState() => _GalleryProfilePageState();
}

final class _GalleryProfilePageState extends State<GalleryProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _avatarKey = GlobalKey<AppMediaFieldState>();
  final _name = TextEditingController(text: 'Alex Tan');
  final _email = TextEditingController(text: 'alex@example.com');
  final _about = TextEditingController();
  final _repository = DemoProfileRepository();
  String? _country = 'my';
  List<String> _interests = ['design'];
  List<AppMediaFile> _avatar = [];
  late DemoProfile _saved;
  bool _saving = false;
  bool _allowLeave = false;
  bool _confirming = false;
  bool _emailRejected = false;
  Failure? _saveFailure;
  DemoSaveOutcome _nextOutcome = DemoSaveOutcome.success;
  int _outcomeRevision = 0;

  @override
  void initState() {
    super.initState();
    _saved = _draft;
  }

  DemoProfile get _draft => DemoProfile(
    name: _name.text,
    email: _email.text,
    about: _about.text,
    country: _country,
    interests: List.unmodifiable(_interests),
    avatar: List.unmodifiable(_avatar),
  );

  bool get _dirty => _draft != _saved;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (_saving || _confirming || _allowLeave) return;
    _confirming = true;
    final discard =
        !_dirty || await showAppDiscardChangesDialog(context: context);
    _confirming = false;
    if (!mounted || !discard) return;
    setState(() => _allowLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final snapshot = _draft;
    final outcome = _nextOutcome;
    setState(() {
      _saving = true;
      _saveFailure = null;
    });
    final result = await _repository.save(snapshot, outcome: outcome);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = false;
      _nextOutcome = DemoSaveOutcome.success;
      _outcomeRevision++;
      result.fold(
        (failure) {
          _saveFailure = failure;
          _emailRejected =
              failure is ValidationFailure &&
              failure.fieldErrors.containsKey('email');
        },
        (profile) {
          _saved = profile;
          _emailRejected = false;
        },
      );
    });
    if (result.isRight) AppToast.show(context, l10n.demoProfileSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope<void>(
      canPop: _allowLeave || (!_dirty && !_saving),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.demoEditProfile),
          leading: BackButton(onPressed: _leave),
        ),
        body: SafeArea(
          child: MaxWidthContainer(
            maxWidth: 640,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  Text(l10n.demoProfileLocalOnly),
                  const SizedBox(height: AppSpacing.xxl),
                  Center(
                    child: AppAvatar(
                      source: _avatar.isEmpty
                          ? null
                          : AppImageSource.file(_avatar.single.path),
                      name: _name.text,
                      size: AppComponentSizes.avatarProfile,
                      onEdit: !_saving && createAppMediaPicker().isAvailable
                          ? () => _avatarKey.currentState?.choose()
                          : null,
                      editTooltip: l10n.demoChangeAvatar,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppMediaField(
                    key: _avatarKey,
                    label: l10n.demoAvatar,
                    helperText: l10n.demoAvatarHint,
                    preset: AppMediaPreset.avatar(),
                    enabled: !_saving,
                    onChanged: (files) => setState(() => _avatar = files),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AutofillGroup(
                    child: Column(
                      children: [
                        AppTextField(
                          controller: _name,
                          label: l10n.demoName,
                          enabled: !_saving,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          maxLength: 60,
                          validator: AppValidators.required(l10n.demoRequired),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _email,
                          label: l10n.demoEmail,
                          enabled: !_saving,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          errorText: _emailRejected
                              ? l10n.demoEmailInUse
                              : null,
                          validator: AppValidators.compose([
                            AppValidators.required(l10n.demoRequired),
                            AppValidators.email(l10n.galleryValidationMessage),
                          ]),
                          onChanged: (_) => setState(() {
                            _emailRejected = false;
                            if (_saveFailure is ValidationFailure) {
                              _saveFailure = null;
                            }
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _about,
                    label: l10n.demoAbout,
                    enabled: !_saving,
                    minLines: 3,
                    maxLines: 5,
                    maxLength: 250,
                    keyboardType: TextInputType.multiline,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppSelectionField<String>(
                    label: l10n.demoCountry,
                    options: demoCountryOptions(l10n),
                    initialValue: _country,
                    enabled: !_saving,
                    validator: (value) =>
                        value == null ? l10n.demoRequired : null,
                    onChanged: (value) => setState(() => _country = value),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppMultiSelectionField<String>(
                    label: l10n.demoInterests,
                    options: demoInterestOptions(l10n),
                    initialValue: _interests,
                    enabled: !_saving,
                    onChanged: (value) => setState(() => _interests = value),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  AppSelectionField<DemoSaveOutcome>(
                    key: ValueKey(_outcomeRevision),
                    label: l10n.demoNextSave,
                    helperText: l10n.demoNextSaveHint,
                    initialValue: _nextOutcome,
                    searchable: false,
                    enabled: !_saving,
                    options: [
                      AppSelectionOption(
                        value: DemoSaveOutcome.success,
                        label: l10n.demoSaveSuccess,
                      ),
                      AppSelectionOption(
                        value: DemoSaveOutcome.serverError,
                        label: l10n.demoSaveFailure,
                      ),
                      AppSelectionOption(
                        value: DemoSaveOutcome.emailError,
                        label: l10n.demoSaveEmailError,
                      ),
                    ],
                    onChanged: (value) => setState(
                      () => _nextOutcome = value ?? DemoSaveOutcome.success,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppStatusChip(
                      label: _dirty
                          ? l10n.demoUnsavedChanges
                          : l10n.demoNoUnsavedChanges,
                      tone: _dirty
                          ? AppStatusTone.warning
                          : AppStatusTone.success,
                    ),
                  ),
                  if (_saveFailure case final failure?) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        failure is ValidationFailure
                            ? l10n.demoCorrectEmail
                            : failure.localizedMessage(l10n),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppButton.primary(
                    label: _saveFailure == null
                        ? l10n.demoSave
                        : l10n.demoRetrySave,
                    icon: Icons.check,
                    isLoading: _saving,
                    onPressed: _save,
                    width: double.infinity,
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
