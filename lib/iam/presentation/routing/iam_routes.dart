import 'package:go_router/go_router.dart';
import 'package:cargasafe/iam/presentation/screens/login/login_screen.dart';
import 'package:cargasafe/iam/presentation/screens/register/register_screen.dart';
import 'package:cargasafe/iam/presentation/screens/password_recovery/password_recovery_screen.dart';
import 'package:cargasafe/iam/presentation/screens/otp_verification/otp_verification_screen.dart';
import 'package:cargasafe/iam/presentation/screens/new_password/new_password_screen.dart';

final List<RouteBase> iamRoutes = <RouteBase>[
  GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
  GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
  GoRoute(path: '/password-recovery', builder: (context, state) => const PasswordRecoveryScreen()),
  GoRoute(path: '/otp-verification', builder: (context, state) => const OtpVerificationScreen()),
  GoRoute(path: '/new-password', builder: (context, state) => const NewPasswordScreen()),
];
