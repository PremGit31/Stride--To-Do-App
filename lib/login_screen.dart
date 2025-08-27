import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:Stride/extensions.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  bool isLoading = false;
  bool passwordVisible = false;
  final _formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  login(String email, String password) async {
    setState(() {
      isLoading = true;
    });
  
    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    
      // Only navigate if login is successful
      if (userCredential.user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logged in successfully')),
        );
        Navigator.pushNamedAndRemoveUntil(context, '/home', (val) => false);
      }
    
  } on FirebaseAuthException catch(e) {
    String errorMessage;
    switch (e.code) {
      case 'user-not-found':
        errorMessage = 'No user found for that email.';
        break;
      case 'wrong-password':
        errorMessage = 'Wrong password provided.';
        break;
      case 'invalid-email':
        errorMessage = 'Invalid email address.';
        break;
      default:
        errorMessage = 'Login failed: ${e.message}';
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errorMessage)),
    );
  } finally {
    setState(() {
      isLoading = false;
    });
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 251, 219, 177),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Don't have an account?",),
            TextButton(onPressed: () {
              Navigator.pushNamed(context, '/signup'); // Navigate to SignupScreen
            },
              child: Text("SignUp")),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Form(
          key: _formKey,
          child: Column(
            spacing: 8.0,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // const Text('Login',
              //   style: TextStyle(
              //     fontSize: 32.0,
              //     fontWeight: FontWeight.bold,
              //   ),
              // ),
              const SizedBox(
                height: 16,
              ),
              TextFormField(    
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if(value?.isValidEmail()??false) { 
                  return null; // Email is valid
                  } 
                  return 'Please enter a valid email'; // Email is invalid
                },
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color.fromARGB(255, 255, 245, 224),
                  labelText: 'Email',
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(12.0),
                  )
                ),
              ),
              const SizedBox(height: 8,),
              TextFormField(       //PASSWORD VALIDATION  
                controller: passwordController,
                validator: (value) {
                  if ((value?.length ?? 0) < 6) {return 'Password must be at least 6 characters';}
                    if(value?.contains(RegExp(r'[A-Z]')) == false) {return 'Password must have uppercase';}
                    if(value?.contains(RegExp(r'[a-z]')) == false) {return 'Password must have lowercase';}
                    if((value?.contains(RegExp(r'[!@#\$&*~]')) == false)) {return 'Password must have a special character';}
                    return null; // Password is valid
                },
                obscureText: !passwordVisible,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color.fromARGB(255, 255, 245, 224),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        passwordVisible = !passwordVisible;  
                      });// Add your logic to toggle password visibility
                    },
                    icon: Icon( 
                      passwordVisible
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded
                    ),
                  ),
                  labelText: 'Password',
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(12.0),
                  )
                ),
              ),
              const SizedBox(height: 12,),
              ElevatedButton(//LOGIN BUTTON
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                ),
                onPressed: isLoading ? null : () {
  if(_formKey.currentState?.validate() ?? false) {
    login(emailController.text, passwordController.text);
  }
}, 
                child: isLoading 
  ? SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(strokeWidth: 2)
    )
  : Text('Login'),
              ),
              ],
          ),
        ),
      )
    );
  }
}