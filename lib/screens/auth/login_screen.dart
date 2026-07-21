import 'register_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../admin/admin_dashboard_screen.dart';
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  bool rememberMe = false;
  bool obscurePassword = true;
  bool isLoading = false;

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Email is required";
    }

    if (!RegExp(
      r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$',
    ).hasMatch(value)) {
      return "Enter a valid email address";
    }

    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Password is required";
    }

    if (value.length < 8) {
      return "Minimum 8 characters required";
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return "Must contain an uppercase letter";
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return "Must contain a number";
    }

    return null;
  }

  void handleForgotPassword() {
    final resetEmailController = TextEditingController(text: emailController.text);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Reset Password"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Enter your email address to receive a password reset link."),
              const SizedBox(height: 16),
              TextField(
                controller: resetEmailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final email = resetEmailController.text.trim();
                if (email.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please enter a valid email")),
                  );
                  return;
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Password reset link sent to $email")),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xffD4AF37),
              ),
              child: const Text("Send Reset Link", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> loginUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.login(
      emailController.text.trim(),
      passwordController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login Successful"),
        ),
      );
      // Determine navigation based on role from authProvider.userProfile
      final role = authProvider.userProfile?.role;
      if (role == 'admin') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
      } else if (role == 'lawyer') {
        // Navigate to Lawyer Dashboard
      } else if (role == 'bench_clerk') {
        // Navigate to Bench Clerk Dashboard
      } else {
        // Navigate to User Dashboard
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? "Login failed"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

                /// Background Image
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(
                          'assets/images/legal_bg.png',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                /// Overlay
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xCC001B5E),
                          Color(0xB3001B5E),
                          Color(0xE6000F3D),
                        ],
                      ),
                    ),
                  ),
                ),

                /// Watermark
                Positioned(
                  top: 30,
                  left: 0,
                  right: 0,
                  child: Opacity(
                    opacity: .08,
                    child: const Icon(
                      Icons.balance,
                      size: 180,
                      color: Colors.white,
                    ),
                  ),
                ),
                /// Scrollable Form
                Positioned.fill(
                  child: SafeArea(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [

                    const SizedBox(height: 40),

                    /// Logo
                    Container(
                      height: 90,
                      width: 90,
                      decoration: BoxDecoration(
                        borderRadius:
                        BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(
                            0xffD4AF37,
                          ),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.balance,
                        color: Color(0xffD4AF37),
                        size: 45,
                      ),
                    ),

                    const SizedBox(height: 15),

                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: "Justice",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                          TextSpan(
                            text: "Connect",
                            style: TextStyle(
                              color: Color(
                                0xffD4AF37,
                              ),
                              fontSize: 32,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "AI-Powered Legal Assistance",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      "Trusted Legal Support For Everyone",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 40),

                    /// Login Card
                    Container(
                      margin:
                      const EdgeInsets.symmetric(
                        horizontal: 22,
                      ),
                      padding:
                      const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color:
                        Colors.white.withOpacity(
                          .96,
                        ),
                        borderRadius:
                        BorderRadius.circular(
                          28,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withOpacity(.25),
                            blurRadius: 25,
                            spreadRadius: 2,
                            offset:
                            const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize:
                          MainAxisSize.min,
                          children: [

                            const Text(
                              "Welcome Back",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            const Text(
                              "Login to continue your legal journey",
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(
                              height: 25,
                            ),

                            /// Email
                            TextFormField(
                              controller:
                              emailController,
                              validator:
                              validateEmail,
                              keyboardType:
                              TextInputType
                                  .emailAddress,
                              decoration:
                              InputDecoration(
                                hintText:
                                "Email Address",
                                prefixIcon:
                                const Icon(
                                  Icons
                                      .email_outlined,
                                ),
                                filled: true,
                                fillColor:
                                Colors.grey
                                    .shade100,
                                border:
                                OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    12,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 18,
                            ),

                            /// Password
                            TextFormField(
                              controller:
                              passwordController,
                              validator:
                              validatePassword,
                              obscureText:
                              obscurePassword,
                              decoration:
                              InputDecoration(
                                hintText:
                                "Password",
                                prefixIcon:
                                const Icon(
                                  Icons
                                      .lock_outline,
                                ),
                                suffixIcon:
                                IconButton(
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons
                                        .visibility_off_outlined
                                        : Icons
                                        .visibility_outlined,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      obscurePassword =
                                      !obscurePassword;
                                    });
                                  },
                                ),
                                filled: true,
                                fillColor:
                                Colors.grey
                                    .shade100,
                                border:
                                OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    12,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 15,
                            ),

                            Row(
                              children: [

                                Checkbox(
                                  value:
                                  rememberMe,
                                  activeColor:
                                  const Color(
                                    0xffD4AF37,
                                  ),
                                  onChanged:
                                      (value) {
                                    setState(() {
                                      rememberMe =
                                      value!;
                                    });
                                  },
                                ),

                                const Text(
                                  "Remember me",
                                ),

                                const Spacer(),

                                TextButton(
                                  onPressed: handleForgotPassword,
                                  child:
                                  const Text(
                                    "Forgot Password?",
                                    style:
                                    TextStyle(
                                      color:
                                      Color(
                                        0xff032A86,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            /// Login Button
                            SizedBox(
                              width:
                              double.infinity,
                              height: 55,
                              child:
                              ElevatedButton(
                                onPressed:
                                context.watch<AuthProvider>().isLoading
                                    ? null
                                    : loginUser,
                                style:
                                ElevatedButton
                                    .styleFrom(
                                  backgroundColor:
                                  const Color(
                                    0xffD4AF37,
                                  ),
                                  shape:
                                  RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      12,
                                    ),
                                  ),
                                ),
                                child: context.watch<AuthProvider>().isLoading
                                    ? const CircularProgressIndicator(
                                  color:
                                  Color(
                                    0xff021B5B,
                                  ),
                                )
                                    : const Text(
                                  "LOGIN",
                                  style:
                                  TextStyle(
                                    color:
                                    Color(
                                      0xff021B5B,
                                    ),
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                    fontSize:
                                    18,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              height: 20,
                            ),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment
                                  .center,
                              children: [

                                const Text(
                                  "Don't have an account? ",
                                ),

                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const RegisterScreen(),
                                      ),
                                    );
                                  },
                                  child:
                                  const Text(
                                    "Sign Up",
                                    style:
                                    TextStyle(
                                      color:
                                      Color(
                                        0xff032A86,
                                      ),
                                      fontWeight:
                                      FontWeight
                                          .bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Row(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline,
                          color: Colors.white70,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Your data is encrypted and secure",
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}