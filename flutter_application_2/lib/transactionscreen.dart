import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Transaction {
  final String category;
  final String title;
  final String subtitle;
  final double amount;
  final String type; // income / spend / other
  final String status;
  final DateTime date;

  Transaction({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.type,
    this.status = "",
    required this.date,
  });

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      category: map['category'] ?? 'Other',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      amount: double.tryParse(map['amount'].toString()) ?? 0,
      type: map['isIncome'] == true ? 'income' : 'spend',
      status: map['status'] ?? '',
      date: DateTime.parse(map['date']),
    );
  }
}

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Transaction> transactions = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final txString = prefs.getString('transactions');
    if (txString != null) {
      final List<Map<String, dynamic>> txList =
          List<Map<String, dynamic>>.from(jsonDecode(txString));
      setState(() {
        transactions = txList.map((map) => Transaction.fromMap(map)).toList();
      });
    }
  }

  List<Transaction> filterTransactions(String type) {
    if (type == 'all') return transactions;
    if (type == 'income')
      return transactions.where((t) => t.type == 'income').toList();
    if (type == 'spend')
      return transactions.where((t) => t.type == 'spend').toList();
    return transactions;
  }

  Widget transactionCard(Transaction t) {
    Color amountColor = t.amount >= 0 ? Colors.green : Colors.red;
    IconData icon;
    switch (t.category) {
      case "Salary":
        icon = Icons.wallet;
        break;
      case "Food":
        icon = Icons.food_bank;
        break;
      case "Interest":
        icon = Icons.percent;
        break;
      case "General":
        icon = Icons.grid_view;
        break;
      case "Freelance":
        icon = Icons.payment;
        break;
      default:
        icon = Icons.category;
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey.shade200,
                  child: Icon(icon, color: Colors.black54),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (t.subtitle.isNotEmpty)
                        Text(
                          t.subtitle,
                          style: const TextStyle(color: Colors.grey),
                        ),
                    ],
                  ),
                ),
                Text(
                  "${t.type == 'income' ? '+' : '-'}₹${t.amount.abs()}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: amountColor,
                  ),
                ),
              ],
            ),
            if (t.status.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(t.status),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Transactions")),
        body: const Center(child: Text("No transactions yet")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Transactions"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "All"),
            Tab(text: "Incomes"),
            Tab(text: "Spends"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          ListView(
            children: filterTransactions('all')
                .map((t) => transactionCard(t))
                .toList(),
          ),
          ListView(
            children: filterTransactions('income')
                .map((t) => transactionCard(t))
                .toList(),
          ),
          ListView(
            children: filterTransactions('spend')
                .map((t) => transactionCard(t))
                .toList(),
          ),
        ],
      ),
    );
  }
}
