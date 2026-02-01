import 'dart:async';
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
  bool isLoading = false;
  bool isVerifying = false;
  bool _canResendEmail = true;
  int _resendCooldown = 0;
  Timer? timer;
  Timer? _resendTimer;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController loginEmailController = TextEditingController();
  final TextEditingController loginPasswordController = TextEditingController();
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

    // On init, if there's a currently signed-in but unverified user,
    // resume verification flow instead of force-signing-out.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        // populate email/name if available
        setState(() {
          isVerifying = true;
          isLogin = false;
          signUpEmailController.text = user.email ?? '';
        });

        try {
          final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
          if (doc.exists) {
            signUpNameController.text = doc.data()?['name'] ?? '';
          }
        } catch (_) {}

        timer = Timer.periodic(const Duration(seconds: 3), (_) => checkEmailVerified());
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    _resendTimer?.cancel();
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

  /// 🔹 RESEND VERIFICATION EMAIL
  Future<void> resendVerificationEmail() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await user.sendEmailVerification();
      _showSnackBar("Verification email resent! Check your inbox or spam folder.", Colors.green);

      // Start cooldown: 60 seconds before allowing resend again
      setState(() {
        _canResendEmail = false;
        _resendCooldown = 60;
      });

      _resendTimer?.cancel();
      _resendTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() {
            _resendCooldown--;
            if (_resendCooldown <= 0) {
              _canResendEmail = true;
              _resendTimer?.cancel();
            }
          });
        }
      });
    } catch (e) {
      _showSnackBar("Failed to resend email: ${e.toString()}", Colors.red);
    }
  }

  /// 🔹 CHECK EMAIL VERIFIED
  Future<void> checkEmailVerified() async {
    User? user = FirebaseAuth.instance.currentUser;
    await user?.reload();

    if (user != null && user.emailVerified) {
      timer?.cancel();

      // Update Firestore draft (or create if missing) marking verified
      final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final snapshot = await docRef.get();
      if (!snapshot.exists) {
        await docRef.set({
          'uid': user.uid,
          'name': signUpNameController.text.trim(),
          'email': signUpEmailController.text.trim(),
          'photoURL': user.photoURL ?? '',
          'provider': 'email',
          'points': 0,
          'progress': [],
          'createdAt': FieldValue.serverTimestamp(),
          'verified': true,
          'lastLogin': FieldValue.serverTimestamp(),
        });
      } else {
        await docRef.update({
          'verified': true,
          'lastLogin': FieldValue.serverTimestamp(),
          'email': user.email ?? snapshot.data()?['email'] ?? '',
          'name': snapshot.data()?['name'] ?? signUpNameController.text.trim(),
        });
      }

      if (!mounted) return;

      // Keep the user signed-in and navigate into the app
      setState(() {
        isVerifying = false;
        isLoading = false;
      });

      _showSnackBar("Email Verified! Signing you in...", Colors.green);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RootScreen()),
      );
    }
  }

  /// 🔹 CANCEL REGISTRATION
  Future<void> cancelRegistration() async {
    timer?.cancel();
    _resendTimer?.cancel();
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null && !user.emailVerified) {
      try {
        // delete the auth user and any draft Firestore doc
        await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
        await user.delete(); 
      } catch (e) {
        await FirebaseAuth.instance.signOut();
      }
    }
    
    await FirebaseAuth.instance.signOut();

    setState(() {
      isVerifying = false;
      isLoading = false;
    });
  }

  /// 🔹 LOGIN LOGIC (with lastLogin)
  Future<void> login() async {
    if (!await hasInternetConnection()) {
      _showSnackBar("No internet connection", Colors.red);
      return;
    }

    setState(() => isLoading = true);
    final startTime = DateTime.now();
    debugPrint("🔐 [LOGIN] Started at ${startTime.toString()}");

    try {
      String input = loginEmailController.text.trim();
      String emailToUse = input;

      if (!input.contains('@')) {
        debugPrint("🔐 [LOGIN] Input is username, looking up email...");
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
        debugPrint("🔐 [LOGIN] Found email: $emailToUse");
      }

      debugPrint("🔐 [LOGIN] Authenticating with Firebase...");
      UserCredential cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailToUse,
        password: loginPasswordController.text.trim(),
      );

      final authTime = DateTime.now().difference(startTime).inMilliseconds;
      debugPrint("🔐 [LOGIN] Firebase auth done (${authTime}ms)");

      if (!cred.user!.emailVerified) {
        _showSnackBar("Please verify your email first.", Colors.orangeAccent);
        await FirebaseAuth.instance.signOut(); 
        setState(() => isLoading = false);
        return;
      }

      debugPrint("🔐 [LOGIN] Updating lastLogin in Firestore...");
      // ✅ UPDATE lastLogin timestamp sa Firestore
      await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });

      final totalTime = DateTime.now().difference(startTime).inMilliseconds;
      debugPrint("🔐 [LOGIN] Complete! Total time: ${totalTime}ms");

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RootScreen()),
      );
    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? "Login failed", Colors.orangeAccent);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  /// 🔹 REGISTER LOGIC
  Future<void> register() async {
    if (!await hasInternetConnection()) {
      _showSnackBar("No internet connection", Colors.red);
      return;
    }

    setState(() => isLoading = true);

    try {
      String name = signUpNameController.text.trim();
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

      await cred.user!.sendEmailVerification();

      // Create a draft Firestore document so this account is considered "in-progress"
      try {
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'uid': cred.user!.uid,
          'name': name,
          'email': signUpEmailController.text.trim(),
          'photoURL': '',
          'provider': 'email',
          'points': 0,
          'progress': [],
          'createdAt': FieldValue.serverTimestamp(),
          'verified': false,
        });
      } catch (e) {
        debugPrint('Failed to create draft user doc: $e');
      }

      setState(() {
        isVerifying = true;
        isLoading = false;
      });

      _showSnackBar("Verification link sent! Check your email.", Colors.green);

      timer = Timer.periodic(const Duration(seconds: 3), (_) => checkEmailVerified());

    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? "Registration failed", Colors.orangeAccent);
      setState(() => isLoading = false);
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
            Column(
              children: [
                Image.asset("assets/cockatoo.png", height: 100),
                const SizedBox(height: 15),
                SizedBox(
                  width: screenWidth * 0.9,
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      "AleriaX",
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
                  isLogin ? "Log In" : (isVerifying ? "Verify Your Account" : "Create Your Account"),
                  style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                ),
              ],
            ),

            const SizedBox(height: 30),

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
                      if (!isVerifying)
                        Row(
                          children: [
                            _buildTabToggle("Login", true),
                            const SizedBox(width: 10),
                            _buildTabToggle("Sign Up", false),
                          ],
                        ),
                      const SizedBox(height: 25),

                      if (isVerifying) ...[
                        const Icon(Icons.mark_email_unread_rounded, size: 80, color: Color(0xFF006400)),
                        const SizedBox(height: 20),
                        const Text(
                          "Verify your email to finish.\nWe sent a link to your inbox.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 20),
                        const CircularProgressIndicator(color: Color(0xFF006400)),
                        const SizedBox(height: 25),
                        // Resend Email Button with Cooldown
                        ElevatedButton(
                          onPressed: _canResendEmail ? resendVerificationEmail : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            disabledBackgroundColor: Colors.grey,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          child: Text(
                            _canResendEmail
                              ? "Resend Email"
                              : "Resend in ${_resendCooldown}s",
                            style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextButton(
                          onPressed: cancelRegistration,
                          child: const Text("Cancel & Change Details", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        ),
                      ] else ...[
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
                      ],
                      const SizedBox(height: 30),

                      if (!isVerifying)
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
            if (isLogin && !isVerifying)
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPassword())),
                child: const Text("Forgot Password?", style: TextStyle(fontSize: 16, color: Colors.grey)),
              ),

            if (!isVerifying) ...[
              const SizedBox(height: 20),
              _buildDivider(),
              const SizedBox(height: 20),
              _buildGoogleButton(),
              const SizedBox(height: 15),
              TextButton(
                onPressed: guestLogin,
                child: const Text("Continue as Guest", style: TextStyle(fontSize: 16, color: Color(0xFF006400), fontWeight: FontWeight.bold)),
              ),
            ],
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
        onTap: () => setState(() {
          isLogin = targetIsLogin;
          isVerifying = false;
        }),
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
