import 'package:get_it/get_it.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/magic_slides_repository.dart';
import '../storage/session_manager.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  final sessionManager = SessionManager();
  await sessionManager.init();

  sl
    ..registerSingleton<SessionManager>(sessionManager)
    ..registerLazySingleton<AuthRepository>(() => AuthRepository())
    ..registerLazySingleton<MagicSlidesRepository>(
      () => MagicSlidesRepository(sessionManager: sl()),
    );
}
