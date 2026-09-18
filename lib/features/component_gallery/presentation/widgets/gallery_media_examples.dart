import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/theme/app_component_sizes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/media/app_image_source.dart';
import '../../../../core/media/app_media_file.dart';
import '../../../../core/media/app_media_preset.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/app_image_viewer.dart';
import '../../../../core/widgets/app_media_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import 'gallery_section.dart';

final class GalleryMediaExamples extends StatefulWidget {
  const GalleryMediaExamples({super.key});

  @override
  State<GalleryMediaExamples> createState() => _GalleryMediaExamplesState();
}

final class _GalleryMediaExamplesState extends State<GalleryMediaExamples> {
  final _url = TextEditingController();
  final _urlForm = GlobalKey<FormState>();
  AppImageSource? _networkImage;
  List<AppMediaFile> _avatar = [];

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          title: l10n.demoAvatar,
          description: l10n.demoAvatarDescription,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const AppAvatar(
                    name: 'Alex Tan',
                    size: AppComponentSizes.avatarSmall,
                  ),
                  const AppAvatar(name: 'Alex Tan'),
                  const AppAvatar(size: AppComponentSizes.avatarLarge),
                  AppAvatar(
                    name: 'Alex Tan',
                    size: AppComponentSizes.avatarProfile,
                    source: _avatar.isEmpty
                        ? null
                        : AppImageSource.file(_avatar.single.path),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppMediaField(
                label: l10n.demoAvatar,
                helperText: l10n.demoAvatarHint,
                preset: const AppMediaPreset.avatar(),
                onChanged: (value) => setState(() => _avatar = value),
              ),
            ],
          ),
        ),
        GallerySection(
          title: l10n.demoMediaAttachments,
          description: l10n.demoMediaAttachmentsHint,
          child: AppMediaField(
            label: l10n.demoMediaAttachments,
            preset: const AppMediaPreset(
              allowedKinds: {AppMediaKind.image, AppMediaKind.video},
              maxCount: 3,
              maxBytes: 25 * 1024 * 1024,
              maxWidth: 4096,
              maxHeight: 4096,
              maxVideoDuration: Duration(seconds: 30),
            ),
          ),
        ),
        GallerySection(
          title: l10n.demoDocuments,
          description: l10n.demoDocumentsHint,
          child: AppMediaField(
            label: l10n.demoDocuments,
            preset: const AppMediaPreset(
              allowedKinds: {AppMediaKind.file},
              allowedExtensions: {'pdf', 'txt'},
              sources: {AppMediaSource.files},
              maxCount: 3,
              maxBytes: 10 * 1024 * 1024,
            ),
          ),
        ),
        GallerySection(
          title: l10n.demoNetworkImage,
          description: l10n.demoNetworkImageHint,
          child: Form(
            key: _urlForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _url,
                  label: l10n.demoImageUrl,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    final uri = Uri.tryParse(value?.trim() ?? '');
                    return uri != null &&
                            uri.scheme == 'https' &&
                            uri.host.isNotEmpty
                        ? null
                        : l10n.demoImageUrlError;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton.outline(
                  label: l10n.demoLoadImage,
                  onPressed: () {
                    if (_urlForm.currentState!.validate()) {
                      FocusManager.instance.primaryFocus?.unfocus();
                      setState(
                        () => _networkImage = AppImageSource.network(
                          _url.text.trim(),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppImage(
                  source: _networkImage,
                  height: 180,
                  fit: BoxFit.contain,
                  semanticLabel: l10n.demoNetworkImage,
                ),
                if (_networkImage case final source?) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppButton.outline(
                    label: l10n.demoOpenViewer,
                    icon: Icons.zoom_in,
                    onPressed: () =>
                        showAppImageViewer(context: context, sources: [source]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
