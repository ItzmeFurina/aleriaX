import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login.dart';
import 'modulescreen.dart';
import 'package:flutter/material.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  String email = "", password = "", name = "";
  TextEditingController nameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController mailController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  registration() async {
    if (nameController.text != "" && mailController.text != "") {
      try {
        // 1️⃣ Create user in Firebase Auth
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);

        User? user = userCredential.user;

        if (user != null) {
          // 2️⃣ Save user info to Firestore
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'name': nameController.text,
            'email': mailController.text,
            'photoURL': '',
            'provider': 'email',
            'points': 0,
            'progress': 0,
            'createdAt': FieldValue.serverTimestamp(),
          });

          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text("Registered Successfully",
                  style: TextStyle(fontSize: 20))));

          // 3️⃣ Navigate to ModulesScreen
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (context) => ModulesScreen()));
        }
      } on FirebaseAuthException catch (e) {
        if (e.code == 'weak-password') {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: Colors.orangeAccent,
              content: Text("Password Provided is too Weak",
                  style: TextStyle(fontSize: 18))));
        } else if (e.code == "email-already-in-use") {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: Colors.orangeAccent,
              content: Text("Account Already exists",
                  style: TextStyle(fontSize: 18))));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
                width: MediaQuery.of(context).size.width,
                child: Image.asset("images/car.PNG", fit: BoxFit.cover)),
            SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Name field
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 2, horizontal: 30),
                      decoration: BoxDecoration(
                          color: Color(0xFFedf0f8),
                          borderRadius: BorderRadius.circular(30)),
                      child: TextFormField(
                        controller: nameController,
                        validator: (value) =>
                            value!.isEmpty ? 'Please Enter Name' : null,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Name",
                          hintStyle:
                              TextStyle(color: Color(0xFFb2b7bf), fontSize: 18),
                        ),
                      ),
                    ),
                    SizedBox(height: 30),
                    // Email field
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 2, horizontal: 30),
                      decoration: BoxDecoration(
                          color: Color(0xFFedf0f8),
                          borderRadius: BorderRadius.circular(30)),
                      child: TextFormField(
                        controller: mailController,
                        validator: (value) =>
                            value!.isEmpty ? 'Please Enter Email' : null,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Email",
                          hintStyle:
                              TextStyle(color: Color(0xFFb2b7bf), fontSize: 18),
                        ),
                      ),
                    ),
                    SizedBox(height: 30),
                    // Password field
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 2, horizontal: 30),
                      decoration: BoxDecoration(
                          color: Color(0xFFedf0f8),
                          borderRadius: BorderRadius.circular(30)),
                      child: TextFormField(
                        controller: passwordController,
                        validator: (value) =>
                            value!.isEmpty ? 'Please Enter Password' : null,
                        obscureText: true,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Password",
                          hintStyle:
                              TextStyle(color: Color(0xFFb2b7bf), fontSize: 18),
                        ),
                      ),
                    ),
                    SizedBox(height: 30),
                    // Sign Up button
                    GestureDetector(
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          setState(() {
                            email = mailController.text;
                            name = nameController.text;
                            password = passwordController.text;
                          });
                          registration();
                        }
                      },
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        padding:
                            EdgeInsets.symmetric(vertical: 13, horizontal: 30),
                        decoration: BoxDecoration(
                            color: Color(0xFF273671),
                            borderRadius: BorderRadius.circular(30)),
                        child: Center(
                          child: Text(
                            "Sign Up",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 40),
            Text("or LogIn with",
                style: TextStyle(
                    color: Color(0xFF273671),
                    fontSize: 22,
                    fontWeight: FontWeight.w500)),
            SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("images/google.png", height: 45, width: 45),
                SizedBox(width: 30),
                Image.asset("images/apple1.png", height: 50, width: 50),
              ],
            ),
            SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Already have an account?",
                    style: TextStyle(
                        color: Color(0xFF8c8e98),
                        fontSize: 18,
                        fontWeight: FontWeight.w500)),
                SizedBox(width: 5),
                GestureDetector(
                  onTap: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) => LogIn()));
                  },
                  child: Text(
                    "LogIn",
                    style: TextStyle(
                        color: Color(0xFF273671),
                        fontSize: 20,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
