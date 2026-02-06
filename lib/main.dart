import 'exports/export.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final authCtrl = AuthController(); // AuthController instance

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // 🔹 App start → user online
    authCtrl.setOnline();
  }

  @override
  void dispose() {
    // 🔹 App close → user offline
    authCtrl.setOffline();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 🔹 Detect foreground/background
    if (state == AppLifecycleState.resumed) {
      authCtrl.setOnline(); // App foreground → online
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      authCtrl.setOffline(); // App background → offline
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chats App',
      home: AuthWrapper(),
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
