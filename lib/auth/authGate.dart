import 'package:supabase_flutter/supabase_flutter.dart';
import '/mainScreen.dart';
import '/login.dart';
import 'package:flutter/material.dart';

class authGate extends StatelessWidget {
  const authGate({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final session = snapshot.hasData ? snapshot.data!.session : null;
        if (session != null) {
          return mainScreen(); //user loged in
        } else {
          return const login(); //not loged in
        }
      },
    );
  }
}
