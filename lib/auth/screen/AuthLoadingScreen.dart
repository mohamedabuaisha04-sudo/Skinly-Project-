import 'package:flutter/material.dart';

import '../../core/resources/RoutesManager.dart';
import '../services/auth_repository.dart';

class AuthLoadingScreen extends StatefulWidget {
  const AuthLoadingScreen({super.key});

  @override
  State<AuthLoadingScreen> createState() => _AuthLoadingScreenState();
}

class _AuthLoadingScreenState extends State<AuthLoadingScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final user = await AuthRepository.instance.tryAutoLogin();
    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      user == null ? RoutesManager.OnboardingScreen : RoutesManager.HomeScreen,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
