import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/parent-pages/payment/payment-card.dart';
import 'package:leaf_em/screens/splash.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:leaf_em/bloc/user_type_bloc.dart';
import 'package:leaf_em/bloc/setup_progress_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthStorage().loadFromStorage();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<UserTypeBloc>(create: (_) => UserTypeBloc()),
        BlocProvider<UserBloc>(create: (context) => UserBloc()),
        BlocProvider<SetupProgressCubit>(create: (_) => SetupProgressCubit()),
      ],
      child: ChangeNotifierProvider(
        create: (_) => PaymentCardProvider(),
        child: MaterialApp(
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
