import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization/generated/app_localizations.dart';
import '../../../../app/router/swipe_back_cubit.dart';
import '../../../../app/router/swipe_back_settings.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/app_toast.dart';

/// Controls the persisted navigation gesture preference on Android and iOS.
final class SettingsSwipeBackTile extends StatefulWidget {
  const SettingsSwipeBackTile({super.key});

  @override
  State<SettingsSwipeBackTile> createState() => _SettingsSwipeBackTileState();
}

final class _SettingsSwipeBackTileState extends State<SettingsSwipeBackTile> {
  bool _isSaving = false;

  Future<void> _onChanged(bool enabled) async {
    if (_isSaving) return;
    final cubit = context.read<SwipeBackCubit>();
    final style = enabled
        ? SwipeBackStyle.interactive
        : SwipeBackStyle.standard;
    if (style == cubit.state) return;

    setState(() => _isSaving = true);
    try {
      await cubit.setStyle(style);
    } on Object {
      if (!mounted) return;
      AppToast.show(
        context,
        AppLocalizations.of(context).baseSaveFailed,
        type: AppToastType.error,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.platform != TargetPlatform.android &&
        theme.platform != TargetPlatform.iOS) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SwipeBackCubit, SwipeBackStyle>(
      builder: (context, style) => MergeSemantics(
        child: ListTile(
          enabled: !_isSaving,
          onTap: _isSaving
              ? null
              : () => _onChanged(style != SwipeBackStyle.interactive),
          contentPadding: EdgeInsets.zero,
          trailing: AppSwitch(
            value: style == SwipeBackStyle.interactive,
            onChanged: _isSaving ? null : _onChanged,
          ),
          leading: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.sm),
              child: Icon(Icons.swipe_rounded),
            ),
          ),
          title: Text(l10n.settingsSwipeBackTitle),
          subtitle: Text(l10n.settingsSwipeBackDescription),
        ),
      ),
    );
  }
}
