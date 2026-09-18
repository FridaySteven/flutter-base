import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'internet_cubit.dart';
import 'internet_status.dart';

final class InternetRecoveryListener extends StatelessWidget {
  const InternetRecoveryListener({
    required this.onRecovered,
    required this.child,
    super.key,
  });

  final VoidCallback onRecovered;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<InternetCubit, InternetState>(
      listenWhen: (previous, current) {
        return current.recoveryTick > previous.recoveryTick;
      },
      listener: (_, _) => onRecovered(),
      child: child,
    );
  }
}
