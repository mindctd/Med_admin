import 'package:flutter/material.dart';
import 'package:flutter_med_admin/viewmodels/auth_viewmodel.dart';
import 'package:flutter_med_admin/views/loginscreen.dart';
import 'package:provider/provider.dart';

class SignupscreenViews extends StatefulWidget {
  const SignupscreenViews({super.key});

  @override
  State<SignupscreenViews> createState() => SignupscreenState();
}

class SignupscreenState extends State<SignupscreenViews> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController =
      TextEditingController(); // ✅ เพิ่ม

  final TextEditingController confirmpasswordController =
      TextEditingController();
  String selectedRole = 'patient';

  @override
  Widget build(BuildContext context) {
    final authVM = context.read<AuthViewModel>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/background.jpg', fit: BoxFit.cover),

          Padding(
            padding: const EdgeInsets.only(left: 25, right: 25, top: 120),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Sign Up",
                        style: TextStyle(
                          fontSize: 50,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Flexible(
                        child: Image.asset(
                          "assets/images/logo.png",
                          height: 90,
                          width: 140,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "Hello let's join with us",
                    style: TextStyle(fontSize: 20),
                  ),
                  SizedBox(height: 60),
                  _buildTextfield(
                    controller: usernameController,
                    hintText: "Username",
                    icon: Icons.person,
                  ),
                  SizedBox(height: 20),
                  _buildTextfield(
                    controller: emailController,
                    hintText: "Email",
                    icon: Icons.email,
                  ),
                  SizedBox(height: 20),
                  _buildTextfield(
                    controller: passwordController,
                    hintText: "Password",
                    icon: Icons.password,
                  ),
                  SizedBox(height: 20),
                  _buildTextfield(
                    controller: confirmpasswordController,
                    hintText: "Confirm Password",
                    icon: Icons.password,
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    initialValue: selectedRole,
                    decoration: InputDecoration(
                      hintText: 'Role',
                      prefixIcon: Icon(Icons.account_circle),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'patient',
                        child: Text('Patient'),
                      ),
                      DropdownMenuItem(value: 'nurse', child: Text('Nurse')),
                    ],
                    onChanged: (value) {
                      setState(() => selectedRole = value!);
                    },
                  ),

                  SizedBox(height: 20),

                  SizedBox(height: 50),
                  ElevatedButton(
                    onPressed: () async {
                      if (emailController.text.isEmpty ||
                          passwordController.text.isEmpty ||
                          usernameController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('กรุณากรอกข้อมูลให้ครบ')),
                        );
                        return;
                      }

                      if (passwordController.text !=
                          confirmpasswordController.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Password ไม่ตรงกัน')),
                        );
                        return;
                      }

                      // 👉 ตรงนี้แหละที่ส่งไป Firebase
                      final success = await authVM.signUp(
                        email: emailController.text,
                        password: passwordController.text,
                        username: usernameController.text,
                        role: selectedRole,
                      );

                      if (success) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => LoginscreenView()),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(authVM.error ?? 'สมัครไม่สำเร็จ'),
                          ),
                        );
                      }
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent.shade700,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: Text(
                      "SIGN UP",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("You already have an account?"),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LoginscreenView(),
                            ),
                          );
                        },
                        child: Text(
                          "Login",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextfield({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
      ),
    );
  }
}
