import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_screen.dart'; // import AuthScreen

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  String email = "";
  TextEditingController mailcontroller = TextEditingController();
  final _formkey = GlobalKey<FormState>();

  resetPassword() async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Password Reset Email has been sent!", style: TextStyle(fontSize: 18)),
      ));
    } on FirebaseAuthException catch (e) {
      if (e.code == "user-not-found") {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("No user found for that email.", style: TextStyle(fontSize: 18)),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40),
        child: Column(
          children: [
            const SizedBox(height: 70),
            const Center(child: Text("Password Recovery", style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold))),
            const SizedBox(height: 10),
            const Text("Enter your email", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            Form(
              key: _formkey,
              child: TextFormField(
                controller: mailcontroller,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Email",
                  hintStyle: const TextStyle(color: Colors.white, fontSize: 18),
                  prefixIcon: const Icon(Icons.email, color: Colors.white70),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                  filled: true,
                  fillColor: Colors.grey[900],
                ),
                validator: (v) => v == null || v.isEmpty ? 'Please enter email' : null,
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                if (_formkey.currentState!.validate()) {
                  setState(() => email = mailcontroller.text);
                  resetPassword();
                }
              },
              child: Container(
                width: 150,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: const Center(child: Text("Send Email", style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold))),
              ),
            ),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account?", style: TextStyle(color: Colors.white, fontSize: 16)),
                const SizedBox(width: 5),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const AuthScreen(showSignUp: true)),
                    );
                  },
                  child: const Text("Create", style: TextStyle(color: Color.fromARGB(225, 184, 166, 6), fontSize: 18, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
