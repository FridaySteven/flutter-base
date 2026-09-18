import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/responsive/max_width_container.dart';
import '../widgets/gallery_control_examples.dart';
import '../widgets/gallery_feedback_examples.dart';
import '../widgets/gallery_foundation_examples.dart';
import '../widgets/gallery_motion_examples.dart';
import '../widgets/gallery_scroll_examples.dart';
import '../widgets/gallery_media_examples.dart';
import '../widgets/gallery_form_examples.dart';
import '../widgets/gallery_display_examples.dart';
import '../widgets/gallery_profile_example.dart';

enum _GalleryCategory {
  buttons,
  inputs,
  forms,
  media,
  display,
  examples,
  feedback,
  scrolling,
  motion,
  foundations,
}

@RoutePage()
final class ComponentGalleryPage extends StatefulWidget {
  const ComponentGalleryPage({super.key});

  @override
  State<ComponentGalleryPage> createState() => _ComponentGalleryPageState();
}

final class _ComponentGalleryPageState extends State<ComponentGalleryPage> {
  _GalleryCategory _category = _GalleryCategory.buttons;
  Brightness? _brightness;
  Locale? _previewLocale;
  double? _previewWidth;
  double? _textScale;
  bool _reduceMotion = false;
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    locale: _previewLocale,
    child: Builder(builder: _buildGallery),
  );

  Widget _buildGallery(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = _brightness ?? Theme.of(context).brightness;
    final labels = <_GalleryCategory, String>{
      _GalleryCategory.buttons: l10n.galleryButtons,
      _GalleryCategory.inputs: l10n.galleryInputs,
      _GalleryCategory.forms: l10n.galleryForms,
      _GalleryCategory.media: l10n.galleryMedia,
      _GalleryCategory.display: l10n.galleryDisplay,
      _GalleryCategory.examples: l10n.galleryExamples,
      _GalleryCategory.feedback: l10n.galleryFeedback,
      _GalleryCategory.scrolling: l10n.galleryScrolling,
      _GalleryCategory.motion: l10n.galleryMotion,
      _GalleryCategory.foundations: l10n.galleryFoundations,
    };
    return Theme(
      data: brightness == Brightness.dark ? AppTheme.dark() : AppTheme.light(),
      child: ScaffoldMessenger(
        child: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: Text(l10n.galleryTitle),
              actions: [
                IconButton(
                  tooltip: brightness == Brightness.dark
                      ? l10n.baseThemeLight
                      : l10n.baseThemeDark,
                  icon: Icon(
                    brightness == Brightness.dark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  onPressed: () => setState(
                    () => _brightness = brightness == Brightness.dark
                        ? Brightness.light
                        : Brightness.dark,
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: MaxWidthContainer(
                maxWidth: 960,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screen,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          for (final category in _GalleryCategory.values)
                            Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.sm,
                              ),
                              child: ChoiceChip(
                                label: Text(labels[category]!),
                                selected: _category == category,
                                onSelected: (_) {
                                  if (_category == category) return;
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  if (_scrollController.hasClients) {
                                    _scrollController.jumpTo(0);
                                  }
                                  setState(() => _category = category);
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = (_previewWidth ?? constraints.maxWidth)
                              .clamp(0.0, constraints.maxWidth)
                              .toDouble();
                          final media = MediaQuery.of(context);
                          return Align(
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              width: width,
                              child: MediaQuery(
                                data: media.copyWith(
                                  size: Size(width, constraints.maxHeight),
                                  textScaler: _textScale == null
                                      ? media.textScaler
                                      : TextScaler.linear(_textScale!),
                                  disableAnimations:
                                      _reduceMotion || media.disableAnimations,
                                ),
                                child: Builder(
                                  builder: (context) => ListView(
                                    controller: _scrollController,
                                    keyboardDismissBehavior:
                                        ScrollViewKeyboardDismissBehavior
                                            .onDrag,
                                    padding: const EdgeInsets.all(
                                      AppSpacing.screen,
                                    ),
                                    children: [
                                      ExpansionTile(
                                        title: Text(
                                          l10n.galleryPreviewControls,
                                        ),
                                        leading: const Icon(Icons.tune),
                                        childrenPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.screen,
                                              vertical: AppSpacing.sm,
                                            ),
                                        children: [
                                          Wrap(
                                            spacing: AppSpacing.lg,
                                            runSpacing: AppSpacing.sm,
                                            children: [
                                              _PreviewMenu<String>(
                                                label:
                                                    l10n.galleryPreviewLanguage,
                                                value:
                                                    _previewLocale
                                                        ?.languageCode ??
                                                    'device',
                                                values: {
                                                  'device':
                                                      l10n.galleryPreviewDevice,
                                                  'en': 'English',
                                                  'id': 'Bahasa Indonesia',
                                                  'zh': '中文',
                                                },
                                                onChanged: (value) =>
                                                    setState(() {
                                                      _previewLocale =
                                                          value == 'device'
                                                          ? null
                                                          : Locale(value);
                                                    }),
                                              ),
                                              _PreviewMenu<double>(
                                                label:
                                                    l10n.galleryPreviewTextSize,
                                                value: _textScale ?? 0,
                                                values: {
                                                  0: l10n.galleryPreviewDevice,
                                                  1: '100%',
                                                  1.3: '130%',
                                                  1.8: '180%',
                                                },
                                                onChanged: (value) =>
                                                    setState(() {
                                                      _textScale = value == 0
                                                          ? null
                                                          : value;
                                                    }),
                                              ),
                                              _PreviewMenu<double>(
                                                label: l10n.galleryPreviewWidth,
                                                value: _previewWidth ?? 0,
                                                values: {
                                                  0: l10n.galleryPreviewDevice,
                                                  320: '320 dp',
                                                  390: '390 dp',
                                                  600: '600 dp',
                                                },
                                                onChanged: (value) =>
                                                    setState(() {
                                                      _previewWidth = value == 0
                                                          ? null
                                                          : value;
                                                    }),
                                              ),
                                            ],
                                          ),
                                          SwitchListTile.adaptive(
                                            contentPadding: EdgeInsets.zero,
                                            title: Text(
                                              l10n.galleryPreviewReduceMotion,
                                            ),
                                            value: _reduceMotion,
                                            onChanged: (value) => setState(
                                              () => _reduceMotion = value,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      Text(
                                        labels[_category]!,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.headlineMedium,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(l10n.galleryDescription),
                                      const SizedBox(height: AppSpacing.xxl),
                                      switch (_category) {
                                        _GalleryCategory.buttons =>
                                          const GalleryButtonExamples(),
                                        _GalleryCategory.inputs =>
                                          const GalleryInputExamples(),
                                        _GalleryCategory.forms =>
                                          const GalleryFormExamples(),
                                        _GalleryCategory.media =>
                                          const GalleryMediaExamples(),
                                        _GalleryCategory.display =>
                                          const GalleryDisplayExamples(),
                                        _GalleryCategory.examples =>
                                          const GalleryProfileExample(),
                                        _GalleryCategory.feedback =>
                                          const GalleryFeedbackExamples(),
                                        _GalleryCategory.scrolling =>
                                          const GalleryScrollExamples(),
                                        _GalleryCategory.motion =>
                                          const GalleryMotionExamples(),
                                        _GalleryCategory.foundations =>
                                          const GalleryFoundationExamples(),
                                      },
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _PreviewMenu<T> extends StatelessWidget {
  const _PreviewMenu({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });
  final String label;
  final T value;
  final Map<T, String> values;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    initialValue: value,
    tooltip: label,
    onSelected: onChanged,
    itemBuilder: (_) => [
      for (final item in values.entries)
        PopupMenuItem(value: item.key, child: Text(item.value)),
    ],
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text('$label: ${values[value]}')),
          const Icon(Icons.arrow_drop_down),
        ],
      ),
    ),
  );
}
