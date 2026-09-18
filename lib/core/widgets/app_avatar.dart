import 'package:flutter/material.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_component_sizes.dart';
import '../media/app_image_source.dart';
import 'app_image.dart';

final class AppAvatar extends StatelessWidget {
  const AppAvatar({
    this.source,
    this.name,
    this.size = AppComponentSizes.avatarMedium,
    this.onEdit,
    this.editTooltip,
    super.key,
  }) : assert(size > 0);

  final AppImageSource? source;
  final String? name;
  final double size;
  final VoidCallback? onEdit;
  final String? editTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final words = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    final initials = words.isEmpty
        ? ''
        : '${words.first.characters.first}${words.length > 1 ? words.last.characters.first : ''}'
              .toUpperCase();
    final avatar = Semantics(
      label: name,
      image: true,
      child: ClipOval(
        child: AppImage(
          source: source,
          width: size,
          height: size,
          fallback: ColoredBox(
            color: colors.primaryContainer,
            child: Center(
              child: initials.isEmpty
                  ? Icon(
                      Icons.person_outline_rounded,
                      size: size * .55,
                      color: colors.onPrimaryContainer,
                    )
                  : ExcludeSemantics(
                      child: Padding(
                        padding: EdgeInsets.all(size * .1),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            initials,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontSize: size * .36,
                                ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
    if (onEdit == null) return avatar;
    return Tooltip(
      message: editTooltip ?? AppLocalizations.of(context).mediaEditAvatar,
      child: Semantics(
        button: true,
        label: editTooltip ?? AppLocalizations.of(context).mediaEditAvatar,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onEdit,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: kMinInteractiveDimension,
              minHeight: kMinInteractiveDimension,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                avatar,
                PositionedDirectional(
                  end: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.surface, width: 2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Icon(
                        Icons.edit_outlined,
                        size: 14,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
