import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/token_service.dart';
import 'home_screen.dart';
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  String email = '';
  String password = '';
  bool isLoading = false;

 

void handleLogin() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    isLoading = true;
  });

  try {
    print("STEP 1: Button clicked");

    final response = await AuthService.login(email, password);

    print("FULL RESPONSE: $response");
    print("STEP 2: API returned");

    setState(() {
      isLoading = false;
    });

    final success = response["success"];
    final data = response["data"];

    print("SUCCESS VALUE: $success");
    print("TOKEN VALUE IS: ${data?["token"]}");

    if (success == true && data != null && data["token"] != null) {

      final token = data["token"];
      final userData = data["userData"];

      print("TOKEN RECEIVED: $token");
      print("USER DATA: $userData");

      // ✅ SAVE DATA PROPERLY
      await TokenService.setToken(token);

      if (userData != null) {
        await TokenService.setUserId(userData["id"]);
        await TokenService.setClientId(userData["client"]?["id"]);
      }

      print("DATA SAVED SUCCESSFULLY");

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(),
        ),
      );

    } else {
      print("LOGIN FAILED");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response["message"] ??
            response["error"] ??
            "Login failed",
          ),
          backgroundColor: Colors.red,
        ),
      );
    }

  } catch (e) {
    print("ERROR: $e");

    setState(() {
      isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Server error. Try again."),
        backgroundColor: Colors.red,
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                SizedBox(height: 40),

                Text(
                  "Welcome Back 👋",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  "Login to continue",
                  style: TextStyle(color: Colors.grey),
                ),

                SizedBox(height: 40),

                // Email Field
                TextFormField(
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => email = value,
                  validator: (value) =>
                      value!.isEmpty ? "Enter email" : null,
                ),

                SizedBox(height: 20),

                // Password Field
                TextFormField(
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => password = value,
                  validator: (value) =>
                      value!.isEmpty ? "Enter password" : null,
                ),

                SizedBox(height: 30),

                // Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : handleLogin,
                    child: isLoading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text("Login"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}