import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


import 'forgot_password.dart';
import '../services/auth.dart';
import 'rootscreen.dart';

class AuthScreen extends StatefulWidget {
  final bool showSignUp; // 🔹 new flag to show Sign Up
  const AuthScreen({super.key, this.showSignUp = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  final _formKey = GlobalKey<FormState>();

  // 🔹 LOGIN controllers
  final TextEditingController loginEmailController = TextEditingController();
  final TextEditingController loginPasswordController = TextEditingController();

  // 🔹 SIGN UP controllers
  final TextEditingController signUpNameController = TextEditingController();
  final TextEditingController signUpEmailController = TextEditingController();
  final TextEditingController signUpPasswordController = TextEditingController();

  late bool _isLoginPasswordVisible;
  late bool _isSignUpPasswordVisible;

  @override
  void initState() {
    super.initState();
    _isLoginPasswordVisible = false;
    _isSignUpPasswordVisible = false;

    // 🔹 Set tab based on passed flag
    isLogin = !widget.showSignUp;
  }

  /// 🔹 LOGIN
  Future<void> login() async {
    try {
      String input = loginEmailController.text.trim();
      String emailToUse = input;

      if (!input.contains('@')) {
        QuerySnapshot userSnap = await FirebaseFirestore.instance
            .collection('users')
            .where('name', isEqualTo: input)
            .limit(1)
            .get();

        if (userSnap.docs.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.orangeAccent,
              content: Text("No user found with that name", style: TextStyle(fontSize: 18)),
            ),
          );
          return;
        }

        emailToUse = userSnap.docs.first['email'];
      }

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailToUse,
        password: loginPasswordController.text.trim(),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const RootScreen(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = "Login failed";
      if (e.code == 'user-not-found') message = "No user found for that email";
      else if (e.code == 'wrong-password') message = "Wrong password provided";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.orangeAccent,
          content: Text(message, style: const TextStyle(fontSize: 18)),
        ),
      );
    }
  }

  /// 🔹 REGISTER
  Future<void> register() async {
    try {
      UserCredential cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: signUpEmailController.text.trim(),
        password: signUpPasswordController.text.trim(),
      );

      await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'name': signUpNameController.text.trim(),
        'email': signUpEmailController.text.trim(),
        'photoURL': '',
        'provider': 'email',
        'points': 0,
        'progress': [],
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Switch to login
      setState(() => isLogin = true);

      // Clear SIGN UP fields
      signUpNameController.clear();
      signUpEmailController.clear();
      signUpPasswordController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Registered Successfully. Please login.", style: TextStyle(fontSize: 18)),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = "Registration failed";
      if (e.code == 'weak-password') message = "Password is too weak";
      else if (e.code == 'email-already-in-use') message = "Email already exists";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.orangeAccent,
          content: Text(message, style: const TextStyle(fontSize: 18)),
        ),
      );
    }
  }

  /// 🔹 GUEST LOGIN
  void guestLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const RootScreen(isGuest: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 40),
        child: Column(
          children: [
            // Logo & App Name
            Column(
              children: [
                Image.asset("assets/cockatoo.png", height: 100),
                const SizedBox(height: 15),
                const Text(
                  "WELCOME TO ALERIA X",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF006400)),
                ),
                const SizedBox(height: 8),
                Text(
                  isLogin ? "Log In" : "Create Your Account",
                  style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Card Form
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              elevation: 12,
              shadowColor: Colors.green[400]?.withOpacity(0.4),
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  children: [
                    // Login / Sign Up Toggle
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => isLogin = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isLogin ? const Color(0xFF006400) : Colors.grey[200],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Text("Login",
                                    style: TextStyle(
                                        fontSize: 18,
                                        color: isLogin ? Colors.white : Colors.grey,
                                        fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => isLogin = false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: !isLogin ? const Color(0xFF006400) : Colors.grey[200],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Center(
                                child: Text("Sign Up",
                                    style: TextStyle(
                                        fontSize: 18,
                                        color: !isLogin ? Colors.white : Colors.grey,
                                        fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // Form Fields
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          if (!isLogin)
                            TextFormField(
                              controller: signUpNameController,
                              decoration: InputDecoration(
                                hintText: "Name",
                                prefixIcon: const Icon(Icons.person),
                                filled: true,
                                fillColor: Colors.grey[100],
                                contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                              ),
                              validator: (v) => v!.isEmpty ? "Enter your name" : null,
                            ),
                          if (!isLogin) const SizedBox(height: 15),
                          TextFormField(
                            controller: isLogin ? loginEmailController : signUpEmailController,
                            decoration: InputDecoration(
                              hintText: isLogin ? "Email or Name" : "Email",
                              prefixIcon: const Icon(Icons.email),
                              filled: true,
                              fillColor: Colors.grey[100],
                              contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                            ),
                            validator: (v) => v!.isEmpty ? "Enter ${isLogin ? 'email or name' : 'email'}" : null,
                          ),
                          const SizedBox(height: 15),
                          TextFormField(
                            controller: isLogin ? loginPasswordController : signUpPasswordController,
                            obscureText: isLogin ? !_isLoginPasswordVisible : !_isSignUpPasswordVisible,
                            decoration: InputDecoration(
                              hintText: "Password",
                              prefixIcon: const Icon(Icons.lock),
                              filled: true,
                              fillColor: Colors.grey[100],
                              contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  isLogin
                                      ? (_isLoginPasswordVisible ? Icons.visibility : Icons.visibility_off)
                                      : (_isSignUpPasswordVisible ? Icons.visibility : Icons.visibility_off),
                                  color: Colors.grey,
                                ),
                                onPressed: () {
                                  if (!mounted) return;
                                  setState(() {
                                    if (isLogin) _isLoginPasswordVisible = !_isLoginPasswordVisible;
                                    else _isSignUpPasswordVisible = !_isSignUpPasswordVisible;
                                  });
                                },
                              ),
                            ),
                            validator: (v) => v!.isEmpty ? "Enter password" : null,
                          ),

                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  isLogin ? login() : register();
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF006400),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              ),
                              child: Text(isLogin ? "Sign In" : "Sign Up", style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (isLogin)
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPassword()));
                },
                child: const Text("Forgot Password?", style: TextStyle(fontSize: 16, color: Colors.grey)),
              ),

            const SizedBox(height: 20),

            // ───────── OR LOG IN AS ─────────
            Row(
              children: [
                Expanded(child: Divider(color: Colors.green[300], thickness: 1)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text("Or log in as", style: TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.w500)),
                ),
                Expanded(child: Divider(color: Colors.green[300], thickness: 1)),
              ],
            ),

            const SizedBox(height: 20),

            // Google login
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => AuthMethods().signInWithGoogle(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 3))],
                    ),
                    child: Row(
                      children: [
                        Image.asset("assets/OIP.jpg", height: 25),
                        const SizedBox(width: 10),
                        const Text("Google", style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Guest login
            TextButton(
              onPressed: guestLogin,
              child: const Text("Continue as Guest", style: TextStyle(fontSize: 16, color: Color(0xFF006400), fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
