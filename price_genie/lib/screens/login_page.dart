import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_dashboard.dart';
import 'seller_add_product_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  final regNameController = TextEditingController();
  final regEmailController = TextEditingController();
  final regPasswordController = TextEditingController();
  final mobileController = TextEditingController();
  final shopController = TextEditingController();

  String error = "";
  bool isPasswordVisible = false;
  bool isRegisterMode = false;
  String selectedType = "User";

  // ================= VALIDATIONS =================

  bool isValidEmail(String email) {
    return RegExp(
      r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$',
    ).hasMatch(email);
  }

  bool isValidPhone(String phone) {
    return RegExp(r'^[0-9]{10}$').hasMatch(phone);
  }

  bool isValidPassword(String password) {
    return password.length >= 8;
  }

  // ================= LOGIN =================

  Future<void> login(BuildContext context, String loginType) async {
    final prefs = await SharedPreferences.getInstance();

    String email = loginEmailController.text.trim();
    String password = loginPasswordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() => error = "Please enter email and password");
      return;
    }

    String savedEmail = prefs.getString("email") ?? "";
    String savedPassword = prefs.getString("password") ?? "";
    String name = prefs.getString("name") ?? "User";
    String userType = prefs.getString("userType") ?? "User";

    if (email == savedEmail && password == savedPassword) {
      // 🔥 USER LOGIN
      if (loginType == "User" && userType == "User") {
        await prefs.setBool(
          "isLoggedIn",
          true,
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => UserDashboard(
              username: name,
            ),
          ),
        );
        return;
      }

      // 🔥 SELLER LOGIN
      if (loginType == "Seller" && userType == "Seller") {
        await prefs.setBool(
          "isLoggedIn",
          true,
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const SellerAddProductPage(),
          ),
        );
        return;
      }

      setState(() => error = "Wrong login type selected");
      return;
    }

    setState(() => error = "Invalid Credentials");

    loginEmailController.clear();
    loginPasswordController.clear();
  }

  // ================= REGISTER =================

  Future<void> register() async {
    final prefs = await SharedPreferences.getInstance();

    String name = regNameController.text.trim();
    String email = regEmailController.text.trim();
    String password = regPasswordController.text.trim();
    String mobile = mobileController.text.trim();
    String shop = shopController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() => error = "Fill all fields");
      return;
    }

    if (!isValidEmail(email)) {
      setState(() => error = "Enter valid email");
      return;
    }

    if (!isValidPassword(password)) {
      setState(
            () => error = "Password must be at least 8 characters",
      );
      return;
    }

    if (selectedType == "User") {
      if (mobile.isEmpty) {
        setState(() => error = "Enter mobile number");
        return;
      }

      if (!isValidPhone(mobile)) {
        setState(
              () => error = "Enter valid 10-digit mobile number",
        );
        return;
      }
    }

    if (selectedType == "Seller" && shop.isEmpty) {
      setState(() => error = "Enter shop name");
      return;
    }

    // ✅ SAVE DATA

    await prefs.setString("name", name);
    await prefs.setString("email", email);
    await prefs.setString("password", password);
    await prefs.setString("mobile", mobile);
    await prefs.setString("shop", shop);
    await prefs.setString("userType", selectedType);

    setState(() {
      error = "";
      isRegisterMode = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "$name Registered Successfully",
        ),
      ),
    );

    regNameController.clear();
    regEmailController.clear();
    regPasswordController.clear();
    mobileController.clear();
    shopController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          /// LEFT SIDE

          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF5F2C82),
                    Color(0xFF49A09D),
                  ],
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_bag,
                      size: 100,
                      color: Colors.white,
                    ),
                    SizedBox(height: 20),
                    Text(
                      "Price Genie",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Smart Shopping, Better Savings",
                      style: TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// RIGHT SIDE

          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Container(
                  width: 400,
                  padding:
                  const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Welcome Back!",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      _inputField(
                        "Email",
                        Icons.email,
                        controller:
                        loginEmailController,
                      ),

                      _inputField(
                        "Password",
                        Icons.lock,
                        controller:
                        loginPasswordController,
                        isPassword: true,
                      ),

                      if (error.isNotEmpty)
                        Text(
                          error,
                          style: const TextStyle(
                            color: Colors.red,
                          ),
                        ),

                      const SizedBox(height: 20),

                      /// LOGIN USER

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () =>
                              login(
                                context,
                                "User",
                              ),
                          child: const Text(
                            "Login as User",
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// LOGIN SELLER

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () =>
                              login(
                                context,
                                "Seller",
                              ),
                          style:
                          ElevatedButton.styleFrom(
                            backgroundColor:
                            Colors.black,
                          ),
                          child: const Text(
                            "Login as Seller",
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextButton(
                        onPressed: () {
                          setState(() {
                            isRegisterMode =
                            !isRegisterMode;
                            error = "";
                          });
                        },
                        child: Text(
                          isRegisterMode
                              ? "Back to Login"
                              : "Create Account",
                        ),
                      ),

                      /// REGISTER

                      if (isRegisterMode) ...[
                        DropdownButton<String>(
                          value: selectedType,
                          isExpanded: true,
                          items: ["User", "Seller"]
                              .map(
                                (e) =>
                                DropdownMenuItem(
                                  value: e,
                                  child: Text(e),
                                ),
                          )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedType =
                              value!;
                            });
                          },
                        ),

                        _inputField(
                          "Name",
                          Icons.person,
                          controller:
                          regNameController,
                        ),

                        _inputField(
                          "Email",
                          Icons.email,
                          controller:
                          regEmailController,
                        ),

                        _inputField(
                          "Password",
                          Icons.lock,
                          controller:
                          regPasswordController,
                          isPassword: true,
                        ),

                        if (selectedType ==
                            "User")
                          _inputField(
                            "Mobile",
                            Icons.phone,
                            controller:
                            mobileController,
                          ),

                        if (selectedType ==
                            "Seller")
                          _inputField(
                            "Shop Name",
                            Icons.store,
                            controller:
                            shopController,
                          ),

                        const SizedBox(
                          height: 10,
                        ),

                        ElevatedButton(
                          onPressed: register,
                          child: const Text(
                            "Register",
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField(
      String hint,
      IconData icon, {
        bool isPassword = false,
        required TextEditingController controller,
      }) {
    return Padding(
      padding:
      const EdgeInsets.symmetric(
        vertical: 5,
      ),
      child: TextField(
        controller: controller,
        obscureText:
        isPassword &&
            !isPasswordVisible,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          suffixIcon: isPassword
              ? IconButton(
            icon: Icon(
              isPasswordVisible
                  ? Icons.visibility
                  : Icons.visibility_off,
            ),
            onPressed: () {
              setState(() {
                isPasswordVisible =
                !isPasswordVisible;
              });
            },
          )
              : null,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}