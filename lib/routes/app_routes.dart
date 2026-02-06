import '../exports/export.dart';

class AppRoutes {
  static const String signup = 'signup';
  static const String login = 'login';
  static const String home = 'home';
  static const String contact = 'contact';
  static const String chat = 'chat';
  static const String profile = 'profile'; // ✅ NEW

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case signup:
        return MaterialPageRoute(builder: (context) => const SignupScreen());

      case login:
        return MaterialPageRoute(builder: (context) => const LoginScreen());

      case home:
        return MaterialPageRoute(builder: (context) => const HomeScreen());

      case contact:
        return MaterialPageRoute(builder: (context) => const ContactScreen());

      case profile: // ✅ PROFILE ROUTE
        final args = settings.arguments;
        if (args is UserModel) {
          return MaterialPageRoute(
            builder: (context) => const ProfileScreen(),
            settings: RouteSettings(arguments: args),
          );
        }
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('No user provided for profile')),
          ),
        );

      case chat:
        final args = settings.arguments;
        if (args is UserModel) {
          return MaterialPageRoute(
            builder: (context) => ChatScreen(receiver: args),
          );
        }
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('No user provided for chat')),
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
