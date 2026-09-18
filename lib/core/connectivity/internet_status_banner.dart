import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/localization/generated/app_localizations.dart';
import '../../app/theme/app_spacing.dart';
import '../widgets/app_toast.dart';
import 'internet_cubit.dart';
import 'internet_status.dart';

final class InternetStatusBannerGate extends StatelessWidget {
  const InternetStatusBannerGate({
    required this.enabled,
    required this.child,
    super.key,
  });

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return InternetStatusBanner(child: child);
  }
}

final class InternetStatusBanner extends StatelessWidget {
  const InternetStatusBanner({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InternetCubit, InternetState>(
      listenWhen: (previous, current) {
        return current.recoveryTick > previous.recoveryTick;
      },
      listener: (context, _) {
        AppToast.show(
          context,
          AppLocalizations.of(context).internetReconnectedMessage,
        );
      },
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        return Column(
          children: [
            if (state.status.isUnavailable)
              _ConnectionBanner(status: state.status),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: state.status.isUnavailable,
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}

final class _ConnectionBanner extends StatelessWidget {
  const _ConnectionBanner({required this.status});

  final InternetConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final message = switch (status) {
      InternetConnectionStatus.checking => l10n.internetCheckingMessage,
      InternetConnectionStatus.offline => l10n.internetOfflineMessage,
      InternetConnectionStatus.serverUnavailable => l10n.errorServerMessage,
      InternetConnectionStatus.connectionFailed =>
        l10n.errorUnexpectedNetworkMessage,
      InternetConnectionStatus.online => '',
    };

    return Material(
      color: status.isUnavailable
          ? colorScheme.errorContainer
          : colorScheme.surfaceContainerHighest,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screen,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(switch (status) {
                InternetConnectionStatus.offline => Icons.wifi_off,
                InternetConnectionStatus.serverUnavailable =>
                  Icons.cloud_off_outlined,
                _ => Icons.wifi_find,
              }, size: 18),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
