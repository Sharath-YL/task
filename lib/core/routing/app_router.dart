import 'package:flutter/material.dart';

import '../../presentation/views/auth/login_screen.dart';
import '../../presentation/views/auth/signup_screen.dart';
import '../../presentation/views/home/home_screen.dart';
import '../../presentation/views/pdf/pdf_preview_screen.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case LoginScreen.routeName:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case SignupScreen.routeName:
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case PdfPreviewScreen.routeName:
        final args = settings.arguments as PdfPreviewArgs;
        return MaterialPageRoute(builder: (_) => PdfPreviewScreen(args: args));
      case HomeScreen.routeName:
      default:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
    }
  }
}
