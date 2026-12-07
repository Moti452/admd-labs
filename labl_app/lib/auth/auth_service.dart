import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

Future<void> signUp(String email, String pw) async {
  try {
    await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email.trim(), password: pw);
  } on FirebaseAuthException catch (e) {
    throw mapAuthError(e.code);
  }
}

Future<void> signIn(String email, String pw) async {
  try {
    await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email.trim(), password: pw);
  } on FirebaseAuthException catch (e) {
    throw mapAuthError(e.code);
  }
}

// GoogleSignIn.instance.initialize() e apelat o data in main
Future<UserCredential> signInWithGoogle() async {
  final account = await GoogleSignIn.instance.authenticate();
  final token = account.authentication.idToken;
  final cred = GoogleAuthProvider.credential(idToken: token);
  return FirebaseAuth.instance.signInWithCredential(cred);
}

// inchide ambele sesiuni, redirect-ul duce pe /login
Future<void> signOut() async {
  await GoogleSignIn.instance.signOut();
  await FirebaseAuth.instance.signOut();
}

// un mesaj per cod; la sign-in esuat un singur mesaj generic,
// ca sa nu aratam daca emailul exista sau nu
String mapAuthError(String code) => switch (code) {
      'invalid-email' => 'Adresa de email nu este validă.',
      'weak-password' => 'Parola trebuie să aibă cel puțin 6 caractere.',
      'email-already-in-use' => 'Nu am putut crea contul cu acest email.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' ||
      'user-disabled' =>
        'Email sau parolă incorectă.',
      'too-many-requests' => 'Prea multe încercări. Încearcă mai târziu.',
      'network-request-failed' => 'Fără conexiune la internet.',
      'operation-not-allowed' => 'Metoda de autentificare nu e activată.',
      _ => 'A apărut o eroare. Încearcă din nou.',
    };
