
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';
import 'database_helper.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final VoidCallback toggleLanguage;
  final bool isArabic;
  final ValueChanged<Student> onLoginSuccess;

  const LoginScreen({
    super.key,
    required this.toggleTheme,
    required this.toggleLanguage,
    required this.isArabic,
    required this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool keepSignedIn = false;

  Future<void> loginUser() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    final ar = widget.isArabic;

    if (email.isEmpty || password.isEmpty) {
      showMessage(
        ar ? 'يرجى إدخال البريد الإلكتروني وكلمة المرور.' :
        'Please enter your email and password.',
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final user = await AuthService().login(email, password);

      if (!mounted) return;

      if (user == null) {
        showMessage(
          ar ? 'فشل تسجيل الدخول. تحقق من بياناتك.' :
          'Login failed. Check your email and password.',
        );
        setState(() => isLoading = false);
        return;
      }

      final tokenResult = await user.getIdTokenResult(true);
      print('========== LOGIN ROLE CHECK ==========');
      print('FIREBASE ROLE CLAIM: ${tokenResult.claims?['role']}');
      print('========== LOGIN ROLE CHECK END ==========');

      final student =
          await DatabaseHelper.instance.getStudentByUid(user.uid);

      if (!mounted) return;

      if (student == null) {
        await AuthService().logout();

        if (!mounted) return;

        showMessage(
          ar ? 'لم يتم العثور على بيانات الطالب لهذا الحساب.' :
          'No student information found for this account.',
        );

        setState(() => isLoading = false);
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('keepSignedIn', keepSignedIn);

      if (!mounted) return;

      widget.onLoginSuccess(student);
    } catch (error) {
      if (!mounted) return;

      showMessage(
        ar ? 'حدث خطأ. حاول مرة أخرى.' :
        'Something went wrong. Please try again.',
      );

      setState(() => isLoading = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ar = widget.isArabic;

    return Directionality(
      textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('WASA3LY'),
          actions: [
            IconButton(
              onPressed: widget.toggleLanguage,
              icon: const Icon(Icons.language),
              tooltip: ar ? 'English' : 'العربية',
            ),
            IconButton(
              onPressed: widget.toggleTheme,
              icon: const Icon(Icons.brightness_6),
              tooltip: ar ? 'تغيير المظهر' : 'Change theme',
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.directions_car_filled,
                      size: 75,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      ar ? 'مرحباً بعودتك!' : 'Welcome Back!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      ar
                          ? 'سجل الدخول إلى حسابك في WASA3LY.'
                          : 'Log in to your WASA3LY account.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 35),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: ar ? 'البريد الإلكتروني' : 'Email Address',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: ar ? 'كلمة المرور' : 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      value: keepSignedIn,
                      onChanged: (value) {
                        setState(() {
                          keepSignedIn = value ?? false;
                        });
                      },
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        ar ? 'ابقني مسجلاً للدخول' : 'Keep Me Signed In',
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : loginUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator()
                            : Text(
                                ar ? 'تسجيل الدخول' : 'Log In',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
