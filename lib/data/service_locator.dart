import 'package:campus_pulse/data/network/base_api_service.dart';
import 'package:campus_pulse/data/network/network_services_api.dart';
import 'package:campus_pulse/data/repository/auth_repository.dart';
import 'package:campus_pulse/data/repository/campus_repository.dart';
import 'package:campus_pulse/data/repository/event_repository.dart';
import 'package:campus_pulse/data/repository/user_repository.dart';
import 'package:campus_pulse/data/service/firebase_service.dart';
import 'package:campus_pulse/data/storage/token_storage.dart';
import 'package:get_it/get_it.dart';

final GetIt getIt = GetIt.instance;

/// Registers the data layer. Call once from main(), before runApp.
Future<void> setupServiceLocator() async {
  final tokens = TokenStorage();
  await tokens.load();
  final api = NetworkServicesApi(tokens: tokens);

  getIt
    ..registerSingleton<FirebaseService>(FirebaseService())
    ..registerSingleton<TokenStorage>(tokens)
    ..registerSingleton<NetworkServicesApi>(api)
    ..registerSingleton<BaseApiService>(api)
    ..registerSingleton<AuthRepository>(AuthRepository(api, tokens))
    ..registerSingleton<UserRepository>(UserRepository(api))
    ..registerSingleton<EventRepository>(EventRepository(api))
    ..registerSingleton<CampusRepository>(CampusRepository(api));
}
