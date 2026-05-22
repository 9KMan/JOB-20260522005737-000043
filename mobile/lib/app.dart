import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/discovery/bloc/expert_bloc.dart';
import 'features/call/bloc/call_bloc.dart';
import 'features/wallet/bloc/wallet_bloc.dart';
import 'features/reviews/bloc/review_bloc.dart';
import 'features/notifications/bloc/notification_bloc.dart';

class SamaAudioApp extends StatelessWidget {
  const SamaAudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => getIt<AuthBloc>()..add(const CheckAuthStatusEvent()),
        ),
        BlocProvider<ExpertBloc>(
          create: (_) => getIt<ExpertBloc>(),
        ),
        BlocProvider<CallBloc>(
          create: (_) => getIt<CallBloc>(),
        ),
        BlocProvider<WalletBloc>(
          create: (_) => getIt<WalletBloc>(),
        ),
        BlocProvider<ReviewBloc>(
          create: (_) => getIt<ReviewBloc>(),
        ),
        BlocProvider<NotificationBloc>(
          create: (_) => getIt<NotificationBloc>(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Sama Audio',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}