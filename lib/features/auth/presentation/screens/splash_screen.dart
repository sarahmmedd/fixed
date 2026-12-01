import 'package:flutter/material.dart';
import 'package:pick_me/features/auth/services/jwt_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final authService = AuthService();
  final JwtService _jwtService = JwtService();


  @override
  void initState() {
    super.initState();
    checkUser();
  }



  Future<void> checkUser() async {
    try {
      final isLoggedIn =
      await authService.checkRememberMe();

      if (!mounted) return;

      if (!isLoggedIn) {
        await _jwtService.removeToken();

        if (!mounted) return;

        Navigator.pushReplacementNamed(
          context,
          '/login',
        );

        return;
      }

      final user =
          Supabase.instance.client.auth.currentUser;

      if (user == null) {
        await _jwtService.removeToken();

        if (!mounted) return;

        Navigator.pushReplacementNamed(
          context,
          '/login',
        );

        return;
      }

      final payload = await _jwtService.verifyToken();

      if (payload == null) {
        await authService.logout();

        if (!mounted) return;

        Navigator.pushReplacementNamed(
          context,
          '/login',
        );

        return;
      }

      if (payload['user_id'] != user.id) {
        await authService.logout();
        await _jwtService.removeToken();

        if (!mounted) return;

        Navigator.pushReplacementNamed(
          context,
          '/login',
        );

        return;
      }

      final role = payload['role'];


      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        role == 'admin' ? '/admin_main' : '/home',
      );

    } catch (e) {
      await authService.logout();
      await _jwtService.removeToken();

      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        '/login',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Image.asset("assets/images/pickme_logo.png")],
          ),
        ],
      ),
    );
  }
}
