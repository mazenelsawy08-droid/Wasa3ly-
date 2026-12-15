import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'database_helper.dart';
import 'auth_service.dart';
import 'login_screen.dart';
import 'supabase_service.dart';
import 'chat_screen.dart';
import 'inbox_screen.dart';
import 'google_maps_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://vpdnjraicgunruqnxnxz.supabase.co',
    publishableKey: 'sb_publishable_E_Gfu_4BE8gWa09NUkfl8g_jvCw4hg3',
  );

  runApp(const Wasa3lyApp());
}

// MAIN APPLICATION

class Wasa3lyApp extends StatefulWidget {
  const Wasa3lyApp({super.key});

  @override
  State<Wasa3lyApp> createState() => _Wasa3lyAppState();
}

class _Wasa3lyAppState extends State<Wasa3lyApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  bool isArabic = false;

  bool _isReady = false;
  Student? _initialStudent;

  @override
  void initState() {
    super.initState();
    loadAppSettings();
  }

  Future<void> loadAppSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final savedLanguage = prefs.getBool('isArabic') ?? false;
    final keepSignedIn = prefs.getBool('keepSignedIn') ?? false;

    Student? student;
    final user = Supabase.instance.client.auth.currentUser;

    if (keepSignedIn && user != null) {
      student = await DatabaseHelper.instance.getStudentByUid(user.id);

      if (student == null) {
        await Supabase.instance.client.auth.signOut();
      }
    } else if (user != null && !keepSignedIn) {
      await Supabase.instance.client.auth.signOut();
    }

    if (!mounted) return;

    setState(() {
      isArabic = savedLanguage;
      _initialStudent = student;
      _isReady = true;
    });
  }

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  Future<void> toggleLanguage() async {
    setState(() {
      isArabic = !isArabic;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isArabic', isArabic);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WASA3LY',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B35E8),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B35E8),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _themeMode,
      home: !_isReady
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            )
          : _initialStudent != null
              ? HomeScreen(
                  student: _initialStudent,
                  toggleTheme: toggleTheme,
                  toggleLanguage: toggleLanguage,
                  isArabic: isArabic,
                )
              : WelcomeScreen(
                  toggleTheme: toggleTheme,
                  isArabic: isArabic,
                  toggleLanguage: toggleLanguage,
                ),
    );
  }
}

// WELCOME SCREEN

class WelcomeScreen extends StatelessWidget {
  final VoidCallback toggleTheme;
  final bool isArabic;
  final VoidCallback toggleLanguage;

  const WelcomeScreen({
    super.key,
    required this.toggleTheme,
    required this.isArabic,
    required this.toggleLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              onPressed: toggleLanguage,
              icon: const Icon(Icons.language),
              tooltip: isArabic ? 'English' : 'العربية',
            ),
            IconButton(
              onPressed: toggleTheme,
              icon: const Icon(Icons.brightness_6),
              tooltip: isArabic ? 'تغيير المظهر' : 'Change theme',
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.directions_car_filled,
                      size: 100,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'WASA3LY',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 55),
                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LoginScreen(
                                toggleTheme: toggleTheme,
                                toggleLanguage: toggleLanguage,
                                isArabic: isArabic,
                                onLoginSuccess: (student) {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => HomeScreen(
                                        student: student,
                                        toggleTheme: toggleTheme,
                                        toggleLanguage: toggleLanguage,
                                        isArabic: isArabic,
                                      ),
                                    ),
                                    (route) => false,
                                  );
                                },
                              ),
                            ),
                          );
                        },
                        child: Text(
                          isArabic ? 'تسجيل الدخول' : 'Sign In',
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 55,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RegisterScreen(
                                toggleTheme: toggleTheme,
                                toggleLanguage: toggleLanguage,
                                isArabic: isArabic,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          isArabic ? 'إنشاء حساب' : 'Create Account',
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

// REGISTRATION SCREEN

class RegisterScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final VoidCallback toggleLanguage;
  final bool isArabic;

  const RegisterScreen({
    super.key,
    required this.toggleTheme,
    required this.toggleLanguage,
    required this.isArabic,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final idController = TextEditingController();
  final lettersController = TextEditingController();
  final numbersController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isSaving = false;
  late bool isArabic;

  @override
  void initState() {
    super.initState();
    isArabic = widget.isArabic;
  }

  void changeLanguage() {
    setState(() {
      isArabic = !isArabic;
    });
    widget.toggleLanguage();
  }

  Future<void> registerStudent() async {
    final id = idController.text.trim();
    final letters = lettersController.text.trim().toUpperCase();
    final numbers = numbersController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (id.isEmpty ||
        letters.isEmpty ||
        numbers.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      showMessage(
        isArabic
            ? 'يرجى ملء جميع الحقول.'
            : 'Please complete all fields.',
      );
      return;
    }

    if (password.length < 6) {
      showMessage(
        isArabic
            ? 'يجب أن تكون كلمة المرور 6 أحرف على الأقل.'
            : 'Password must be at least 6 characters.',
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final existingStudent =
          await DatabaseHelper.instance.getStudentById(id);

      if (existingStudent != null) {
        showMessage(
          isArabic
              ? 'هذا الرقم الجامعي مسجل بالفعل.'
              : 'This University ID is already registered.',
        );
        setState(() => isSaving = false);
        return;
      }

      final user = await AuthService().register(email, password);

      if (user == null) {
        throw Exception('Supabase registration returned no user.');
      }

      if (!mounted) return;

      final student = Student(
        id: id,
        plate: '$letters$numbers',
        uid: user.id,
      );

      await SupabaseService.addVehicle(student.plate);
      await DatabaseHelper.instance.insertStudent(student);

      if (!mounted) return;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('keepSignedIn', true);

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(
            student: student,
            toggleTheme: widget.toggleTheme,
            toggleLanguage: widget.toggleLanguage,
            isArabic: isArabic,
          ),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      print('FULL REGISTRATION ERROR: $error');

      showMessage('Registration error: $error');

      setState(() => isSaving = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    idController.dispose();
    lettersController.dispose();
    numbersController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    Widget sectionLabel(String text) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      );
    }

    InputDecoration fieldDecoration({
      required String hint,
      required IconData icon,
    }) {
      return InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: colors.surfaceContainerHighest.withOpacity(0.35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      );
    }

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'WASA3LY',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              onPressed: changeLanguage,
              icon: const Icon(Icons.language),
              tooltip: isArabic ? 'English' : 'العربية',
            ),
            IconButton(
              onPressed: widget.toggleTheme,
              icon: const Icon(Icons.brightness_6),
              tooltip: isArabic ? 'تغيير المظهر' : 'Toggle dark mode',
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.directions_car_filled_rounded,
                      size: 64,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isArabic ? 'إنشاء حساب جديد' : 'Create Your Account',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isArabic
                          ? 'أدخل بياناتك الجامعية وبيانات سيارتك للمتابعة.'
                          : 'Enter your university and vehicle details to get started.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 28),
                    Card(
                      elevation: 0,
                      color: colors.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: colors.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              isArabic ? 'بيانات الحساب' : 'Account Details',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 18),
                            sectionLabel(
                              isArabic ? 'البريد الإلكتروني' : 'Email Address',
                            ),
                            TextField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: fieldDecoration(
                                hint: isArabic
                                    ? 'أدخل بريدك الإلكتروني'
                                    : 'Enter your email',
                                icon: Icons.email_outlined,
                              ),
                            ),
                            const SizedBox(height: 16),
                            sectionLabel(
                              isArabic ? 'كلمة المرور' : 'Password',
                            ),
                            TextField(
                              controller: passwordController,
                              obscureText: true,
                              decoration: fieldDecoration(
                                hint: isArabic
                                    ? 'أدخل كلمة المرور'
                                    : 'Enter your password',
                                icon: Icons.lock_outline,
                              ),
                            ),
                            const SizedBox(height: 16),
                            sectionLabel(
                              isArabic ? 'الرقم الجامعي' : 'University ID',
                            ),
                            TextField(
                              controller: idController,
                              keyboardType: TextInputType.number,
                              decoration: fieldDecoration(
                                hint: isArabic
                                    ? 'أدخل رقمك الجامعي'
                                    : 'Enter your university ID',
                                icon: Icons.school_outlined,
                              ),
                            ),
                            const SizedBox(height: 26),
                            Divider(color: colors.outlineVariant),
                            const SizedBox(height: 12),
                            Text(
                              isArabic ? 'بيانات السيارة' : 'Vehicle Information',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 18),
                            sectionLabel(
                              isArabic ? 'حروف اللوحة' : 'Plate Letters',
                            ),
                            TextField(
                              controller: lettersController,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[\u0621-\u064A]'),
                                ),
                              ],
                              decoration: fieldDecoration(
                                hint: 'مثال: سمن',
                                icon: Icons.directions_car_outlined,
                              ),
                            ),
                            const SizedBox(height: 16),
                            sectionLabel(
                              isArabic ? 'أرقام اللوحة' : 'Plate Numbers',
                            ),
                            TextField(
                              controller: numbersController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9\u0660-\u0669]'),
                                ),
                              ],
                              decoration: fieldDecoration(
                                hint: isArabic ? 'مثال: ١٢٣٤' : 'Example: 1234',
                                icon: Icons.pin_outlined,
                              ),
                            ),
                            const SizedBox(height: 26),
                            SizedBox(
                              height: 54,
                              child: FilledButton(
                                onPressed: isSaving ? null : registerStudent,
                                child: isSaving
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(
                                        isArabic
                                            ? 'تسجيل ومتابعة'
                                            : 'Register & Continue',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LoginScreen(
                              toggleTheme: widget.toggleTheme,
                              toggleLanguage: widget.toggleLanguage,
                              isArabic: isArabic,
                              onLoginSuccess: (student) {
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => HomeScreen(
                                      student: student,
                                      toggleTheme: widget.toggleTheme,
                                      toggleLanguage: widget.toggleLanguage,
                                      isArabic: isArabic,
                                    ),
                                  ),
                                  (route) => false,
                                );
                              },
                            ),
                          ),
                        );
                      },
                      child: Text(
                        isArabic
                            ? 'لديك حساب بالفعل؟ تسجيل الدخول'
                            : 'Already have an account? Sign in',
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

// HOME SCREEN

class HomeScreen extends StatefulWidget {
  final Student? student;
  final VoidCallback toggleTheme;
  final VoidCallback toggleLanguage;
  final bool isArabic;

  const HomeScreen({
    super.key,
    this.student,
    required this.toggleTheme,
    required this.toggleLanguage,
    required this.isArabic,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late bool isArabic;

  bool isLoggingOut = false;
  bool isSearching = false;

  List<Student> myVehicles = [];
  bool isLoadingVehicles = true;

  final TextEditingController lettersController = TextEditingController();
  final TextEditingController numbersController = TextEditingController();

  Student? foundStudent;
  String? searchMessage;

  @override
  void initState() {
    super.initState();
    isArabic = widget.isArabic;
    loadMyVehicles();
  }

  @override
  void dispose() {
    lettersController.dispose();
    numbersController.dispose();
    super.dispose();
  }

  void changeLanguage() {
    setState(() {
      isArabic = !isArabic;
    });
    widget.toggleLanguage();
  }

  Future<void> loadMyVehicles() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      if (!mounted) return;
      setState(() => isLoadingVehicles = false);
      return;
    }

    try {
      final vehicles = await SupabaseService.getMyVehicles();

      final loadedVehicles = vehicles.map((vehicle) {
        return Student(
          id: widget.student?.id ?? '',
          plate: vehicle['plate'] as String,
          uid: user.id,
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        myVehicles = loadedVehicles;
        isLoadingVehicles = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => isLoadingVehicles = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تعذر تحميل السيارات.'
                : 'Could not load your vehicles.',
          ),
        ),
      );
    }
  }

  Future<void> searchVehicle() async {
    final letters = lettersController.text.trim();
    final numbers = numbersController.text.trim();

    if (letters.isEmpty || numbers.isEmpty) {
      setState(() {
        searchMessage = isArabic
            ? 'من فضلك أدخل حروف وأرقام اللوحة.'
            : 'Please enter both plate letters and numbers.';
        foundStudent = null;
      });
      return;
    }

    setState(() {
      isSearching = true;
      searchMessage = null;
      foundStudent = null;
    });

    try {
      final plate = '$letters$numbers';
      print('SEARCH BUTTON PRESSED');
      print('CALLING SUPABASE SERVICE NOW');

      final result = await SupabaseService.searchVehicle(plate);

      if (!mounted) return;

      final student = result == null
          ? null
          : Student(id: '', plate: result['plate'] as String);

      setState(() {
        foundStudent = student;
        searchMessage = student == null
            ? (isArabic
                ? 'لم يتم العثور على سيارة بهذه اللوحة.'
                : 'No vehicle found with this plate.')
            : (isArabic
                ? 'تم العثور على السيارة!'
                : 'Vehicle found!');
        isSearching = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        searchMessage = isArabic
            ? 'حدث خطأ أثناء البحث.'
            : 'An error occurred while searching.';
        isSearching = false;
      });
    }
  }

  Future<void> openChatWithOwner() async {
    if (foundStudent == null) return;

    try {
      final conversationId =
          await SupabaseService.startConversation(foundStudent!.plate);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatScreen(
            ownerName: isArabic ? 'مالك السيارة' : 'Vehicle Owner',
            isArabic: isArabic,
            conversationId: conversationId,
            isRequester: true,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تعذر بدء المحادثة. قد تكون هذه سيارتك.'
                : 'Could not start chat. This may be your own vehicle.',
          ),
        ),
      );
    }
  }

  Future<void> openGoogleMaps() async {
    try {
      await GoogleMapsService.searchLocation(
        'University of East London Egypt',
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تعذر فتح خرائط جوجل'
                : 'Could not open Google Maps',
          ),
        ),
      );
    }
  }

  Future<void> logout() async {
    setState(() {
      isLoggingOut = true;
    });

    try {
      await AuthService().logout();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('keepSignedIn', false);

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => WelcomeScreen(
            toggleTheme: widget.toggleTheme,
            toggleLanguage: widget.toggleLanguage,
            isArabic: isArabic,
          ),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تعذر تسجيل الخروج. حاول مرة أخرى.'
                : 'Could not log out. Please try again.',
          ),
        ),
      );

      setState(() {
        isLoggingOut = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text(
            'WASA3LY',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          // HOME SCREEN ACTIONS
          actions: [
            // GOOGLE MAPS
            IconButton(
              tooltip: isArabic ? 'خرائط جوجل' : 'Google Maps',
              icon: const Icon(Icons.map_outlined),
              onPressed: openGoogleMaps,
            ),

            // INBOX
            IconButton(
              tooltip: isArabic ? 'رسائلي' : 'Inbox',
              icon: const Icon(Icons.inbox_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => InboxScreen(
                      isArabic: isArabic,
                    ),
                  ),
                );
              },
            ),

            // LANGUAGE
            IconButton(
              onPressed: changeLanguage,
              icon: const Icon(Icons.language),
              tooltip: isArabic ? 'English' : 'العربية',
            ),

            // THEME
            IconButton(
              onPressed: widget.toggleTheme,
              icon: const Icon(Icons.brightness_6),
              tooltip: isArabic ? 'تغيير المظهر' : 'Change theme',
            ),

            // LOGOUT
            IconButton(
              onPressed: isLoggingOut ? null : logout,
              icon: const Icon(Icons.logout),
              tooltip: isArabic ? 'تسجيل الخروج' : 'Log out',
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            children: [
              // MY VEHICLES
              Text(
                isArabic ? 'سياراتي' : 'My Vehicles',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              if (isLoadingVehicles)
                const Center(child: CircularProgressIndicator())
              else if (myVehicles.isEmpty)
                Text(
                  isArabic
                      ? 'لا توجد سيارات مسجلة.'
                      : 'No registered vehicles yet.',
                )
              else
                ...myVehicles.map(
                  (vehicle) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.directions_car),
                      title: Text(vehicle.plate),
                      subtitle: Text(
                        isArabic
                            ? 'سيارتك المسجلة'
                            : 'Your registered vehicle',
                      ),
                    ),
                  ),
                ),

              ElevatedButton.icon(
                onPressed: () async {
                  final currentStudent = widget.student ??
                      (myVehicles.isNotEmpty ? myVehicles.first : null);

                  if (currentStudent == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please register a vehicle first.'),
                      ),
                    );
                    return;
                  }

                  final added = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddVehicleScreen(
                        student: currentStudent,
                        toggleTheme: widget.toggleTheme,
                        toggleLanguage: widget.toggleLanguage,
                        isArabic: isArabic,
                      ),
                    ),
                  );

                  if (added == true) {
                    await loadMyVehicles();
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(
                  isArabic ? 'إضافة سيارة أخرى' : 'Register Another Vehicle',
                ),
              ),

              const SizedBox(height: 30),

              // FIND A VEHICLE
              Text(
                isArabic ? 'ابحث عن سيارة' : 'Find a Vehicle',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isArabic
                    ? 'أدخل رقم لوحة السيارة للبحث عن صاحبها.'
                    : 'Enter the vehicle plate to search for its owner.',
              ),
              const SizedBox(height: 25),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isArabic ? 'حروف اللوحة' : 'Plate Letters',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: lettersController,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        decoration: const InputDecoration(
                          hintText: 'مثال: س م ن',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        isArabic ? 'أرقام اللوحة' : 'Plate Numbers',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: numbersController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          hintText: isArabic ? 'مثال: ١٢٣٤' : 'Example: 1234',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 22),
                      ElevatedButton.icon(
                        onPressed: isSearching ? null : searchVehicle,
                        icon: const Icon(Icons.search),
                        label: Text(isArabic ? 'بحث' : 'Search'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              if (isSearching)
                const Center(child: CircularProgressIndicator()),

              if (searchMessage != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Icon(
                          foundStudent == null
                              ? Icons.info_outline
                              : Icons.check_circle_outline,
                          size: 40,
                          color: foundStudent == null
                              ? colors.error
                              : colors.primary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          searchMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (foundStudent != null) ...[
                          const SizedBox(height: 15),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: openChatWithOwner,
                              icon: const Icon(Icons.chat),
                              label: Text(
                                isArabic
                                    ? 'محادثة مالك السيارة'
                                    : 'Chat with Owner',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

              if (isLoggingOut)
                const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }
}

// ADD VEHICLE SCREEN

class AddVehicleScreen extends StatefulWidget {
  final Student student;
  final VoidCallback toggleTheme;
  final VoidCallback toggleLanguage;
  final bool isArabic;

  const AddVehicleScreen({
    super.key,
    required this.student,
    required this.toggleTheme,
    required this.toggleLanguage,
    required this.isArabic,
  });

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final lettersController = TextEditingController();
  final numbersController = TextEditingController();

  bool isSaving = false;

  Future<void> saveVehicle() async {
    final letters = lettersController.text.trim().toUpperCase();
    final numbers = numbersController.text.trim();

    if (letters.isEmpty || numbers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isArabic
                ? 'يرجى إدخال حروف وأرقام اللوحة.'
                : 'Please enter plate letters and numbers.',
          ),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final plate = '$letters$numbers';
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        throw Exception('Please log in first.');
      }

      final vehicle = Student(
        id: widget.student.id,
        plate: plate,
        uid: user.id,
      );

      await SupabaseService.addVehicle(plate);
      await DatabaseHelper.instance.insertStudent(vehicle);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isArabic
                ? 'تعذر تسجيل السيارة. قد تكون اللوحة مسجلة بالفعل.'
                : 'Could not register vehicle. The plate may already be registered.',
          ),
        ),
      );

      setState(() => isSaving = false);
    }
  }

  @override
  void dispose() {
    lettersController.dispose();
    numbersController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = widget.isArabic;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isArabic ? 'إضافة سيارة' : 'Add Vehicle'),
          actions: [
            IconButton(
              onPressed: widget.toggleLanguage,
              icon: const Icon(Icons.language),
            ),
            IconButton(
              onPressed: widget.toggleTheme,
              icon: const Icon(Icons.brightness_6),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isArabic ? 'بيانات السيارة الجديدة' : 'New Vehicle Details',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),

              TextField(
                controller: lettersController,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'[\u0621-\u064A]'),
                  ),
                ],
                decoration: InputDecoration(
                  labelText: isArabic ? 'حروف اللوحة' : 'Plate Letters',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),

              TextField(
                controller: numbersController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'[0-9\u0660-\u0669]'),
                  ),
                ],
                decoration: InputDecoration(
                  labelText: isArabic ? 'أرقام اللوحة' : 'Plate Numbers',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: isSaving ? null : saveVehicle,
                child: isSaving
                    ? const CircularProgressIndicator()
                    : Text(isArabic ? 'حفظ السيارة' : 'Save Vehicle'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}