import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'data/repositories/product_repository.dart';
import 'logic/cubits/auth_cubit.dart';
import 'logic/cubits/products_cubit.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
  
  runApp(const SouqCornerApp());
}

class SouqCornerApp extends StatelessWidget {
  const SouqCornerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final productRepository = ProductRepository();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => ProductsCubit(productRepository)),
      ],
      child: MaterialApp(
        title: 'Souq Corner',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF006D5B),
            primary: const Color(0xFF006D5B),
          ),
          textTheme: GoogleFonts.poppinsTextTheme(),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
          ),
        ),
        // تم التعديل هنا لإزالة شاشة التحميل الكاملة (البيضاء)
        home: BlocBuilder<AuthCubit, AuthState>(
          buildWhen: (previous, current) => current is! AuthLoading, // لا تقم بإعادة بناء الشاشة كاملة عند التحميل
          builder: (context, state) {
            if (state is Authenticated) {
              return const MainScreen();
            } else {
              // يعرض شاشة الدخول في كل الحالات الأخرى (Initial, Unauthenticated, Error)
              // التحميل سيظهر فقط بداخل الأزرار في شاشة الدخول أو التسجيل
              return const LoginScreen();
            }
          },
        ),
      ),
    );
  }
}
