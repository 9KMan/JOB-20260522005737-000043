import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../network/api_client.dart';
import '../network/socket_client.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/discovery/data/expert_repository.dart';
import '../../features/call/data/webrtc/webrtc_service.dart';
import '../../features/wallet/data/wallet_repository.dart';
import '../../features/reviews/data/review_repository.dart';
import '../../features/notifications/data/notification_repository.dart';
import '../../features/auth/bloc/auth_bloc.dart';
import '../../features/discovery/bloc/expert_bloc.dart';
import '../../features/call/bloc/call_bloc.dart';
import '../../features/wallet/bloc/wallet_bloc.dart';
import '../../features/reviews/bloc/review_bloc.dart';
import '../../features/notifications/bloc/notification_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Core
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ),
  );

  getIt.registerLazySingleton<Dio>(() {
    final dio = Dio(BaseOptions(
      baseUrl: 'https://api.sama-audio.social',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
    return dio;
  });

  // Network
  getIt.registerLazySingleton<ApiClient>(() => ApiClient(getIt<Dio>()));
  getIt.registerLazySingleton<SocketClient>(() => SocketClient());

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(
      apiClient: getIt<ApiClient>(),
      secureStorage: getIt<FlutterSecureStorage>(),
    ),
  );
  getIt.registerLazySingleton<ExpertRepository>(
    () => ExpertRepository(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<WalletRepository>(
    () => WalletRepository(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<ReviewRepository>(
    () => ReviewRepository(apiClient: getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<NotificationRepository>(
    () => NotificationRepository(apiClient: getIt<ApiClient>()),
  );

  // WebRTC Service
  getIt.registerLazySingleton<WebRTCService>(() => WebRTCService());

  // BLoCs
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(authRepository: getIt<AuthRepository>()),
  );
  getIt.registerFactory<ExpertBloc>(
    () => ExpertBloc(expertRepository: getIt<ExpertRepository>()),
  );
  getIt.registerFactory<CallBloc>(
    () => CallBloc(
      webrtcService: getIt<WebRTCService>(),
      socketClient: getIt<SocketClient>(),
    ),
  );
  getIt.registerFactory<WalletBloc>(
    () => WalletBloc(walletRepository: getIt<WalletRepository>()),
  );
  getIt.registerFactory<ReviewBloc>(
    () => ReviewBloc(reviewRepository: getIt<ReviewRepository>()),
  );
  getIt.registerFactory<NotificationBloc>(
    () => NotificationBloc(notificationRepository: getIt<NotificationRepository>()),
  );
}