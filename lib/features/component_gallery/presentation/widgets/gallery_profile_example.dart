import 'package:flutter/material.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../screens/gallery_profile_page.dart';
import 'gallery_section.dart';

final class GalleryProfileExample extends StatelessWidget {
  const GalleryProfileExample({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GallerySection(
      title: l10n.demoEditProfile,
      description: l10n.demoProfileDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.demoProfileLocalOnly),
          const SizedBox(height: AppSpacing.lg),
          AppButton.primary(
            label: l10n.demoOpenProfile,
            icon: Icons.person_outline,
            onPressed: () {
              final media = MediaQuery.of(context);
              final locale = Localizations.localeOf(context);
              final themes = InheritedTheme.capture(
                from: context,
                to: Navigator.of(context).context,
              );
              Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (routeContext) => themes.wrap(
                    Localizations.override(
                      context: routeContext,
                      locale: locale,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = media.size.width
                              .clamp(0.0, constraints.maxWidth)
                              .toDouble();
                          return Center(
                            child: SizedBox(
                              width: width,
                              child: MediaQuery(
                                data: MediaQuery.of(context).copyWith(
                                  size: Size(width, constraints.maxHeight),
                                  textScaler: media.textScaler,
                                  disableAnimations: media.disableAnimations,
                                ),
                                child: const GalleryProfilePage(),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
