// import 'package:flutter/material.dart';
// import 'package:unomiru/views/screens/auth_screen.dart';
// import 'package:unomiru/views/screens/home_screen.dart';
// import 'package:unomiru/views/screens/login_screen.dart';
// import 'package:unomiru/views/screens/signup_otp_screen.dart';
// import 'package:unomiru/views/screens/signup_screen.dart';
// import 'package:unomiru/views/screens/splash_screen.dart';
// import 'package:unomiru/views/screens/started_screen.dart';

// class CustomRoutes {
//   static const String splash = '/splash';
//   static const String started = '/started';
//   static const String auth = '/auth';
//   static const String signup = '/signup';
//   static const String signupOtp = '/signup-otp';
//   static const String login = '/login';
//   static const String home = '/home';

//   // static Map<String, WidgetBuilder> routes = {
//   //   splash: (context) => const SplashScreen(),
//   //   started: (context) => const StartedScreen(),
//   //   auth: (context) => const AuthScreen(),
//   //   login: (context) => const LoginScreen(),
//   //   signup: (context) => const SignUpScreen(),
//   //   signupOtp: (context) => const SignUpOTPScreen(),
//   //   home: (context) => const HomeScreen(),
//   // };

//   static Route generateRoute(RouteSettings settings) {
//     switch (settings.name) {
//       case splash:
//         return MaterialPageRoute(builder: (context) => const SplashScreen());
//       case started:
//         return MaterialPageRoute(builder: (context) => const StartedScreen());
//       case auth:
//         return MaterialPageRoute(builder: (context) => const AuthScreen());
//       case login:
//         return MaterialPageRoute(builder: (context) => const LoginScreen());
//       case signup:
//         return MaterialPageRoute(builder: (context) => const SignUpScreen());
//       case signupOtp:
//         return MaterialPageRoute(builder: (context) =>  SignUpOTPScreen(
//           username: settings.arguments['username'],
//           otpPlatform: settings.arguments['otpPlatform'],
//           phone: settings.arguments['phone'],
//           email: settings.arguments['email'],
//         ));
//       case home:
//         return MaterialPageRoute(builder: (context) => const HomeScreen());
//       default:
//         return MaterialPageRoute(builder: (context) => const SplashScreen());
//     }
//   }






// }
