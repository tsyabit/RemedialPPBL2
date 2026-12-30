import 'package:flutter/material.dart';

import 'pages/auth_page.dart';
import 'pages/dashboard_page.dart';
import 'services/local_store.dart';
import 'state/jobfinder_state.dart';
import 'widgets/feedback.dart';

void main() => runApp(const JobFinder());

class JobFinder extends StatefulWidget {
  const JobFinder({super.key});

  @override
  State<JobFinder> createState() => _JobFinderState();
}

class _JobFinderState extends State<JobFinder> {
  final state = JobFinderState(LocalStore());
  final messenger = GlobalKey<ScaffoldMessengerState>();
  final navigation = GlobalKey<NavigatorState>();
  Object? startupError;
  bool hadSession = false;

  @override
  void initState() {
    super.initState();
    state.addListener(sessionChanged);
    initialize();
  }

  Future<void> initialize() async {
    try {
      await state.initialize();
    } catch (error) {
      if (mounted) setState(() => startupError = error);
    }
  }

  void sessionChanged() {
    final expired = hadSession && state.user == null;
    hadSession = state.user != null;
    final notice = state.notice;
    state.notice = null;
    if (expired || notice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (expired)
          navigation.currentState?.popUntil((route) => route.isFirst);
        if (notice != null && messenger.currentContext != null) {
          message(messenger.currentContext!, notice, error: true);
        }
      });
    }
  }

  @override
  void dispose() {
    state.removeListener(sessionChanged);
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => MaterialApp(
      title: 'JobFinder',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigation,
      scaffoldMessengerKey: messenger,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF00665F),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF00665F),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
      home: !state.ready
          ? Scaffold(
              body: Center(
                child: startupError == null
                    ? const CircularProgressIndicator()
                    : FilledButton(
                        onPressed: () {
                          setState(() => startupError = null);
                          initialize();
                        },
                        child: const Text(
                          'Penyimpanan gagal dibuka. Coba Lagi',
                        ),
                      ),
              ),
            )
          : state.user == null
          ? AuthPage(state)
          : DashboardPage(state),
    ),
  );
}
