import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/platform/app_exit_handler.dart';
import '../../../../core/widgets/app_animated_reveal.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_double_back_exit_scope.dart';
import '../../../../core/widgets/app_switch.dart';
import 'gallery_section.dart';

final class GalleryMotionExamples extends StatefulWidget {
  const GalleryMotionExamples({super.key});

  @override
  State<GalleryMotionExamples> createState() => _GalleryMotionExamplesState();
}

final class _GalleryMotionExamplesState extends State<GalleryMotionExamples> {
  bool _visible = true;
  bool _reduceMotion = false;
  int _replay = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          title: l10n.galleryMotionTitle,
          description: l10n.galleryMotionDescription,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.galleryMotionVisible),
                trailing: AppSwitch(
                  value: _visible,
                  onChanged: (value) => setState(() => _visible = value),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.galleryMotionReduced),
                trailing: AppSwitch(
                  value: _reduceMotion,
                  onChanged: (value) => setState(() => _reduceMotion = value),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton.outline(
                label: l10n.galleryMotionReplay,
                icon: Icons.replay,
                onPressed: () => setState(() {
                  _visible = true;
                  _replay++;
                }),
              ),
              const SizedBox(height: AppSpacing.xl),
              MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  disableAnimations:
                      _reduceMotion || MediaQuery.disableAnimationsOf(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _RevealExample(
                      key: ValueKey('top-$_replay'),
                      label: l10n.galleryMotionTop,
                      alignment: Alignment.topCenter,
                      visible: _visible,
                    ),
                    _RevealExample(
                      key: ValueKey('bottom-$_replay'),
                      label: l10n.galleryMotionBottom,
                      alignment: Alignment.bottomCenter,
                      visible: _visible,
                    ),
                    _RevealExample(
                      key: ValueKey('initial-$_replay'),
                      label: l10n.galleryMotionNoInitial,
                      alignment: Alignment.topCenter,
                      animateInitially: false,
                      visible: _visible,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          title: l10n.galleryNavigationTitle,
          description: l10n.galleryNavigationDescription,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton.primary(
                label: l10n.galleryNavigationOpen,
                icon: Icons.tab_outlined,
                onPressed: () => context.router.push(
                  GalleryTabShellRoute(previewTheme: Theme.of(context)),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              GalleryExample(
                label: l10n.galleryNavigationGestures,
                child: Text(l10n.galleryNavigationGesturesDescription),
              ),
              GalleryExample(
                label: l10n.galleryNavigationInteractivePush,
                child: Text(l10n.galleryNavigationInteractivePushDescription),
              ),
              GalleryExample(
                label: l10n.galleryNavigationStatusBar,
                child: Text(l10n.galleryNavigationStatusBarDescription),
              ),
              GalleryExample(
                label: l10n.galleryNavigationDoubleBack,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.galleryNavigationDoubleBackDescription),
                    const SizedBox(height: AppSpacing.md),
                    if (kIsWeb)
                      Text(l10n.galleryNavigationDoubleBackNative)
                    else
                      const _DoubleBackPreview(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _RevealExample extends StatelessWidget {
  const _RevealExample({
    required this.label,
    required this.alignment,
    required this.visible,
    this.animateInitially = true,
    super.key,
  });

  final String label;
  final Alignment alignment;
  final bool visible;
  final bool animateInitially;

  @override
  Widget build(BuildContext context) => GalleryExample(
    label: label,
    child: AppAnimatedReveal(
      alignment: alignment,
      animateInitially: animateInitially,
      child: visible
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                AppLocalizations.of(context).galleryMotionContent,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            )
          : null,
    ),
  );
}

final class _DoubleBackPreview extends StatefulWidget {
  const _DoubleBackPreview();

  @override
  State<_DoubleBackPreview> createState() => _DoubleBackPreviewState();
}

final class _DoubleBackPreviewState extends State<_DoubleBackPreview> {
  final _event = ValueNotifier<int>(0);

  @override
  void dispose() {
    _event.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 260,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Theme(
        // Exercise the Android scope using a harmless injected exit handler.
        data: Theme.of(context).copyWith(platform: TargetPlatform.android),
        child: ScaffoldMessenger(
          child: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (previewContext) {
                final l10n = AppLocalizations.of(previewContext);
                return AppDoubleBackExitScope(
                  canPop: false,
                  exitHandler: const _PreviewExitHandler(),
                  onFirstExitRequested: () => _event.value = 1,
                  onExitRequested: () => _event.value = 2,
                  child: Scaffold(
                    backgroundColor: Theme.of(
                      previewContext,
                    ).colorScheme.surfaceContainer,
                    body: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ValueListenableBuilder<int>(
                            valueListenable: _event,
                            builder: (_, event, _) => Text(switch (event) {
                              1 => l10n.galleryNavigationBackFirst,
                              2 => l10n.galleryNavigationBackSecond,
                              _ => l10n.galleryNavigationBackReady,
                            }),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppButton.outline(
                            label: l10n.galleryNavigationSendBack,
                            icon: Icons.arrow_back,
                            onPressed: () =>
                                Navigator.of(previewContext).maybePop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

final class _PreviewExitHandler implements AppExitHandler {
  const _PreviewExitHandler();

  @override
  Future<void> moveTaskToBack() async {}
}
