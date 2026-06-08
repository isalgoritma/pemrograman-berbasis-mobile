import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () async {
        try {
          print("GOOGLE BUTTON CLICKED");

          final googleProvider = GoogleAuthProvider();

          googleProvider.setCustomParameters({
            'prompt': 'select_account',
          });

          final userCredential =
              await FirebaseAuth.instance.signInWithPopup(
            googleProvider,
          );

          print(
            "GOOGLE LOGIN WEB: ${userCredential.user?.email}",
          );

          print(
            "CURRENT USER: ${FirebaseAuth.instance.currentUser?.email}",
          );

        } catch (e, stackTrace) {
          print("GOOGLE ERROR: $e");
          print(stackTrace);

          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Google sign in failed: $e',
              ),
            ),
          );
        }
      },
      
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFFDDDDDD), width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'G',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4285F4),
            ),
          ),
          const SizedBox(width: 10),
          RichText(
            text: const TextSpan(
              text: 'Continue with ',
              style: TextStyle(color: Colors.black87, fontSize: 14),
              children: [
                TextSpan(
                  text: 'Google',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}