import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../auth/auth_service.dart';

// fara navigare manuala, dupa login redirect-ul muta userul pe /
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _isSignUp = false;
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on String catch (msg) {
      _error = msg;
    } on FirebaseAuthException catch (e) {
      _error = mapAuthError(e.code);
    } on GoogleSignInException catch (e) {
      // anulat de user, fara mesaj
      if (e.code != GoogleSignInExceptionCode.canceled) {
        _error = 'Autentificarea cu Google a eșuat.';
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  void _submit() {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Completează emailul și parola.');
      return;
    }
    _run(() => _isSignUp
        ? signUp(_email.text, _password.text)
        : signIn(_email.text, _password.text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isSignUp ? 'Creează cont' : 'Autentificare',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Parolă',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isSignUp ? 'Creează cont' : 'Intră în cont'),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                          _isSignUp = !_isSignUp;
                          _error = null;
                        }),
                child: Text(_isSignUp
                    ? 'Ai deja cont? Autentifică-te'
                    : 'Nu ai cont? Creează unul'),
              ),
              const Divider(height: 32),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _run(signInWithGoogle),
                icon: const Icon(Icons.login),
                label: const Text('Continuă cu Google'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
