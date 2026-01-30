import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'forgot_password.dart';
import '../services/auth.dart';
import 'rootscreen.dart';

class AuthScreen extends StatefulWidget {
  final bool showSignUp;
  const AuthScreen({super.key, this.showSignUp = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool isLoading = false; // 🔹 Track loading state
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
    isLogin = !widget.showSignUp;
  }

  // 🔹 FIX: Dispose controllers to prevent memory leaks
  @override
  void dispose() {
    loginEmailController.dispose();
    loginPasswordController.dispose();
    signUpNameController.dispose();
    signUpEmailController.dispose();
    signUpPasswordController.dispose();
    super.dispose();
  }

  Future<bool> hasInternetConnection() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  /// 🔹 LOGIN LOGIC
  Future<void> login() async {
    if (!await hasInternetConnection()) {
      _showSnackBar("No internet connection", Colors.red);
      return;
    }

    setState(() => isLoading = true);

    try {
      String input = loginEmailController.text.trim();
      String emailToUse = input;

      // Handle login by Name
      if (!input.contains('@')) {
        QuerySnapshot userSnap = await FirebaseFirestore.instance
            .collection('users')
            .where('name', isEqualTo: input)
            .limit(1)
            .get();

        if (userSnap.docs.isEmpty) {
          _showSnackBar("No user found with that name", Colors.orangeAccent);
          setState(() => isLoading = false);
          return;
        }
        emailToUse = userSnap.docs.first['email'];
      }

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailToUse,
        password: loginPasswordController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RootScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String message = "Login failed";
      if (e.code == 'user-not-found') message = "No user found for that email";
      else if (e.code == 'wrong-password') message = "Wrong password provided";
      _showSnackBar(message, Colors.orangeAccent);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  /// 🔹 REGISTER LOGIC (With Unique Name Check)
  Future<void> register() async {
    if (!await hasInternetConnection()) {
      _showSnackBar("No internet connection", Colors.red);
      return;
    }

    setState(() => isLoading = true);

    try {
      String name = signUpNameController.text.trim();

      // 🔹 FIX: Check if name is already taken before creating account
      QuerySnapshot nameCheck = await FirebaseFirestore.instance
          .collection('users')
          .where('name', isEqualTo: name)
          .limit(1)
          .get();

      if (nameCheck.docs.isNotEmpty) {
        _showSnackBar("This name is already taken", Colors.orangeAccent);
        setState(() => isLoading = false);
        return;
      }

      UserCredential cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: signUpEmailController.text.trim(),
        password: signUpPasswordController.text.trim(),
      );

      await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'name': name,
        'email': signUpEmailController.text.trim(),
        'photoURL': '',
        'provider': 'email',
        'points': 0,
        'progress': [],
        'createdAt': FieldValue.serverTimestamp(),
      });

      setState(() => isLogin = true);
      signUpNameController.clear();
      signUpEmailController.clear();
      signUpPasswordController.clear();

      _showSnackBar("Registered Successfully. Please login.", Colors.green);
    } on FirebaseAuthException catch (e) {
      String message = "Registration failed";
      if (e.code == 'weak-password') message = "Password is too weak";
      else if (e.code == 'email-already-in-use') message = "Email already exists";
      _showSnackBar(message, Colors.orangeAccent);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: const TextStyle(fontSize: 18)), backgroundColor: color),
    );
  }

  void guestLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RootScreen(isGuest: true)),
    );
  }

  Future<void> googleLogin() async {
    if (!await hasInternetConnection()) {
      _showSnackBar("No internet connection", Colors.red);
      return;
    }
    await AuthMethods().signInWithGoogle(context);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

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
                SizedBox(
                  width: screenWidth * 0.9,
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      "WELCOME TO ALERIA X",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF006400),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Toggle
                      Row(
                        children: [
                          _buildTabToggle("Login", true),
                          const SizedBox(width: 10),
                          _buildTabToggle("Sign Up", false),
                        ],
                      ),
                      const SizedBox(height: 25),
                      
                      if (!isLogin) ...[
                        _buildTextField(signUpNameController, "Name", Icons.person),
                        const SizedBox(height: 15),
                      ],
                      _buildTextField(
                        isLogin ? loginEmailController : signUpEmailController, 
                        isLogin ? "Email or Name" : "Email", 
                        Icons.email
                      ),
                      const SizedBox(height: 15),
                      _buildPasswordField(),
                      const SizedBox(height: 30),

                      // Sign In / Up Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : () {
                            if (_formKey.currentState!.validate()) {
                              isLogin ? login() : register();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF006400),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: isLoading 
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                                isLogin ? "Sign In" : "Sign Up",
                                style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            if (isLogin)
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPassword())),
                child: const Text("Forgot Password?", style: TextStyle(fontSize: 16, color: Colors.grey)),
              ),

            const SizedBox(height: 20),
            _buildDivider(),
            const SizedBox(height: 20),
            
            // Google & Guest
            _buildGoogleButton(),
            const SizedBox(height: 15),
            TextButton(
              onPressed: guestLogin,
              child: const Text("Continue as Guest", style: TextStyle(fontSize: 16, color: Color(0xFF006400), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI Helper Widgets ---

  Widget _buildTabToggle(String label, bool targetIsLogin) {
    bool active = isLogin == targetIsLogin;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => isLogin = targetIsLogin),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF006400) : Colors.grey[200],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(label, style: TextStyle(fontSize: 18, color: active ? Colors.white : Colors.grey, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
      ),
      validator: (v) => v!.isEmpty ? "Required field" : null,
    );
  }

  Widget _buildPasswordField() {
    bool visible = isLogin ? _isLoginPasswordVisible : _isSignUpPasswordVisible;
    return TextFormField(
      controller: isLogin ? loginPasswordController : signUpPasswordController,
      obscureText: !visible,
      decoration: InputDecoration(
        hintText: "Password",
        prefixIcon: const Icon(Icons.lock),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        suffixIcon: IconButton(
          icon: Icon(visible ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() {
            if (isLogin) _isLoginPasswordVisible = !_isLoginPasswordVisible;
            else _isSignUpPasswordVisible = !_isSignUpPasswordVisible;
          }),
        ),
      ),
      validator: (v) => v!.isEmpty ? "Enter password" : null,
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.green[300])),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text("Or log in as", style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500)),
        ),
        Expanded(child: Divider(color: Colors.green[300])),
      ],
    );
  }

  Widget _buildGoogleButton() {
    return GestureDetector(
      onTap: googleLogin,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 3))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset("assets/OIP.jpg", height: 25),
            const SizedBox(width: 10),
            const Text("Google", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}