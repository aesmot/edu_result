import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constant/app_colors.dart';
import 'features/authentication/presentation/screens/auth_gate_screen.dart';




void main() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Supabase.initialize(
      url: 'https://mkjmvjdhjqzfuvrdciuu.supabase.co',
      publishableKey: 'sb_publishable_MiZaw9UKS72MtW90pYykqg_DeHxAE0Y',
    );
    runApp(
      const ProviderScope(
        child: MyApp(),
      ),
    );
}


class MyApp extends StatelessWidget {

  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      //title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: .fromSeed(seedColor: Colors.deepPurple),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: AppColors.primaryGradientStart,
            contentTextStyle: TextStyle(color: Colors.white),
          ),
        ),
        home: const AuthGateScreen()
    );
  }
}
