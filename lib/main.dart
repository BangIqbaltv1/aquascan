import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/scan/presentation/pages/scan_page.dart';
import 'features/scan/presentation/cubit/scan_cubit.dart';
import 'features/scan/domain/usecases/predict_water_usecase.dart';
import 'features/scan/data/datasources/tflite_local_datasource.dart';
import 'features/scan/data/repositories/scan_repository_impl.dart';

import 'features/history/presentation/pages/history_page.dart';
import 'features/history/presentation/cubit/history_cubit.dart';
import 'features/history/domain/usecases/save_history_usecase.dart';
import 'features/history/domain/usecases/get_history_usecase.dart';
import 'features/history/data/datasources/database_helper.dart';
import 'features/history/data/repositories/history_repository_impl.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          lazy: false,
          create: (_) => ScanCubit(
            PredictWaterUsecase(ScanRepositoryImpl(TfliteLocalDataSource())),
            SaveHistoryUsecase(HistoryRepositoryImpl(DatabaseHelper())),
          )..initModel(),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => HistoryCubit(
            GetHistoryUsecase(HistoryRepositoryImpl(DatabaseHelper())),
          )..load(),
        ),
      ],
      child: MaterialApp(
        title: 'AquaScan',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.cyan,
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF0F8FF),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.cyan,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
        home: const MainScreen(),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _pages = const [ScanPage(), HistoryPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.cyan[800],
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }
}