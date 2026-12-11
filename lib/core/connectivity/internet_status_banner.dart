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

final class InternetStatusBanner extends StatefulWidget {
  const InternetStatusBanner({required this.child, super.key});

  final Widget child;

  @override
  State<InternetStatusBanner> createState() => _InternetStatusBannerState();
}

final class _InternetStatusBannerState extends State<InternetStatusBanner>
    with WidgetsBindingObserver {
  late bool _isForeground;
  late bool _hasBeenOnline;
  bool _hadForegroundOutage = false;

  @override
  void initState() {
    super.initState();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _isForeground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    _hasBeenOnline = context.read<InternetCubit>().state.isOnline;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (!_isForeground) _hadForegroundOutage = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _handleStatus(BuildContext context, InternetState state) {
    if (state.isOnline) {
      // Startup (including hot restart) can briefly report unavailable before
      // the first successful check. That first connection is not a recovery.
      final shouldNotify =
          _isForeground && _hasBeenOnline && _hadForegroundOutage;
      _hasBeenOnline = true;
      _hadForegroundOutage = false;
      if (!shouldNotify) return;

      // Background failures can recover during the resume check. Notify only
      // for an outage observed in this foreground session; recoveryTick still
      // drives page reloads independently.
      AppToast.show(
        context,
        AppLocalizations.of(context).internetReconnectedMessage,
      );
    } else if (_isForeground && _hasBeenOnline && state.status.isUnavailable) {
      _hadForegroundOutage = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InternetCubit, InternetState>(
      listener: _handleStatus,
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
                child: widget.child,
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
