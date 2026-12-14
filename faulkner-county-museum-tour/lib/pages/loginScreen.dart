import 'package:faulkner_county_museum_tour/storage.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:faulkner_county_museum_tour/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _adminBoxController = TextEditingController();
  String? _errorMessage;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _adminBoxController.dispose();
    super.dispose();
  }

  void addAdmin(String email){
    Storage.data.addAdmin(email);
  }

  /// Asks first, since this replaces every room and artifact.
  Future<void> _loadContent() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Load museum content?'),
        content: const Text(
            'This replaces all rooms and artifacts with the tour from the docent handbook.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Load'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await Storage.appState!.loadMuseumContent();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Museum content loaded')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load content: $error')),
        );
      }
    }
  }

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        if(error.code == "invalid-credential"){
            try {
              final newCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: _emailController.text.trim(), password: _passwordController.text);
            } on FirebaseAuthException catch (createError){
              _errorMessage = createError.message ?? 'Unable to sign in.';
            }
          }
          else{
            _errorMessage = error.message ?? 'Unable to sign in.';
          }
        setState(() {
          
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = FirebaseAuth.instance.currentUser != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Moderator Sign In')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: signedIn
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Signed in as ${FirebaseAuth.instance.currentUser!.email ?? FirebaseAuth.instance.currentUser!.uid}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (mounted) setState(() {});
                      },
                      child: const Text('Sign Out'),
                    ),
                    if (Storage.data.isAdmin) ...[
                      const SizedBox(height: 24),
                      // fills Firestore with the museum's starting tour (lib/museumContent.dart)
                      OutlinedButton.icon(
                        key: const Key('load_content'),
                        icon: const Icon(Icons.museum_outlined),
                        label: const Text('Load museum content'),
                        onPressed: _loadContent,
                      ),
                    ],
                    if (Storage.data.isAdmin)
                      TextField(
                        controller: _adminBoxController,
                        decoration: const InputDecoration(labelText: 'Email of New Admin'),
                        onSubmitted: (_) => {
                          addAdmin(_adminBoxController.text.toLowerCase()),
                          _adminBoxController.text = "",
                        },
                      ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                      onSubmitted: (_) => _loading ? null : _signIn(),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: MuseumColors.muted),
                      ),
                    ],
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loading ? null : _signIn,
                      child: const Text('Sign In'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}