import 'package:get_it/get_it.dart';
import 'package:windenergy/features/data/services/db_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:windenergy/features/data/services/supabase/supabase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:windenergy/features/data/services/firebase/firebase_service.dart';
import 'package:windenergy/features/domain/repositories/authentication_repository.dart';
import 'package:windenergy/features/data/repositories/authentication_repository_impl.dart';
import 'package:windenergy/features/domain/repositories/profile_repository.dart';
import 'package:windenergy/features/data/repositories/profile_repository_impl.dart';
import 'package:windenergy/features/domain/repositories/turbine_repository.dart';
import 'package:windenergy/features/data/repositories/turbine_repository_impl.dart';
 
final getIt = GetIt.instance;
 
enum BackendType { supabase, firebase }
 
void setupServiceLocator({BackendType backend = BackendType.supabase}) {
  if (backend == BackendType.supabase) {
    getIt.registerLazySingleton<DbService>(
      () => SupabaseService(supabaseClient: Supabase.instance.client),
    );
  } else {
    getIt.registerLazySingleton<DbService>(
      () => FirebaseService(
        auth: FirebaseAuth.instance,
        firestore: FirebaseFirestore.instance,
      ),
    );
  }
 
  getIt.registerLazySingleton<AuthenticationRepository>(
    () => AuthenticationRepositoryImpl(dbService: getIt<DbService>()),
  );
 
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(dbService: getIt<DbService>()),
  );
 
  getIt.registerLazySingleton<TurbineRepository>(
    () => TurbineRepositoryImpl(dbService: getIt<DbService>()),
  );
}