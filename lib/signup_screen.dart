import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:Stride/extensions.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
    
  bool confirmPasswordVisible = false;
  bool passwordVisible = false;
  final _formKey = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  signup (String name, String mobileNo, String email, String password) async {
    try {
      FirebaseFirestore db = FirebaseFirestore.instance; // Initialize Firestore instance
      // Create a new user with a first and last name
      final user = <String, dynamic>{
        "name": name,
        "mobile_no": mobileNo,
        "email": email,
      };
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ); // Create user with email and password
      await db.collection("users").doc(userCredential.user?.uid).set(user); // Add user data to Firestore
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'An error occurred')), // Show error message
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Up'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 251, 219, 177),
      ),
      bottomNavigationBar: BottomAppBar(
        color: const Color.fromARGB(255, 251, 239, 224),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Already have an account?",),
            TextButton(onPressed: () {
              Navigator.pushNamed(context, '/login'); // Navigate to LoginScreen
            },
              child: Text("Login")),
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
              // const Text('SignUp',
              //   style: TextStyle(
              //     fontSize: 32.0,
              //     fontWeight: FontWeight.bold,
              //   ),
              //),
              const SizedBox(
                height: 16,
              ),
              TextField(
                controller: nameController,
                keyboardType: TextInputType.name,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  )
                ),
              ),
              const SizedBox(height: 8,),
              TextFormField(
                controller: phoneController,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly, // Uncomment if you want to allow only digits
                ],
                keyboardType: TextInputType.number,
                validator: (value) {
                  if ((value?.length ?? 0) < 11 && (value?.length ?? 0) > 0) {
                    if(value?.contains(RegExp(r'[A-Z]')) == false) {
                      if(value?.contains(RegExp(r'[A-Z]')) == false) {
                        if(value?.contains(RegExp(r'[a-z]')) == false) {
                          if((value?.contains(RegExp(r'[!@#\$&*~]')) == false)) {return null;} // Phone number is valid}
                        }
                      }
                    }
                    if (value == null || value.isEmpty) {return 'Please enter a phone number';} // Phone number is empty
                    return 'Please enter a valid phone number'; // Phone number is invalid
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  )
                ),
              ),
              const SizedBox(height: 8,),
              TextFormField(           //EMAIL VALIDATION
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if(value?.isValidEmail()??false) { 
                  return null; // Email is valid
                  } 
                  return 'Please enter a valid email'; // Email is invalid
                } ,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  )
                ),
                ),
              const SizedBox(height: 8,),
              TextFormField(       //PASSWORD VALIDATION  
                controller: passwordController,
                validator: (value) {
                  if ((value?.length ?? 0)<6) {return 'Email must be at least 6 characters';}
                  if(value?.contains(RegExp(r'[A-Z]')) == false) {return 'Email must have uppercase';}
                  if(value?.contains(RegExp(r'[a-z]')) == false) {return 'Email must have lowercase';}
                  if((value?.contains(RegExp(r'[!@#\$&*~]')) == false)) {return 'Email must have a special character';}
                  return null; // Password is valid
                },
                obscureText: !passwordVisible,
                decoration: InputDecoration(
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
                    borderRadius: BorderRadius.circular(12.0),
                  )
                ),
              ),
              const SizedBox(height: 8,),
              TextFormField(       //CONFIRM PASSWORD VALIDATION  
                validator: (value) {
                  if(value != passwordController.text) {return 'Passwords do not match';}
                  return null; // Password is valid
                },
                obscureText: !confirmPasswordVisible,
                decoration: InputDecoration(
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        confirmPasswordVisible = !confirmPasswordVisible;  
                      });// Add your logic to toggle password visibility
                    },
                    icon: Icon( 
                      passwordVisible
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded
                    ),
                  ),
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  )
                ),
              ),
              const SizedBox(height: 12,),
              ElevatedButton(//SignUp BUTTON
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                ),
                onPressed: () {
                  if(_formKey.currentState?.validate() ?? false) {
                    signup(nameController.text,phoneController.text,emailController.text, passwordController.text);
                    print(nameController.text);
                    print(phoneController.text);
                    print(emailController.text);
                    print(passwordController.text);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Signed Up successfully! Login to continue.'), // Show error message
                      ) 
                    );
                    Navigator.pushNamed(context, '/login'); // Navigate to LoginScreen after successful signup
                  }
              }, 
                child: Text(
                  'Sign Up',
                ),
              ),
              ],
          ),
        ),
      )
    );
  }
}