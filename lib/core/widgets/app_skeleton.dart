import 'package:flutter/material.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_component_sizes.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';

enum _SkeletonKind { list, card, profile }

/// Static initial-loading placeholders, including for reduced-motion users.
/// The whole placeholder exposes a single loading announcement.
final class AppSkeleton extends StatelessWidget {
  const AppSkeleton.list({this.itemCount = 3, super.key})
    : assert(itemCount > 0),
      _kind = _SkeletonKind.list;

  const AppSkeleton.card({super.key})
    : itemCount = 1,
      _kind = _SkeletonKind.card;

  const AppSkeleton.profile({super.key})
    : itemCount = 1,
      _kind = _SkeletonKind.profile;

  final int itemCount;
  final _SkeletonKind _kind;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).appSkeletonLoading,
    liveRegion: true,
    child: ExcludeSemantics(
      child: switch (_kind) {
        _SkeletonKind.list => Column(
          children: [
            for (var index = 0; index < itemCount; index++) ...[
              if (index > 0) const SizedBox(height: AppSpacing.lg),
              const _SkeletonRow(),
            ],
          ],
        ),
        _SkeletonKind.card => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(aspectRatio: 16 / 9, child: _SkeletonBlock()),
            SizedBox(height: AppSpacing.md),
            _SkeletonBlock(height: 16),
            SizedBox(height: AppSpacing.sm),
            FractionallySizedBox(
              widthFactor: 0.65,
              child: _SkeletonBlock(height: 12),
            ),
          ],
        ),
        _SkeletonKind.profile => const Column(
          children: [
            _SkeletonBlock(height: 72, width: 72, radius: AppRadius.pill),
            SizedBox(height: AppSpacing.lg),
            FractionallySizedBox(
              widthFactor: 0.5,
              child: _SkeletonBlock(height: 18),
            ),
            SizedBox(height: AppSpacing.sm),
            FractionallySizedBox(
              widthFactor: 0.75,
              child: _SkeletonBlock(height: 12),
            ),
          ],
        ),
      },
    ),
  );
}

final class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      _SkeletonBlock(
        height: AppComponentSizes.avatarMedium,
        width: AppComponentSizes.avatarMedium,
        radius: AppRadius.pill,
      ),
      SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SkeletonBlock(height: 14),
            SizedBox(height: AppSpacing.sm),
            FractionallySizedBox(
              widthFactor: 0.65,
              child: _SkeletonBlock(height: 10),
            ),
          ],
        ),
      ),
    ],
  );
}

final class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({this.height, this.width, this.radius = AppRadius.sm});

  final double? height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
