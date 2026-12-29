import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/widgets/auth_gate.dart';
import 'features/lockers/data/datasources/locker_remote_data_source.dart';
import 'features/lockers/data/repositories/locker_repository_impl.dart';
import 'features/lockers/domain/repositories/locker_repository.dart';
import 'features/lockers/domain/usecases/book_locker.dart';
import 'features/lockers/domain/usecases/release_locker.dart';
import 'features/lockers/domain/usecases/watch_lockers.dart';
import 'features/lockers/presentation/cubit/locker_cubit.dart';
import 'features/lockers/presentation/pages/locker_list_page.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  runApp(
    MyApp(
      authRepository: AuthRepositoryImpl(
        dataSource: AuthRemoteDataSource(auth: auth),
      ),
      lockerRepository: LockerRepositoryImpl(
        dataSource: LockerRemoteDataSource(firestore: firestore, auth: auth),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final LockerRepository lockerRepository;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.lockerRepository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(repository: authRepository),
      child: MaterialApp(
        debugShowCheckedModeBanner: true,
        title: 'Campus Locker Booking',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            primary: Colors.blue,
            onPrimary: Colors.white,
          ),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            centerTitle: false,
          ),
          cardTheme: const CardThemeData(
            elevation: 0,
            color: Colors.white,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
              side: BorderSide(color: Colors.black12),
            ),
          ),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 48),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: Colors.blue),
          ),
        ),
        home: AuthGate(
          signedInPage: BlocProvider(
            create: (_) => LockerCubit(
              watchLockers: WatchLockers(repository: lockerRepository),
              bookLocker: BookLocker(repository: lockerRepository),
              releaseLocker: ReleaseLocker(repository: lockerRepository),
            ),
            child: const LockerListPage(),
          ),
        ),
      ),
    );
  }
}
