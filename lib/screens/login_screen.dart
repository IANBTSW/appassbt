import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  String error = "";
  bool loading = false;

  void handleLogin() async {
  setState(() {
    loading = true;
    error = "";
  });

  final email = emailController.text.trim(); // ✅ AGGIUNGI QUESTO

  final result = await AuthService.login(email);

  setState(() {
    loading = false;
  });

  if (result == "OK") {
    await AuthService.saveSession(email); // ✅ ORA FUNZIONA

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen()),
    );
  } else {
    setState(() {
      error = result;
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: "Email"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : handleLogin,
              child: loading
                  ? CircularProgressIndicator()
                  : Text("Accedi"),
            ),
            SizedBox(height: 20),
            Text(error, style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}