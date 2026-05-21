import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/themes/app_theme.dart';
import 'data/datasources/gold_local_data_source.dart';
import 'data/datasources/gold_remote_data_source.dart';
import 'data/repositories/gold_repository_impl.dart';
import 'domain/repositories/gold_repository.dart';
import 'presentation/blocs/gold_calculator/gold_calculator_bloc.dart';
import 'presentation/screens/gold_calculator_screen.dart';

void main() async {
  // Ensure widget binding is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  final sharedPrefs = await SharedPreferences.getInstance();

  // DI
  final GoldLocalDataSource localDataSource = GoldLocalDataSourceImpl(
    sharedPreferences: sharedPrefs,
  );
  
  // Easy way to enable network simulation
  final GoldRemoteDataSource remoteDataSource = GoldRemoteDataSourceImpl(
    simulateRandomErrors: true,
  );
  
  final GoldRepository goldRepository = GoldRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );

  runApp(
    MyApp(goldRepository: goldRepository),
  );
}

class MyApp extends StatefulWidget {
  final GoldRepository goldRepository;

  const MyApp({super.key, required this.goldRepository});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Toggle reactive light/dark theme mode without boilerplates
  final ValueNotifier<ThemeMode> _themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);

  @override
  void dispose() {
    _themeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<GoldRepository>.value(value: widget.goldRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<GoldCalculatorBloc>(
            create: (context) => GoldCalculatorBloc(
              repository: context.read<GoldRepository>(),
            ),
          ),
        ],
        child: ValueListenableBuilder<ThemeMode>(
          valueListenable: _themeNotifier,
          builder: (context, currentThemeMode, child) {
            return MaterialApp(
              title: 'Gold Price Calculator',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: currentThemeMode,
              home: GoldCalculatorScreen(themeNotifier: _themeNotifier),
            );
          },
        ),
      ),
    );
  }
}
