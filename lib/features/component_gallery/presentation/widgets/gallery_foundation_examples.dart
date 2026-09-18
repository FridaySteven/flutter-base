import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_component_sizes.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_theme_extension.dart';
import '../../../../core/responsive/app_breakpoints.dart';
import '../../../../core/responsive/max_width_container.dart';
import '../../../../core/responsive/responsive_context.dart';
import 'gallery_section.dart';

final class GalleryFoundationExamples extends StatefulWidget {
  const GalleryFoundationExamples({super.key});

  @override
  State<GalleryFoundationExamples> createState() =>
      _GalleryFoundationExamplesState();
}

final class _GalleryFoundationExamplesState
    extends State<GalleryFoundationExamples> {
  double _width = 390;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final semantic = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GallerySection(
          title: 'AppColors / AppThemeExtension',
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final entry in <String, Color>{
                'primary': AppColors.primary,
                'success': semantic.success,
                'warning': semantic.warning,
                'destructive': semantic.destructive,
                'modalScrim': AppColors.modalScrim,
                'gradientStart': AppColors.appGradientStart,
                'gradientMiddle': AppColors.appGradientMiddle,
                'gradientEnd': AppColors.appGradientEnd,
                'surface': colors.surface,
                'onSurface': colors.onSurface,
                'outline': colors.outline,
              }.entries)
                SizedBox(
                  width: 124,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: entry.value,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(color: colors.outlineVariant),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(entry.key, style: text.labelMedium),
                      Text(
                        '#${entry.value.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppColors.appGradient),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                alignment: Alignment.center,
                child: Text(
                  'appGradient',
                  style: text.labelLarge?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'AppTypography',
          description: l10n.galleryTypographyNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final entry in <String, TextStyle?>{
                'headlineMedium': text.headlineMedium,
                'titleLarge': text.titleLarge,
                'titleMedium': text.titleMedium,
                'titleSmall': text.titleSmall,
                'bodyLarge': text.bodyLarge,
                'bodyMedium': text.bodyMedium,
                'bodySmall': text.bodySmall,
                'labelMedium': text.labelMedium,
                'labelSmall': text.labelSmall,
              }.entries)
                GalleryExample(
                  label: entry.key,
                  child: Text(l10n.galleryTypeSample, style: entry.value),
                ),
            ],
          ),
        ),
        GallerySection(
          title: 'AppSpacing',
          child: Column(
            children: [
              for (final entry in const <String, double>{
                'xxs': AppSpacing.xxs,
                'xs': AppSpacing.xs,
                'sm': AppSpacing.sm,
                'md': AppSpacing.md,
                'lg': AppSpacing.lg,
                'xl': AppSpacing.xl,
                'xxl': AppSpacing.xxl,
                'xxxl': AppSpacing.xxxl,
                'screen': AppSpacing.screen,
                'screenBottom': AppSpacing.screenBottom,
              }.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('${entry.key} · ${entry.value.toInt()}'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        width: entry.value,
                        height: AppSpacing.lg,
                        color: colors.primary,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        GallerySection(
          title: 'AppRadius',
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final entry in const <String, double>{
                'xs': AppRadius.xs,
                'sm': AppRadius.sm,
                'md': AppRadius.md,
                'lg': AppRadius.lg,
                'xl': AppRadius.xl,
                'xxl': AppRadius.xxl,
                'pill': AppRadius.pill,
              }.entries)
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 88,
                    minHeight: 64,
                  ),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(entry.value),
                  ),
                  child: Text(
                    '${entry.key}\n${entry.value.toInt()}',
                    textAlign: TextAlign.center,
                    style: text.labelLarge?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ),
            ],
          ),
        ),
        GallerySection(
          title: 'AppComponentSizes',
          description: l10n.gallerySizeTokensNote,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final entry in const <String, double>{
                'touchTarget': AppComponentSizes.touchTarget,
                'buttonHeight': AppComponentSizes.buttonHeight,
                'buttonHeightSmall': AppComponentSizes.buttonHeightSmall,
                'avatarSmall': AppComponentSizes.avatarSmall,
                'avatarMedium': AppComponentSizes.avatarMedium,
                'avatarLarge': AppComponentSizes.avatarLarge,
                'avatarProfile': AppComponentSizes.avatarProfile,
              }.entries)
                Chip(label: Text('${entry.key}: ${entry.value.toInt()}')),
            ],
          ),
        ),
        GallerySection(
          title: 'ResponsiveContext / AppBreakpoints',
          description: l10n.galleryResponsiveNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${_width.toInt()} dp · ${AppBreakpoints.classify(_width).name}',
              ),
              Slider(
                min: 320,
                max: 1200,
                divisions: 88,
                value: _width,
                label: '${_width.toInt()} dp',
                onChanged: (value) => setState(() => _width = value),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final width in [
                    390.0,
                    AppBreakpoints.mediumMin,
                    AppBreakpoints.expandedMin,
                  ])
                    ActionChip(
                      label: Text('${width.toInt()} dp'),
                      onPressed: () => setState(() => _width = width),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              MediaQuery(
                data: MediaQuery.of(context).copyWith(size: Size(_width, 900)),
                child: Builder(
                  builder: (context) => Text(
                    'w(16): ${context.w(16).toStringAsFixed(1)}\nsp(14): ${context.sp(14).toStringAsFixed(1)}\nr(10): ${context.r(10).toStringAsFixed(1)}',
                  ),
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'MaxWidthContainer',
          description: l10n.galleryMaxWidthNote,
          child: ColoredBox(
            color: colors.surfaceContainerHighest,
            child: MaxWidthContainer(
              maxWidth: 240,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                color: colors.primaryContainer,
                child: Text(
                  'maxWidth: 240',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
