import 'package:flutter/material.dart';
import '../core/api_service.dart';
import '../widgets/premium_input.dart';
import 'register_page.dart';
import 'user_home_page.dart';
import 'mechanic_home_page.dart';

class LoginPage extends StatefulWidget {
  final String roleTitle;
  final String roleSubtitle;
  final String registerRole;
  const LoginPage({super.key, required this.roleTitle, required this.roleSubtitle, required this.registerRole});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> loginUser() async {
    final emailOrPhone = emailController.text.trim();
    final password = passwordController.text.trim();
    if (emailOrPhone.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Alanları doldur")));
      return;
    }
    setState(() => isLoading = true);
    try {
      final data = await ApiService.loginUser(emailOrPhone: emailOrPhone, password: password);
      if (!mounted) return;
      final message = data["message"] ?? "İşlem tamamlandı";
      if (message == "Giris basarili") {
        final user = data["user"] as Map<String, dynamic>;
        final role = user["role"];
        if (role == "CUSTOMER") {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => UserHomePage(user: user)));
        } else if (role == "MECHANIC") {
          // ✅ user parametresi geçiliyor
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MechanicHomePage(user: user)));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Desteklenmeyen rol: $role")));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Bağlantı hatası: $e")));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() { emailController.dispose(); passwordController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(widget.roleTitle), backgroundColor: Theme.of(context).scaffoldBackgroundColor),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          PremiumInput(controller: emailController, label: "Email veya Telefon", hint: "mail ya da telefon gir", icon: Icons.mail),
          const SizedBox(height: 14),
          PremiumInput(controller: passwordController, label: "Şifre", hint: "şifre", icon: Icons.lock, obscureText: true),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: isLoading ? null : loginUser,
            child: isLoading ? const CircularProgressIndicator() : const Text("Giriş Yap"),
          ),
          TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterPage(role: widget.registerRole))),
            child: const Text("Kayıt Ol"),
          ),
        ]),
      ),
    );
  }
}