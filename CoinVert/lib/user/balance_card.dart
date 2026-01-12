// import 'package:flutter/material.dart';

// class BalanceCard extends StatelessWidget {
//   final double balance;
//   final String currency;

//   const BalanceCard({
//     super.key,
//     required this.balance,
//     required this.currency,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.black,
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: Colors.yellow, width: 1.2),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Wallet Balance",
//             style: TextStyle(
//               fontSize: 16,
//               color: Colors.white70,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             "$currency ${balance.toStringAsFixed(2)}",
//             style: const TextStyle(
//               fontSize: 32,
//               fontWeight: FontWeight.bold,
//               color: Colors.yellow,
//             ),
//           ),
//           const SizedBox(height: 5),
//           const Text(
//             "Updated just now",
//             style: TextStyle(
//               fontSize: 12,
//               color: Colors.white38,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
