import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'addincome.dart';
import 'addspend.dart';
import 'transactionscreen.dart';
import 'budgetscreen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String phoneNumber;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.phoneNumber,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool hideBalance = false;

  double totalBalance = 0;
  double todaySpent = 0;
  double todayLimit = 500;

  double totalSaving = 0;
  double savingGoal = 7256;

  List<Map<String, dynamic>> transactions = [];

  int _selectedIndex = 0;

  // ✅ ICON MAP (TREE SHAKE FIX)
  final Map<int, IconData> iconMap = {
    0xe57f: Icons.home,
    0xe227: Icons.remove,
    0xe145: Icons.add,
    0xe263: Icons.account_balance_wallet,
    0xe850: Icons.person,
    0xe8cc: Icons.shopping_cart,
    0xe53e: Icons.fastfood,
    0xe3ab: Icons.directions_car,
    0xe1f6: Icons.money,
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final tx = prefs.getString('transactions');
    if (tx != null) {
      transactions = List<Map<String, dynamic>>.from(jsonDecode(tx));
    } else {
      transactions = [];
    }

    _recalculateBalance();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('transactions', jsonEncode(transactions));
  }

  void _recalculateBalance() {
    double balance = 0;
    double spentToday = 0;
    double saving = 0;

    final now = DateTime.now();

    for (var tx in transactions) {
      final amount = double.tryParse(tx['amount'].toString()) ?? 0;
      final isIncome = tx['isIncome'] == true;
      final txDate = DateTime.parse(tx['date']);

      if (isIncome) {
        balance += amount;
        if (tx['includeInGoals'] == true) saving += amount;
      } else {
        balance -= amount;

        if (txDate.year == now.year &&
            txDate.month == now.month &&
            txDate.day == now.day) {
          spentToday += amount;
        }
      }
    }

    setState(() {
      totalBalance = balance;
      todaySpent = spentToday;
      totalSaving = saving;
    });

    _saveData();
  }

  Future<void> _addTransaction(Map<String, dynamic> tx) async {
    transactions.insert(0, tx);
    _recalculateBalance();
  }

  Future<void> _openIncome() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddIncomeScreen()),
    );
    if (result != null) _addTransaction(result);
  }

  Future<void> _openSpend() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddSpendScreen()),
    );
    if (result != null) _addTransaction(result);
  }

  void _openTransactions() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TransactionsScreen()),
    );
  }

  Widget _body() {
    switch (_selectedIndex) {
      case 0:
        return _homeContent();
      case 1:
        return const BudgetScreen();
      case 2:
        return const Center(child: Text("savingscreen"));
      case 3:
        return const Center(child: Text("Profile Screen"));
      default:
        return _homeContent();
    }
  }

  Widget _homeContent() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 16),
            _actionButtons(),
            const SizedBox(height: 16),
            _balanceCard(),
            const SizedBox(height: 12),
            _todayBudget(),
            const SizedBox(height: 16),
            _savingCard(),
            const SizedBox(height: 20),
            _recentHeader(),
            const SizedBox(height: 8),
            _transactionList(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Hello ${widget.userName} 👋",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(widget.phoneNumber, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _actionButtons() {
    return Row(
      children: [
        Expanded(
          child: _actionBtn("Spend", Icons.remove, Colors.black, _openSpend),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionBtn("Income", Icons.add,
              const Color.fromARGB(255, 118, 117, 117), _openIncome),
        ),
      ],
    );
  }

  Widget _actionBtn(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _balanceCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        title: const Text("Total Balance"),
        subtitle: hideBalance
            ? const Text("******")
            : Text(
                "₹${totalBalance.toStringAsFixed(2)}",
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
        trailing: IconButton(
          icon: Icon(hideBalance ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => hideBalance = !hideBalance),
        ),
      ),
    );
  }

  Widget _todayBudget() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Today's Budget Usage"),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value:
                  todayLimit == 0 ? 0 : (todaySpent / todayLimit).clamp(0, 1),
              color: Colors.green,
              backgroundColor: Colors.grey.shade300,
            ),
            const SizedBox(height: 6),
            Text("₹${todaySpent.toStringAsFixed(0)} / ₹$todayLimit"),
          ],
        ),
      ),
    );
  }

  Widget _savingCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Saving Reports"),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (totalSaving / savingGoal).clamp(0, 1),
              color: Colors.green,
              backgroundColor: Colors.grey.shade300,
            ),
            const SizedBox(height: 6),
            Text("₹$totalSaving / ₹$savingGoal"),
          ],
        ),
      ),
    );
  }

  Widget _recentHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Recent Transactions",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        TextButton(
          onPressed: _openTransactions,
          child: const Text("View All"),
        ),
      ],
    );
  }

  Widget _transactionList() {
    if (transactions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 20),
        child: Center(child: Text("No transactions yet")),
      );
    }

    return Column(
      children: transactions.take(5).map((tx) {
        final isIncome = tx['isIncome'] == true;
        final date = DateTime.parse(tx['date']);

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isIncome ? Colors.green : Colors.red,
              child: Icon(
                iconMap[tx['icon']] ?? Icons.money, // ✅ FIXED HERE
                color: Colors.white,
              ),
            ),
            title: Text(tx['title']),
            subtitle: Text("${date.day}/${date.month}/${date.year}"),
            trailing: Text(
              "${isIncome ? '+' : '-'} ₹${tx['amount']}",
              style: TextStyle(
                color: isIncome ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _bottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: "Budget"),
        BottomNavigationBarItem(icon: Icon(Icons.savings), label: "Savings"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _body(),
      bottomNavigationBar: _bottomNav(),
    );
  }
}
