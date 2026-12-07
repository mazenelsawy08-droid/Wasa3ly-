

import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
    
  );
print('FIREBASE CONNECTED SUCCESSFULLY!');
  runApp(const Wasa3lyApp());
}

// MAIN APPLICATION + DARK MODE
class Wasa3lyApp extends StatefulWidget {
  const Wasa3lyApp({super.key});

  @override
  State<Wasa3lyApp> createState() => _Wasa3lyAppState();
}

class _Wasa3lyAppState extends State<Wasa3lyApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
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

      home: RegisterScreen(
        toggleTheme: toggleTheme,
      ),
    );
  }
}

// REGISTRATION SCREEN
class RegisterScreen extends StatefulWidget {
  final VoidCallback toggleTheme;

  const RegisterScreen({
    super.key,
    required this.toggleTheme,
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

  void openDashboard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(
          toggleTheme: widget.toggleTheme,
        ),
      ),
    );
  }
// Text field controllers


  Future<void> registerStudent() async {
    final id = idController.text.trim();
    final letters = lettersController.text.trim().toUpperCase();
    final numbers = numbersController.text.trim();

    if (id.isEmpty || letters.isEmpty || numbers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final student = Student(
      id: id,
      plate: '$letters$numbers',
    );

    try {
      final existingStudent =
          await DatabaseHelper.instance.getStudentById(id);

      if (existingStudent != null) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This University ID is already registered.'),
          ),
        );

        setState(() {
          isSaving = false;
        });
        return;
      }

      await DatabaseHelper.instance.insertStudent(student);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(
            student: student,
            toggleTheme: widget.toggleTheme,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );

      setState(() {
        isSaving = false;
      });
    }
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

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'WASA3LY',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: widget.toggleTheme,
            icon: const Icon(Icons.brightness_6),
            tooltip: 'Toggle dark mode',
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
                    'Welcome to WASA3LY',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Register your university ID and vehicle details to continue.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                  const SizedBox(height: 35),

// EMAIL FIELD
TextField(
  controller: emailController,
  keyboardType: TextInputType.emailAddress,
  decoration: const InputDecoration(
    labelText: 'Email Address',
    prefixIcon: Icon(Icons.email_outlined),
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 18),

// PASSWORD FIELD
TextField(
  controller: passwordController,
  obscureText: true,
  decoration: const InputDecoration(
    labelText: 'Password',
    prefixIcon: Icon(Icons.lock_outline),
    border: OutlineInputBorder(),
  ),
),

const SizedBox(height: 18),


                  TextField(
                    controller: idController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'University ID',
                      prefixIcon: Icon(Icons.school_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 18),

                  TextField(
                    controller: lettersController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Plate Letters',
                      prefixIcon: Icon(Icons.text_fields),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 18),

                  TextField(
                    controller: numbersController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Plate Numbers',
                      prefixIcon: Icon(Icons.pin_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 28),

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
                          : const Text(
                              'Register & Continue',
                              style: TextStyle(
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
    );
  }
}

// HOME SCREEN
class HomeScreen extends StatefulWidget {
  final Student? student;
  final VoidCallback toggleTheme;

  const HomeScreen({
    super.key,
   this.student,
     required this.toggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Student> students = [];

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  Future<void> loadStudents() async {
    final data = await DatabaseHelper.instance.getAllStudents();

    if (!mounted) return;

    setState(() {
      students = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'WASA3LY Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: widget.toggleTheme,
            icon: const Icon(Icons.brightness_6),
            tooltip: 'Toggle dark mode',
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 60,
                      color: colors.primary,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Registration Successful',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Your information has been saved successfully.',
                      textAlign: TextAlign.center,
                    ),

                    const Divider(height: 30),

                    ListTile(
                      leading: const Icon(Icons.school_outlined),
                      title: const Text('University ID'),
                      subtitle: Text(widget.student!.id),
                    ),

                    ListTile(
                      leading: const Icon(Icons.directions_car_outlined),
                      title: const Text('Vehicle Plate'),
                      subtitle: Text(widget.student!.plate),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              'Registered Students',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: students.isEmpty
                  ? const Center(
                      child: Text('No registered students yet.'),
                    )
                  : ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final student = students[index];

                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text('${index + 1}'),
                            ),
                            title: Text(
                              'Student ID: ${student.id}',
                            ),
                            subtitle: Text(
                              'Vehicle Plate: ${student.plate}',
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
