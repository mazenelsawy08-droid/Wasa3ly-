

import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';
import 'login_screen.dart';
import 'supabase_service.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  print('FIREBASE CONNECTED SUCCESSFULLY!');

  // Initialize Supabase
  await Supabase.initialize(
  url: 'https://vpdnjraicgunruqnxnxz.supabase.co',
  publishableKey: 'sb_publishable_E_Gfu_4BE8gWa09NUkfl8g_jvCw4hg3',
  accessToken: () async {
    final token =
        await FirebaseAuth.instance.currentUser?.getIdToken();
    return token;
  },
);

  print('SUPABASE CONNECTED SUCCESSFULLY!');

  runApp(const Wasa3lyApp());
}

// MAIN APPLICATION + DARK MODE


 // MAIN APPLICATION + DARK MODE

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
    final user = FirebaseAuth.instance.currentUser;

    if (keepSignedIn && user != null) {
      student = await DatabaseHelper.instance.getStudentByUid(user.uid);

      if (student == null) {
        await FirebaseAuth.instance.signOut();
      }
    } else if (user != null) {
      await FirebaseAuth.instance.signOut();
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
      textDirection:
          isArabic ? TextDirection.rtl : TextDirection.ltr,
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
  // Text field controllers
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
    showMessage(isArabic
        ? 'يرجى ملء جميع الحقول.'
        : 'Please complete all fields.');
    return;
  }

  if (password.length < 6) {
    showMessage(isArabic
        ? 'يجب أن تكون كلمة المرور 6 أحرف على الأقل.'
        : 'Password must be at least 6 characters.');
    return;
  }

  setState(() => isSaving = true);

  try {
    final existingStudent =
        await DatabaseHelper.instance.getStudentById(id);

    if (existingStudent != null) {
      showMessage(isArabic
          ? 'هذا الرقم الجامعي مسجل بالفعل.'
          : 'This University ID is already registered.');
      setState(() => isSaving = false);
      return;
    }

    final user = await AuthService().register(email, password);

    if (!mounted) return;

    if (user == null) {
      showMessage(isArabic
          ? 'فشل التسجيل. تحقق من البيانات وحاول مرة أخرى.'
          : 'Registration failed. Please check your details.');
      setState(() => isSaving = false);
      return;
    }

    final student = Student(
      id: id,
      plate: '$letters$numbers',
      uid: user.uid,
    );

    // Save locally
    await DatabaseHelper.instance.insertStudent(student);

    // Save online in Supabase
    await SupabaseService.addVehicle(student.plate);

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

    showMessage(
      isArabic
          ? 'حدث خطأ أثناء التسجيل. تحقق من البيانات وحاول مرة أخرى.'
          : 'Registration error: $error',
    );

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
                    const SizedBox(height: 16),
                    Text(
                      isArabic ? 'مرحباً بك في WASA3LY' : 'Welcome to WASA3LY',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isArabic
                          ? 'سجل رقمك الجامعي وبيانات سيارتك للمتابعة.'
                          : 'Register your university ID and vehicle details to continue.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 35),

                    // EMAIL
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'البريد الإلكتروني' : 'Email Address',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // PASSWORD
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'كلمة المرور' : 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // UNIVERSITY ID
                    TextField(
                      controller: idController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'الرقم الجامعي' : 'University ID',
                        prefixIcon: const Icon(Icons.school_outlined),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ARABIC PLATE LETTERS ONLY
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
    hintText: isArabic ? 'مثال: سمن' : 'Example: سمن',
    border: const OutlineInputBorder(),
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
  inputFormatters: [
    FilteringTextInputFormatter.allow(
      RegExp(r'[\u0660-\u0669]'),
    ),
  ],
  decoration: InputDecoration(
    hintText: isArabic ? 'مثال: ١٢٣٤' : 'Example: ١٢٣٤',
    border: const OutlineInputBorder(),
  ),
),

// ARABIC-INDIC PLATE NUMBERS ONLY
TextField(
  controller: numbersController,
  keyboardType: TextInputType.number,
  inputFormatters: [
    FilteringTextInputFormatter.allow(
      RegExp(r'[\u0660-\u0669]'),
    ),
  ],
  decoration: InputDecoration(
    labelText: isArabic ? 'أرقام اللوحة' : 'Plate Numbers',
    prefixIcon: const Icon(Icons.pin_outlined),
    border: const OutlineInputBorder(),
  ),
),
                    const SizedBox(height: 28),

                    // REGISTER BUTTON
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : registerStudent,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isSaving
                            ? const CircularProgressIndicator()
                            : Text(
                                isArabic ? 'إنشاء حساب ومتابعة' : 'Register & Continue',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // LOGIN LINK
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
                            : 'Already have an account? Log in',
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

  final TextEditingController lettersController =
      TextEditingController();
  final TextEditingController numbersController =
      TextEditingController();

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
  final user = FirebaseAuth.instance.currentUser;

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
        uid: user.uid,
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
          actions: [
            IconButton(
              onPressed: changeLanguage,
              icon: const Icon(Icons.language),
              tooltip: isArabic ? 'English' : 'العربية',
            ),
            IconButton(
              onPressed: widget.toggleTheme,
              icon: const Icon(Icons.brightness_6),
              tooltip: isArabic ? 'تغيير المظهر' : 'Change theme',
            ),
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
              // MY VEHICLES SECTION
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
    isArabic ? 'لا توجد سيارات مسجلة.' : 'No registered vehicles yet.',
  )
else
  ...myVehicles.map(
    (vehicle) => Card(
      child: ListTile(
        leading: const Icon(Icons.directions_car),
        title: Text(vehicle.plate),
        subtitle: Text(
          isArabic ? 'سيارتك المسجلة' : 'Your registered vehicle',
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
                        decoration: InputDecoration(
                          hintText: isArabic
                              ? 'مثال: س م ن'
                              : 'Example: س م ن',
                          border: const OutlineInputBorder(),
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
                          hintText: isArabic ? 'مثال: 1234' : 'Example: 1234',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 22),
                      ElevatedButton.icon(
                        onPressed: isSearching ? null : searchVehicle,
                        icon: const Icon(Icons.search),
                        label: Text(
                          isArabic ? 'بحث' : 'Search',
                        ),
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

    final vehicle = Student(
      id: widget.student.id,
      plate: plate,
      uid: FirebaseAuth.instance.currentUser?.uid,
    );
print('ABOUT TO CALL SUPABASE');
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
