import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth_screen.dart';
import 'screens/main_layout.dart';
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://gyikinajtfembyogkggq.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd5aWtpbmFqdGZlbWJ5b2drZ2dxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzgxNTQ1MTYsImV4cCI6MjA5MzczMDUxNn0.FnoGv8umzHAN9CMlqKgoZZH309PYEdNNl7pvyZ15P38',
  );

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => SupabaseService()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final session = supabase.auth.currentSession;
    
    return MaterialApp(
      title: 'Football Prediction',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.greenAccent,
        scaffoldBackgroundColor: const Color(0xFF1E1E2C),
      ),
      home: session != null ? MainLayout() : AuthScreen(),
    );
  }
}
