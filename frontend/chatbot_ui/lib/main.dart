
import 'package:flutter/material.dart';
import 'login_screen.dart';

void main() {
  runApp(const VazhiAI());
}

class VazhiAI extends StatelessWidget {
  const VazhiAI({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'login_screen.dart';

// void main() {
//   runApp(const VazhiAI());
// }

// class VazhiAI extends StatelessWidget {
//   const VazhiAI({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: LoginScreen(),
//     );
//   }
// }