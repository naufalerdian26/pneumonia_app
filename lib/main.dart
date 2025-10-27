import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pneumonia_project/custom/theme_provider.dart';
import 'package:pneumonia_project/viewmodels/homeviewmodel/home_viewmodel.dart';
import 'package:pneumonia_project/viewmodels/loginviewmodel/login_viewmodel.dart';
import 'package:pneumonia_project/viewmodels/patientviewmodel/history_viewmodel.dart';
import 'package:pneumonia_project/viewmodels/patientviewmodel/patients_viewmodel.dart';
import 'package:pneumonia_project/viewmodels/patientviewmodel/predicition_viewmodel.dart';
import 'package:pneumonia_project/viewmodels/profileviewmodel/profile_viewmodel.dart';
import 'package:pneumonia_project/views/home/home.dart';
import 'package:pneumonia_project/views/login/login.dart';
import 'package:pneumonia_project/views/navigation/bottom_navigation.dart';
import 'package:pneumonia_project/views/patients/history.dart';
import 'package:pneumonia_project/views/patients/patient.dart';
import 'package:pneumonia_project/views/profile/profile.dart';
import 'package:pneumonia_project/views/users/member.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: "api.env");
  debugPrint('Loaded API_BASE_URL: ${dotenv.env['API_BASE_URL']}');
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  Future<bool> checkLogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('uid');
      final role = prefs.getString('role');
      debugPrint("UID : $uid");
      debugPrint("role : $role");
      return uid != null;
    } catch (e) {
      debugPrint("Error saat cek login: $e");
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginViewmodel()),
        ChangeNotifierProvider(create: (_) => HomeViewmodel()),
        ChangeNotifierProvider(create: (_) => ProfileViewmodel()),
        ChangeNotifierProvider(create: (_) => HistoryViewModel()),
        ChangeNotifierProvider(create: (_) => PatientsViewmodel()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => PredictionViewmodel()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(1080, 2400),
        builder: (context, child) {
          final themeProvider = Provider.of<ThemeProvider>(context);

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: Colors.white,
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.dark,
              ),
              scaffoldBackgroundColor: Colors.black,
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
            ),
            themeMode: themeProvider.isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,

            home: FutureBuilder<bool>(
              future: checkLogin(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                } else {
                  if (snapshot.hasData && snapshot.data == true) {
                    debugPrint("Ada session");
                    return const BottomNavigation();
                  } else {
                    debugPrint("Tidak ada session");
                    return const Login();
                  }
                }
              },
            ),

            routes: {
              '/login': (context) => const Login(),
              '/home': (context) => const Home(),
              '/users': (context) => const Member(),
              '/patient': (context) => const Patient(),
              '/history': (context) => const History(),
              '/profile': (context) => const Profile(),
              '/bottomNavigation': (context) => const BottomNavigation(),
            },
          );
        },
      ),
    );
  }
}
