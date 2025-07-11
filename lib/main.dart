import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_bloc.dart';
import 'package:leaf_em/bloc/chat/chat_event.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:leaf_em/screens/splash.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';
import 'package:leaf_em/services/socket_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:leaf_em/firebase_options.dart';
import 'package:leaf_em/services/push_notification_service.dart';
import 'package:leaf_em/bloc/appointment_stats_cubit.dart';
import 'package:leaf_em/bloc/notification/notification_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Load persisted authentication data first so that an access token (if
  // previously saved) is available before we try to upload the FCM token.
  await AuthStorage().loadFromStorage();

  // Setup Firebase Cloud Messaging (permissions, handlers, etc.)
  // This now runs AFTER the token has been restored, ensuring that the
  // initial registration call to the backend is authenticated.
  await PushNotificationService.initialize();

  // Establish a Socket.IO connection for authenticated users as early as
  // possible in the app life-cycle.
  SocketService().connect();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<UserTypeBloc>(create: (_) => UserTypeBloc()),
        BlocProvider<UserBloc>(create: (context) => UserBloc()),
        BlocProvider<ChatBloc>(create: (context) => ChatBloc()),
        BlocProvider<SetupProgressCubit>(create: (_) => SetupProgressCubit()),
        BlocProvider<AppointmentStatsCubit>(
          create: (_) => AppointmentStatsCubit(),
        ),
        BlocProvider<NotificationBloc>(create: (_) => NotificationBloc()),
      ],
      child: ChangeNotifierProvider(
        create: (_) => PaymentCardProvider(),
        child: MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            datePickerTheme: DatePickerThemeData(
              cancelButtonStyle: ButtonStyle(
                foregroundColor: MaterialStateProperty.all(AppColors.darkGreen),
              ),
              confirmButtonStyle: ButtonStyle(
                foregroundColor: MaterialStateProperty.all(AppColors.darkGreen),
              ),
              backgroundColor: AppColors.cream,
              yearStyle: TextStyle(color: AppColors.darkGreen),
              dayStyle: TextStyle(color: AppColors.darkGreen),
              inputDecorationTheme: InputDecorationTheme(
                labelStyle: TextStyle(color: AppColors.darkGreen),
                hintStyle: TextStyle(color: AppColors.darkGreen),
              ),
            ),
            snackBarTheme: SnackBarThemeData(
              // backgroundColor: AppColors.coral,
              behavior: SnackBarBehavior.floating,
              contentTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'Outfit',
              ),
              actionTextColor: AppColors.cream,
            ),
            visualDensity: VisualDensity.adaptivePlatformDensity,
            primarySwatch: Colors.grey,
            scaffoldBackgroundColor: AppColors.cream,
            fontFamily: 'Unbounded',
            textSelectionTheme: TextSelectionThemeData(
              cursorColor: AppColors.mediumGreen,
              selectionColor: AppColors.mediumGreen,
              selectionHandleColor: AppColors.mediumGreen,
            ),
          ),
          home: SplashScreen(),
        ),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PaymentCardProvider(),
      child: BlocProvider<UserTypeBloc>(
        create: (_) => UserTypeBloc(),
        child: BlocProvider(
          create: (context) => UserBloc(),
          child: MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              datePickerTheme: DatePickerThemeData(
                cancelButtonStyle: ButtonStyle(
                  foregroundColor: MaterialStateProperty.all(
                    AppColors.darkGreen,
                  ),
                ),
                confirmButtonStyle: ButtonStyle(
                  foregroundColor: MaterialStateProperty.all(
                    AppColors.darkGreen,
                  ),
                ),
                backgroundColor: AppColors.cream,
                yearStyle: TextStyle(color: AppColors.darkGreen),
                dayStyle: TextStyle(color: AppColors.darkGreen),
                inputDecorationTheme: InputDecorationTheme(
                  labelStyle: TextStyle(color: AppColors.darkGreen),
                  hintStyle: TextStyle(color: AppColors.darkGreen),
                ),
              ),
              snackBarTheme: SnackBarThemeData(
                // backgroundColor: AppColors.coral,
                behavior: SnackBarBehavior.floating,
                contentTextStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontFamily: 'Outfit',
                ),
                actionTextColor: AppColors.cream,
              ),
              visualDensity: VisualDensity.adaptivePlatformDensity,
              primarySwatch: Colors.grey,
              scaffoldBackgroundColor: AppColors.cream,
              fontFamily: 'Unbounded',
              textSelectionTheme: TextSelectionThemeData(
                cursorColor: AppColors.mediumGreen,
                selectionColor: AppColors.mediumGreen,
                selectionHandleColor: AppColors.mediumGreen,
              ),
            ),
            home: SplashScreen(),
          ),
        ),
      ),
    );
  }
}
