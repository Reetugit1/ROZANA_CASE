// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:animate_do/animate_do.dart';
// import 'package:intl/intl.dart';
// import '../providers/game_provider.dart';
// import '../widgets/casino_widgets.dart';
// import '../models/transaction_model.dart';
//
// class HistoryScreen extends StatefulWidget {
//   const HistoryScreen({super.key});
//
//   @override
//   State<HistoryScreen> createState() => _HistoryScreenState();
// }
//
// class _HistoryScreenState extends State<HistoryScreen>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//
//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 3, vsync: this);
//   }
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<GameProvider>(
//       builder: (context, gameProvider, child) {
//         return Scaffold(
//           body: CasinoBackground(
//             child: SafeArea(
//               child: Column(
//                 children: [
//                   // Header
//                   _buildHeader(context),
//
//                   // Stats cards
//                   _buildStatsCards(gameProvider),
//
//                   // Tab bar
//                   _buildTabBar(),
//
//                   // Tab content
//                   Expanded(
//                     child: TabBarView(
//                       controller: _tabController,
//                       children: [
//                         _buildAllTransactions(gameProvider),
//                         _buildRechargeHistory(gameProvider),
//                         _buildWinningsHistory(gameProvider),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildHeader(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       child: Row(
//         children: [
//           IconButton(
//             onPressed: () => Navigator.pop(context),
//             icon: const Icon(
//               Icons.arrow_back,
//               color: CasinoTheme.primaryGold,
//               size: 28,
//             ),
//           ),
//           const SizedBox(width: 16),
//           const Expanded(
//             child: NeonText(
//               text: '📊 TRANSACTION HISTORY',
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//               glowing: true,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatsCards(GameProvider gameProvider) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: Row(
//         children: [
//           Expanded(
//             child: FadeInLeft(
//               duration: const Duration(milliseconds: 600),
//               child: _buildStatCard(
//                 'Total Spins',
//                 gameProvider.currentUser?.totalSpins.toString() ?? '0',
//                 Icons.casino,
//                 CasinoTheme.neonGreen,
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: FadeInRight(
//               duration: const Duration(milliseconds: 600),
//               child: _buildStatCard(
//                 'Total Winnings',
//                 '₹${gameProvider.currentUser?.totalWinnings.toStringAsFixed(2) ?? '0.00'}',
//                 Icons.emoji_events,
//                 CasinoTheme.primaryGold,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatCard(String title, String value, IconData icon, Color color) {
//     return CasinoCard(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         children: [
//           Icon(icon, color: color, size: 28),
//           const SizedBox(height: 8),
//           NeonText(
//             text: title,
//             fontSize: 12,
//             color: Colors.white70,
//           ),
//           const SizedBox(height: 4),
//           NeonText(
//             text: value,
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             color: color,
//             glowing: true,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTabBar() {
//     return Container(
//       margin: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: CasinoTheme.primaryGradient,
//         borderRadius: BorderRadius.circular(25),
//         border: Border.all(color: CasinoTheme.primaryGold, width: 1),
//       ),
//       child: TabBar(
//         controller: _tabController,
//         indicator: BoxDecoration(
//           gradient: CasinoTheme.goldGradient,
//           borderRadius: BorderRadius.circular(25),
//         ),
//         indicatorSize: TabBarIndicatorSize.tab,
//         labelColor: Colors.white,
//         unselectedLabelColor: Colors.white70,
//         labelStyle: const TextStyle(fontWeight: FontWeight.bold),
//         tabs: const [
//           Tab(text: 'All'),
//           Tab(text: 'Recharge'),
//           Tab(text: 'Winnings'),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAllTransactions(GameProvider gameProvider) {
//     final transactions = gameProvider.transactions;
//
//     if (transactions.isEmpty) {
//       return _buildEmptyState('No transactions yet', Icons.history);
//     }
//
//     return ListView.builder(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       itemCount: transactions.length,
//       itemBuilder: (context, index) {
//         final transaction = transactions[index];
//         return FadeInUp(
//           duration: Duration(milliseconds: 300 + (index * 100)),
//           child: _buildTransactionCard(transaction),
//         );
//       },
//     );
//   }
//
//   Widget _buildRechargeHistory(GameProvider gameProvider) {
//     final rechargeTransactions = gameProvider.transactions
//         .where((t) => t.type == TransactionType.recharge)
//         .toList();
//
//     if (rechargeTransactions.isEmpty) {
//       return _buildEmptyState('No recharge history', Icons.account_balance_wallet);
//     }
//
//     return ListView.builder(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       itemCount: rechargeTransactions.length,
//       itemBuilder: (context, index) {
//         final transaction = rechargeTransactions[index];
//         return FadeInUp(
//           duration: Duration(milliseconds: 300 + (index * 100)),
//           child: _buildTransactionCard(transaction),
//         );
//       },
//     );
//   }
//
//   // Widget _buildWinningsHistory(GameProvider gameProvider) {
//   //   final winningTransactions = gameProvider.transactions
//   //       .where((t) => t.type == TransactionType.winning)
//   //       .toList();
//   //
//   //   if (winningTransactions.isEmpty) {
//   //     return _buildEmptyState('No winnings yet', Icons.emoji_events);
//   //   }
//   //
//   //   return ListView.builder(
//   //     padding: const EdgeInsets.symmetric(horizontal: 20),
//   //     itemCount: winningTransactions.length,
//   //     itemBuilder: (context, index) {
//   //       final transaction = winningTransactions[index];
//   //       return FadeInUp(
//   //         duration: Duration(milliseconds: 300 + (index * 100)),
//   //         child: _buildTransactionCard(transaction),
//   //       );
//   //     },
//   //   );
//   // }
//
//   Widget _buildTransactionCard(Transaction transaction) {
//     final isCredit = transaction.type == TransactionType.winning ||
//                     transaction.type == TransactionType.recharge;
//
//     Color typeColor;
//     IconData typeIcon;
//     String typePrefix;
//
//     switch (transaction.type) {
//       case TransactionType.recharge:
//         typeColor = CasinoTheme.royalBlue;
//         typeIcon = Icons.account_balance_wallet;
//         typePrefix = '+';
//         break;
//       case TransactionType.winning:
//         typeColor = CasinoTheme.neonGreen;
//         typeIcon = Icons.emoji_events;
//         typePrefix = '+';
//         break;
//       case TransactionType.spin:
//         typeColor = CasinoTheme.crimsonRed;
//         typeIcon = Icons.casino;
//         typePrefix = '-';
//         break;
//       case TransactionType.withdrawal:
//         typeColor = CasinoTheme.crimsonRed;
//         typeIcon = Icons.money_off;
//         typePrefix = '-';
//         break;
//     }
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: CasinoCard(
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           children: [
//             // Icon
//             Container(
//               width: 50,
//               height: 50,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: typeColor.withOpacity(0.2),
//                 border: Border.all(color: typeColor, width: 2),
//               ),
//               child: Icon(
//                 typeIcon,
//                 color: typeColor,
//                 size: 24,
//               ),
//             ),
//
//             const SizedBox(width: 16),
//
//             // Details
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   NeonText(
//                     text: transaction.description,
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: CasinoTheme.primaryGold,
//                   ),
//                   const SizedBox(height: 4),
//                   Row(
//                     children: [
//                       Icon(
//                         Icons.access_time,
//                         size: 16,
//                         color: Colors.white54,
//                       ),
//                       const SizedBox(width: 4),
//                       NeonText(
//                         text: DateFormat('MMM dd, yyyy • hh:mm a')
//                             .format(transaction.createdAt),
//                         fontSize: 12,
//                         color: Colors.white54,
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 4),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                     decoration: BoxDecoration(
//                       color: _getStatusColor(transaction.status).withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(
//                         color: _getStatusColor(transaction.status),
//                         width: 1,
//                       ),
//                     ),
//                     child: NeonText(
//                       text: _getStatusText(transaction.status),
//                       fontSize: 10,
//                       color: _getStatusColor(transaction.status),
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // Amount
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: [
//                 NeonText(
//                   text: '$typePrefix₹${transaction.amount.toStringAsFixed(2)}',
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   color: typeColor,
//                   glowing: true,
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmptyState(String message, IconData icon) {
//     return Center(
//       child: FadeIn(
//         duration: const Duration(milliseconds: 800),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               icon,
//               size: 80,
//               color: Colors.white24,
//             ),
//             const SizedBox(height: 20),
//             NeonText(
//               text: message,
//               fontSize: 18,
//               color: Colors.white54,
//             ),
//             const SizedBox(height: 8),
//             const NeonText(
//               text: 'Start playing to see your history!',
//               fontSize: 14,
//               color: Colors.white38,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Color _getStatusColor(TransactionStatus status) {
//     switch (status) {
//       case TransactionStatus.completed:
//         return CasinoTheme.neonGreen;
//       case TransactionStatus.pending:
//         return Colors.orange;
//       case TransactionStatus.failed:
//         return CasinoTheme.crimsonRed;
//       case TransactionStatus.cancelled:
//         return Colors.grey;
//     }
//   }
//
//   String _getStatusText(TransactionStatus status) {
//     switch (status) {
//       case TransactionStatus.completed:
//         return 'COMPLETED';
//       case TransactionStatus.pending:
//         return 'PENDING';
//       case TransactionStatus.failed:
//         return 'FAILED';
//       case TransactionStatus.cancelled:
//         return 'CANCELLED';
//     }
//   }
// }
