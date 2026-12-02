import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:easy_localization/easy_localization.dart';

import '../components/language_selector.dart';
import '../services/auth_service.dart';
import 'forgot_password.dart';
import 'welcome_screen.dart';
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
  bool _isResending = false;
  int _resendCooldown = 0;
  Timer? timer;
  Timer? _resendTimer;
  final _formKey = GlobalKey<FormState>();
  final AuthService authService = AuthService();

  // Controllers
  final TextEditingController loginEmailController = TextEditingController();
  final TextEditingController loginPasswordController = TextEditingController();
  final TextEditingController signUpUsernameController = TextEditingController();
  final TextEditingController signUpFirstNameController = TextEditingController();
  final TextEditingController signUpLastNameController = TextEditingController();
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
      final user = authService.getCurrentUser();
      if (user != null && !user.emailVerified) {
        // populate email/name if available
        setState(() {
          isVerifying = true;
          isLogin = false;
          signUpEmailController.text = user.email ?? '';
        });

        try {
          final userData = await authService.getUserData(user.uid);
          if (userData != null) {
            signUpUsernameController.text = userData['username'] ?? '';
            signUpFirstNameController.text = userData['firstName'] ?? '';
            signUpLastNameController.text = userData['lastName'] ?? '';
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
    signUpUsernameController.dispose();
    signUpFirstNameController.dispose();
    signUpLastNameController.dispose();
    signUpEmailController.dispose();
    signUpPasswordController.dispose();
    super.dispose();
  }

  Future<bool> hasInternetConnection() async {
    return await authService.hasInternetConnection();
  }

  /// 🔹 RESEND VERIFICATION EMAIL
  Future<void> resendVerificationEmail() async {
    if (!await hasInternetConnection()) {
      _showSnackBar(tr('no_internet'), Colors.red);
      return;
    }

    setState(() {
      _isResending = true;
    });

    try {
      await authService.resendVerificationEmail(
        email: signUpEmailController.text.trim(),
        password: signUpPasswordController.text,
      );
      _showSnackBar(tr('verification_sent'), Colors.green);

      // Start cooldown: 60 seconds before allowing resend again
      setState(() {
        _canResendEmail = false;
        _resendCooldown = 60;
      });

      // Cancel any existing timer before starting a new one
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
      _showSnackBar(e.toString().replaceAll('Exception: ', ''), Colors.red);
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  /// 🔹 CHECK EMAIL VERIFIED
  Future<void> checkEmailVerified() async {
    if (!isVerifying) return; // Don't check if not in verification flow
    
    bool isVerified = await authService.checkEmailVerified();

    if (isVerified) {
      timer?.cancel();

      try {
        // Complete verification - update Firestore
        await authService.completeVerification(
          username: signUpUsernameController.text.trim(),
          firstName: signUpFirstNameController.text.trim(),
          lastName: signUpLastNameController.text.trim(),
          email: signUpEmailController.text.trim(),
        );
      } catch (e) {
        debugPrint('Failed to complete verification: $e');
      }

      if (!mounted) return;

      setState(() {
        isVerifying = false;
        isLoading = false;
      });

      if (!mounted) return;
      
      _showSnackBar(tr('email_verified'), Colors.green);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    }
  }

  /// 🔹 CANCEL REGISTRATION
  Future<void> cancelRegistration() async {
    _resendTimer?.cancel();

    try {
      await authService.cancelRegistration();
    } catch (e) {
      debugPrint('Error canceling registration: $e');
    }

    setState(() {
      isVerifying = false;
      isLoading = false;
      isLogin = false;
      // KEEP input fields preserved so user can change details and retry
      // Only reset resend email countdown state for fresh registration
      _canResendEmail = true;
      _resendCooldown = 0;
    });
  }

  String formatName(String name) {
    if (name.isEmpty) return "";
    return name[0].toUpperCase() + name.substring(1).toLowerCase();
  }

  /// 🔹 OPTIMIZED LOGIN LOGIC
  Future<void> login() async {
    if (!await hasInternetConnection()) {
      _showSnackBar(tr('no_internet'), Colors.red);
      return;
    }

    setState(() => isLoading = true);

    try {
      String input = loginEmailController.text.trim();
      String password = loginPasswordController.text.trim();

      await authService.login(input: input, password: password);

      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const WelcomeScreen()));
    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? tr('login_failed'), Colors.orangeAccent);
    } catch (e) {
      _showSnackBar(e.toString().replaceAll('Exception: ', ''), Colors.orangeAccent);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  /// 🔹 OPTIMIZED REGISTER LOGIC (with Email Verification)
  Future<void> register() async {
    if (!await hasInternetConnection()) {
      _showSnackBar(tr('no_internet'), Colors.red);
      return;
    }

    setState(() => isLoading = true);

    try {
      final String username = signUpUsernameController.text.trim();
      final String email = signUpEmailController.text.trim();
      final String password = signUpPasswordController.text.trim();
      final String fName = formatName(signUpFirstNameController.text.trim());
      final String lName = formatName(signUpLastNameController.text.trim());

      await authService.register(
        username: username,
        email: email,
        password: password,
        firstName: fName,
        lastName: lName,
      );

      setState(() {
        isVerifying = true;
        isLoading = false;
      });

      _showSnackBar(tr('verification_sent'), Colors.green);

      timer = Timer.periodic(const Duration(seconds: 3), (_) => checkEmailVerified());

    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? tr('registration_failed'), Colors.orangeAccent);
      setState(() => isLoading = false);
    } catch (e) {
      _showSnackBar(e.toString().replaceAll('Exception: ', ''), Colors.red);
      setState(() => isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: const TextStyle(fontSize: 16)), backgroundColor: color),
    );
  }

  void guestLogin() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RootScreen(isGuest: true)));
  }


  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFE8F5E9),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(25, 30, 25, 22),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: double.infinity,
                  height: 200,
                  padding: const EdgeInsets.only(top: 8),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 18, top: 14),
                          child: LanguageSelector(key: ValueKey(context.locale.languageCode)),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset("assets/cockatoo.png", height: 96),
                          const SizedBox(height: 10),
                          const Text(
                            "AleriaX",
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF006400),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isLogin
                                ? tr('login_title')
                                : (isVerifying
                                    ? tr('verify_account')
                                    : tr('create_account')),
                            style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                  elevation: 12,
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          if (!isVerifying)
                            Row(
                              children: [
                                _buildTabToggle(tr('login'), true),
                                const SizedBox(width: 10),
                                _buildTabToggle(tr('signup'), false),
                              ],
                            ),
                          const SizedBox(height: 25),
                          if (isVerifying)
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Icon(Icons.mark_email_unread_rounded,
                                      size: 80, color: Color(0xFF006400)),
                                  const SizedBox(height: 20),
                                  Text(
                                    tr('verify_email_message'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 20),
                                  const CircularProgressIndicator(
                                      color: Color(0xFF006400)),
                                  const SizedBox(height: 25),
                                  ElevatedButton(
                                    onPressed: (_canResendEmail && !_isResending)
                                        ? resendVerificationEmail
                                        : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      disabledBackgroundColor: Colors.grey,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20, vertical: 12),
                                    ),
                                    child: _isResending
                                        ? const SizedBox(
                                            height: 16,
                                            width: 16,
                                            child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2),
                                          )
                                        : Text(
                                            _canResendEmail
                                                ? tr('resend_email')
                                                : tr('resend_in',
                                                    namedArgs: {
                                                      'seconds': '$_resendCooldown'
                                                    }),
                                            style: const TextStyle(
                                                fontSize: 16,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold),
                                          ),
                                  ),
                                  const SizedBox(height: 15),
                                  TextButton(
                                    onPressed: cancelRegistration,
                                    child: Text(
                                      tr('cancel_change_details'),
                                      style: const TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else ...[
                            if (!isLogin) ...[
                              _buildTextField(signUpUsernameController,
                                  tr('username'), Icons.account_circle),
                              const SizedBox(height: 15),
                              _buildTextField(signUpFirstNameController,
                                  tr('first_name'), Icons.person),
                              const SizedBox(height: 15),
                              _buildTextField(signUpLastNameController,
                                  tr('last_name'), Icons.person),
                              const SizedBox(height: 15),
                            ],
                            _buildTextField(
                              isLogin ? loginEmailController : signUpEmailController,
                              isLogin ? tr('email_or_username') : tr('email'),
                              Icons.email,
                            ),
                            const SizedBox(height: 15),
                            _buildPasswordField(),
                          ],
                          const SizedBox(height: 30),
                          if (!isVerifying)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: isLoading
                                    ? null
                                    : () {
                                        if (_formKey.currentState!.validate()) {
                                          isLogin ? login() : register();
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF006400),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(30)),
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2),
                                      )
                                    : Text(
                                        isLogin ? tr('sign_in') : tr('sign_up'),
                                        style: const TextStyle(
                                            fontSize: 20,
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold),
                                      ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (isLogin && !isVerifying)
                  TextButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ForgotPassword())),
                    child: Text(tr('forgot_password'),
                        style: const TextStyle(
                            fontSize: 16, color: Colors.grey)),
                  ),
                if (!isVerifying) ...[
                  const SizedBox(height: 20),
                  Divider(thickness: 1, color: Colors.grey[400]),
                  const SizedBox(height: 20),
                  Center(
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(minWidth: 180, maxWidth: 260),
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: guestLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal[400],
                            foregroundColor: Colors.white,
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.person_outline,
                                  size: 16, color: Colors.white),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  tr('continue_as_guest'),
                                  textAlign: TextAlign.center,
                                  softWrap: true,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabToggle(String label, bool targetIsLogin) {
    bool active = isLogin == targetIsLogin;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => isLogin = targetIsLogin),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF006400) : Colors.grey[200],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(child: Text(label, style: TextStyle(fontSize: 18, color: active ? Colors.white : Colors.grey))),
        ),
      ),
    );
  }


  Widget _buildTextField(TextEditingController controller, String hint, IconData icon) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint, prefixIcon: Icon(icon), filled: true, fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
      ),
      validator: (v) => v!.isEmpty ? tr('required_field') : null,
    );
  }

  Widget _buildPasswordField() {
    bool visible = isLogin ? _isLoginPasswordVisible : _isSignUpPasswordVisible;
    return TextFormField(
      controller: isLogin ? loginPasswordController : signUpPasswordController,
      obscureText: !visible,
      decoration: InputDecoration(
        hintText: tr('password'), prefixIcon: const Icon(Icons.lock), filled: true, fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        suffixIcon: IconButton(
          icon: Icon(visible ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() {
            if (isLogin) {
              _isLoginPasswordVisible = !_isLoginPasswordVisible;
            } else {
              _isSignUpPasswordVisible = !_isSignUpPasswordVisible;
            }
          }),
        ),
      ),
      validator: (v) => v!.length < 6 ? tr('minimum_6_chars') : null,
    );
  }
}