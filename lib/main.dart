import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAuth.instance.setLanguageCode('en');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mindful Mate',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5A6657)),
        scaffoldBackgroundColor: const Color(0xFFF8F8F6),
        fontFamily: 'PlayfairDisplay',
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const LoginPage();
        }
        return const EmotionalCheckInPage();
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _handleSignIn() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError("Please enter both email and password.");
      return;
    }
    try {
      await _authService.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'invalid-email':
          message = 'The email address is badly formatted.';
          break;
        case 'user-not-found':
        case 'invalid-credential':
           message = 'No user found for that email or password.';
           break;
        case 'wrong-password':
          message = 'Incorrect password. Please try again.';
          break;
        default:
          message = 'An unknown error occurred. Please try again.';
      }
      _showError(message);
    } catch (e) {
      _showError('An unexpected error occurred.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.favorite_border, color: Color(0xFF5A6657), size: 32),
                const SizedBox(height: 16),
                const Text('MindfulMate', style: TextStyle(fontSize: 28)),
                const SizedBox(height: 16),
                const Text(
                  'A quiet space to check in with yourself. Share a moment of your day.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54, fontFamily: 'sans-serif'),
                ),
                const SizedBox(height: 50),
                Container(
                  padding: const EdgeInsets.all(32.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.arrow_forward_rounded, color: Color(0xFF5A6657), size: 28),
                      const SizedBox(height: 16),
                      const Text('Welcome back', style: TextStyle(fontSize: 24)),
                      const SizedBox(height: 8),
                      const Text(
                        'Sign in to continue your journey.',
                        style: TextStyle(fontSize: 14, color: Colors.black54, fontFamily: 'sans-serif'),
                      ),
                      const SizedBox(height: 32),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'EMAIL ADDRESS',
                          style: TextStyle(fontSize: 12, color: Colors.black54, letterSpacing: 1.2, fontFamily: 'sans-serif'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          hintText: 'name@email.com',
                          hintStyle: TextStyle(color: Colors.grey[400], fontFamily: 'sans-serif'),
                          prefixIcon: Icon(Icons.mail_outline, color: Colors.grey[400]),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 24),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'PASSWORD',
                          style: TextStyle(fontSize: 12, color: Colors.black54, letterSpacing: 1.2, fontFamily: 'sans-serif'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          hintText: 'must be 6 characters',
                          hintStyle: TextStyle(color: Colors.grey[400], fontFamily: 'sans-serif'),
                          prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[400]),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _handleSignIn,
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: const Color(0xFF5A6657),
                          shape: const StadiumBorder(),
                          minimumSize: const Size(double.infinity, 50),
                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'sans-serif'),
                        ),
                        child: const Text('Sign In'),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account?", style: TextStyle(fontFamily: 'sans-serif')),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SignUpPage()));
                            },
                            child: const Text('Sign up', style: TextStyle(color: Color(0xFF5A6657), fontWeight: FontWeight.bold, fontFamily: 'sans-serif')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                const Text(
                  'STUDENT EMOTIONAL CHECK-IN ASSISTANT',
                  style: TextStyle(fontSize: 10, color: Colors.black38, letterSpacing: 1.5, fontFamily: 'sans-serif'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _handleSignUp() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError("Please enter both email and password.");
      return;
    }
    try {
      await _authService.createUserWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'weak-password':
          message = 'The password provided is too weak.';
          break;
        case 'email-already-in-use':
          message = 'An account already exists for that email.';
          break;
        case 'invalid-email':
          message = 'The email address is badly formatted.';
          break;
        default:
          message = 'An unknown error occurred. Please try again.';
      }
      _showError(message);
    } catch (e) {
      _showError('An unexpected error occurred.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.favorite_border, color: Color(0xFF5A6657), size: 32),
                const SizedBox(height: 16),
                const Text('MindfulMate', style: TextStyle(fontSize: 28)),
                const SizedBox(height: 16),
                const Text(
                  'Create your account to start your journey.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54, fontFamily: 'sans-serif'),
                ),
                const SizedBox(height: 50),
                Container(
                  padding: const EdgeInsets.all(32.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.person_add_outlined, color: Color(0xFF5A6657), size: 28),
                      const SizedBox(height: 16),
                      const Text('Join us', style: TextStyle(fontSize: 24)),
                      const SizedBox(height: 32),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'EMAIL ADDRESS',
                          style: TextStyle(fontSize: 12, color: Colors.black54, letterSpacing: 1.2, fontFamily: 'sans-serif'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          hintText: 'name@email.com',
                          hintStyle: TextStyle(color: Colors.grey[400], fontFamily: 'sans-serif'),
                          prefixIcon: Icon(Icons.mail_outline, color: Colors.grey[400]),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 24),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'PASSWORD',
                          style: TextStyle(fontSize: 12, color: Colors.black54, letterSpacing: 1.2, fontFamily: 'sans-serif'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          hintText: 'must be 6 characters',
                          hintStyle: TextStyle(color: Colors.grey[400], fontFamily: 'sans-serif'),
                          prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[400]),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _handleSignUp,
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: const Color(0xFF5A6657),
                          shape: const StadiumBorder(),
                          minimumSize: const Size(double.infinity, 50),
                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'sans-serif'),
                        ),
                        child: const Text('Sign Up'),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Already have an account?", style: TextStyle(fontFamily: 'sans-serif')),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            child: const Text('Sign in', style: TextStyle(color: Color(0xFF5A6657), fontWeight: FontWeight.bold, fontFamily: 'sans-serif')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                const Text(
                  'STUDENT EMOTIONAL CHECK-IN ASSISTANT',
                  style: TextStyle(fontSize: 10, color: Colors.black38, letterSpacing: 1.5, fontFamily: 'sans-serif'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> createUserWithEmailAndPassword({required String email, required String password}) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    return credential.user;
  }

  Future<User?> signInWithEmailAndPassword({required String email, required String password}) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return credential.user;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}

class EmotionalCheckInPage extends StatefulWidget {
  const EmotionalCheckInPage({super.key});

  @override
  State<EmotionalCheckInPage> createState() => _EmotionalCheckInPageState();
}

class _EmotionalCheckInPageState extends State<EmotionalCheckInPage> {
  final _sentenceController = TextEditingController();
  final _moodController = TextEditingController();
  bool _isLoading = false;

  final String _apiKey = const String.fromEnvironment('API_KEY');
  final _db = FirebaseFirestore.instance;
  final _authService = AuthService();

  Future<void> _analyzeEmotionalTone() async {
    if (_sentenceController.text.isEmpty || _moodController.text.isEmpty) {
       _showResultDialog("Error", "Please fill out both fields.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    if (_apiKey.isEmpty) {
      _showResultDialog("Error", "API key is not configured. Please see setup instructions.");
       setState(() {
        _isLoading = false;
      });
      return;
    }

    final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);
    final prompt = '''
    You are a student emotional check-in assistant with a high degree of emotional intelligence.
    Analyze the emotional tone and classify the stress level as Calm, Mild Stress, or High Stress.
    Based on the user's input, respond with a thoughtful, gentle, and encouraging message that is 2 to 3 sentences long.
    Your message should validate their feelings and offer a moment of quiet support.
    Do NOT give medical advice.
    User input:
    Sentence: "${_sentenceController.text}"
    Mood word: "${_moodController.text}"

    Output format:
    Stress Level: [Your classification]
    Supportive Message: [Your supportive message]
    ''';


    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? "Error: Could not get a response from the AI.";

      String parsedStressLevel = "Parsing Error";
      String parsedSupportiveMessage = text;
      final lines = text.split('\n');
      if (lines.length >= 2 && lines[0].startsWith('Stress Level:') && lines[1].startsWith('Supportive Message:')) {
        parsedStressLevel = lines[0].replaceFirst('Stress Level: ', '').trim();
        parsedSupportiveMessage = lines[1].replaceFirst('Supportive Message: ', '').trim();

        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await _db.collection('checkins').add({
            'userId': user.uid,
            'sentence': _sentenceController.text,
            'mood': _moodController.text,
            'stressLevel': parsedStressLevel,
            'supportiveMessage': parsedSupportiveMessage,
            'timestamp': FieldValue.serverTimestamp(),
          });
        }
      }
      
      _showResultDialog(parsedStressLevel, parsedSupportiveMessage);

    } catch (e) {
      _showResultDialog("Error", "An error occurred: ${e.toString()}");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showResultDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF8F8F6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontFamily: 'PlayfairDisplay')),
        content: Text(message, style: const TextStyle(fontFamily: 'sans-serif')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK', style: TextStyle(color: Color(0xFF5A6657), fontWeight: FontWeight.bold, fontFamily: 'sans-serif')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                     IconButton(
                      icon: const Icon(Icons.history, color: Color(0xFF5A6657)),
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const HistoryPage()));
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Color(0xFF5A6657)),
                      onPressed: () => _authService.signOut(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                if (user != null)
                  StreamBuilder<QuerySnapshot>(
                    stream: _db.collection('checkins').where('userId', isEqualTo: user.uid).limit(1).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data!.docs.isEmpty) {
                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 32),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5A6657).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF5A6657).withOpacity(0.2)),
                          ),
                          child: const Column(
                            children: [
                              Text(
                                'Welcome to MindfulMate',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF5A6657)),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "We're so glad you're here. This is your personal space to reflect and check in. Try your first emotional check-in below!",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 14, color: Colors.black87, fontFamily: 'sans-serif'),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF5A6657),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.favorite, color: Color(0xFFF8F8F6), size: 24),
                ),
                const SizedBox(height: 24),
                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(fontSize: 36, color: Colors.black, fontFamily: 'PlayfairDisplay'),
                    children: [
                      TextSpan(text: 'How are you '),
                      TextSpan(
                        text: 'really',
                        style: TextStyle(fontStyle: FontStyle.italic),
                      ),
                      TextSpan(text: '?'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'A quiet space to check in with yourself. Share a moment of your day.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54, fontFamily: 'sans-serif'),
                ),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOUR DAY IN A SENTENCE',
                        style: TextStyle(fontSize: 12, color: Colors.black54, letterSpacing: 1.2, fontWeight: FontWeight.bold, fontFamily: 'sans-serif'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _sentenceController,
                        decoration: InputDecoration(
                          hintText: 'e.g., I spent the whole afternoon in the library finishing my essay.',
                          hintStyle: TextStyle(color: Colors.grey[400], fontFamily: 'sans-serif'),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        enabled: !_isLoading,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'YOUR MOOD IN A WORD',
                        style: TextStyle(fontSize: 12, color: Colors.black54, letterSpacing: 1.2, fontWeight: FontWeight.bold, fontFamily: 'sans-serif'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _moodController,
                        decoration: InputDecoration(
                          hintText: 'e.g., Tired, Hopeful, Overwhelmed',
                          hintStyle: TextStyle(color: Colors.grey[400], fontFamily: 'sans-serif'),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        enabled: !_isLoading,
                      ),
                      const SizedBox(height: 32),
                      Center(
                        child: _isLoading
                            ? const CircularProgressIndicator()
                            : ElevatedButton.icon(
                                icon: const Icon(Icons.send_rounded, size: 18),
                                label: const Text('Check In'),
                                onPressed: _analyzeEmotionalTone,
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor: const Color(0xFF5A6657),
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'sans-serif'),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                const Text(
                  'STUDENT EMOTIONAL CHECK-IN ASSISTANT',
                  style: TextStyle(fontSize: 10, color: Colors.black38, letterSpacing: 1.5, fontFamily: 'sans-serif'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _sentenceController.dispose();
    _moodController.dispose();
    super.dispose();
  }
}


class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final _db = FirebaseFirestore.instance;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F6),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    Text('History', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontFamily: 'PlayfairDisplay')),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: user == null
                    ? const Center(child: Text("Please log in to see your history."))
                    : StreamBuilder<QuerySnapshot>(
                        stream: _db
                            .collection('checkins')
                            .where('userId', isEqualTo: user.uid)
                            .snapshots(), // REMOVED .orderBy(...)
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (snapshot.hasError) {
                            // NEW: Better error display
                            return Center(child: Text("An error occurred loading history. Please try again later.\nError: ${snapshot.error}"));
                          }
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return const Center(child: Text('No history found.'));
                          }

                          final docs = snapshot.data!.docs;
                          
                          // NEW: Sort the documents on the client-side
                          docs.sort((a, b) {
                            final aTimestamp = a.get('timestamp') as Timestamp?;
                            final bTimestamp = b.get('timestamp') as Timestamp?;
                            if (aTimestamp == null) return 1;
                            if (bTimestamp == null) return -1;
                            return bTimestamp.compareTo(aTimestamp); // Descending order
                          });

                          return ListView.builder(
                            itemCount: docs.length,
                            itemBuilder: (context, index) {
                              final data = docs[index].data() as Map<String, dynamic>;
                              final docId = docs[index].id;
                              return HistoryCard(data: data, documentId: docId);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HistoryCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String documentId;
  const HistoryCard({super.key, required this.data, required this.documentId});

  void _deleteCheckIn(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF8F8F6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Confirm Delete", style: TextStyle(fontFamily: 'PlayfairDisplay')),
          content: const Text("Are you sure you want to permanently delete this entry?", style: TextStyle(fontFamily: 'sans-serif')),
          actions: <Widget>[
            TextButton(
              child: const Text("Cancel", style: TextStyle(color: Color(0xFF5A6657), fontWeight: FontWeight.bold, fontFamily: 'sans-serif')),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text("Delete", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontFamily: 'sans-serif')),
              onPressed: () {
                FirebaseFirestore.instance.collection('checkins').doc(documentId).delete();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final timestamp = data['timestamp'] as Timestamp?;
    String formattedDate = 'Date not available';
    if (timestamp != null) {
      formattedDate = DateFormat.yMMMd().add_jms().format(timestamp.toDate());
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.black.withOpacity(0.05)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Expanded(
                   child: Text(
                    '${data['sentence'] ?? 'N/A'}',
                    style: const TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 18, fontStyle: FontStyle.italic),
                  ),
                 ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(Icons.close_rounded, color: Colors.grey[300], size: 20),
                  onPressed: () => _deleteCheckIn(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildTag('MOOD: ${data['mood']?.toString().toUpperCase() ?? 'N/A'}'),
                const SizedBox(width: 8),
                _buildTag('STRESS: ${data['stressLevel']?.toString().toUpperCase() ?? 'N/A'}'),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              data['supportiveMessage'] ?? 'N/A', 
              style: const TextStyle(fontFamily: 'sans-serif', fontSize: 14, color: Colors.black87, height: 1.5)
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                formattedDate, 
                style: const TextStyle(fontFamily: 'sans-serif', fontSize: 10, color: Colors.black26, letterSpacing: 0.5)
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF5A6657).withOpacity(0.08),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(fontFamily: 'sans-serif', fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF5A6657), letterSpacing: 0.5),
      ),
    );
  }
}
