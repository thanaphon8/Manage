import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'daily_summary.dart';
import 'goals_section.dart';
import 'transactions_section.dart';
import 'stock_calculator.dart';

void main() {
  runApp(WalletApp());
}

class WalletApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wallet Manager',
      theme: ThemeData(
        primarySwatch: Colors.grey,
        scaffoldBackgroundColor: Color(0xFF0D1117),
        cardColor: Color(0xFF21262D),
        primaryColor: Color(0xFF238636),
        colorScheme: ColorScheme.dark(
          primary: Color(0xFF238636),
          secondary: Color(0xFFDA3633),
        ),
        textTheme: TextTheme(
          bodyLarge: TextStyle(color: Color(0xFFE6EDF3)),
          bodyMedium: TextStyle(color: Color(0xFFE6EDF3)),
          titleLarge: TextStyle(color: Color(0xFFE6EDF3)),
        ),
      ),
      home: WalletHomePage(),
    );
  }
}

class Goal {
  String name;
  double targetAmount;
  double currentAmount;

  Goal({
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0,
  });

  double get progress => currentAmount / targetAmount;
  double get progressPercentage => (progress * 100).clamp(0, 100);
}

class Transaction {
  String type; // 'income' or 'expense'
  double amount;
  DateTime date;

  Transaction({required this.type, required this.amount, required this.date});
}

class WalletHomePage extends StatefulWidget {
  @override
  _WalletHomePageState createState() => _WalletHomePageState();
}

class _WalletHomePageState extends State<WalletHomePage>
    with TickerProviderStateMixin {
  double balance = 10000.0;
  double initialBalance = 10000.0;
  double savings = 0.0;
  List<Goal> goals = [];
  List<Transaction> transactions = [];

  late AnimationController _balanceAnimationController;
  late AnimationController _pulseAnimationController;
  late Animation<double> _balanceAnimation;
  late Animation<double> _pulseAnimation;

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _goalNameController = TextEditingController();
  final TextEditingController _goalAmountController = TextEditingController();
  final TextEditingController _savingsController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _balanceAnimationController = AnimationController(
      duration: Duration(milliseconds: 1200),
      vsync: this,
    );

    _pulseAnimationController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    );

    _balanceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _balanceAnimationController,
        curve: Curves.easeOutBack,
      ),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(
        parent: _pulseAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _balanceAnimationController.forward();
    _pulseAnimationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _balanceAnimationController.dispose();
    _pulseAnimationController.dispose();
    _amountController.dispose();
    _goalNameController.dispose();
    _goalAmountController.dispose();
    _savingsController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  String formatCurrency(double amount) {
    String amountStr = amount.toStringAsFixed(2);
    List<String> parts = amountStr.split('.');
    String wholePart = parts[0];
    String decimalPart = parts[1];

    String formattedWhole = '';
    for (int i = 0; i < wholePart.length; i++) {
      if (i > 0 && (wholePart.length - i) % 3 == 0) {
        formattedWhole += ',';
      }
      formattedWhole += wholePart[i];
    }

    return '$formattedWhole.$decimalPart';
  }

  void _addIncome() {
    showDialog(
      context: context,
      builder: (context) => _buildAmountDialog('เพิ่มรายรับ', true),
    );
  }

  void _addExpense() {
    showDialog(
      context: context,
      builder: (context) => _buildAmountDialog('เพิ่มรายจ่าย', false),
    );
  }

  Widget _buildAmountDialog(String title, bool isIncome) {
    return AlertDialog(
      backgroundColor: Color(0xFF21262D),
      title: Text(title, style: TextStyle(color: Color(0xFFE6EDF3))),
      content: TextField(
        controller: _amountController,
        keyboardType: TextInputType.number,
        style: TextStyle(color: Color(0xFFE6EDF3)),
        decoration: InputDecoration(
          hintText: 'จำนวนเงิน',
          hintStyle: TextStyle(color: Color(0xFF7D8590)),
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF30363D)),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF30363D)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF238636)),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('ยกเลิก', style: TextStyle(color: Color(0xFF7D8590))),
        ),
        ElevatedButton(
          onPressed: () {
            double amount = double.tryParse(_amountController.text) ?? 0;
            if (amount > 0) {
              setState(() {
                if (isIncome) {
                  balance += amount;
                  if (initialBalance == 0) initialBalance = balance;
                  transactions.add(
                    Transaction(
                      type: 'income',
                      amount: amount,
                      date: DateTime.now(),
                    ),
                  );
                } else {
                  if (balance >= amount) {
                    balance -= amount;
                    transactions.add(
                      Transaction(
                        type: 'expense',
                        amount: amount,
                        date: DateTime.now(),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('เงินไม่เพียงพอ')));
                  }
                }
              });
              _balanceAnimationController.reset();
              _balanceAnimationController.forward();
              _amountController.clear();
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: isIncome ? Color(0xFF238636) : Color(0xFFDA3633),
          ),
          child: Text('ยืนยัน'),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionButton('+ รายรับ', Color(0xFF238636), _addIncome),
        _buildActionButton('- รายจ่าย', Color(0xFFDA3633), _addExpense),
        _buildActionButton('เก็บเงิน', Color(0xFF8B5CF6), _saveMoney),
      ],
    );
  }

  Widget _buildActionButton(String text, Color color, VoidCallback onPressed) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  void _saveMoney() {
    if (goals.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Color(0xFF21262D),
          title: Text(
            'จำเป็นต้องมีเป้าหมาย',
            style: TextStyle(color: Color(0xFFE6EDF3)),
          ),
          content: Text(
            'กรุณาสร้างเป้าหมายการออมก่อนที่จะเก็บเงิน',
            style: TextStyle(color: Color(0xFF7D8590)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('ยกเลิก', style: TextStyle(color: Color(0xFF7D8590))),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _addGoal();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF238636),
              ),
              child: Text('สร้างเป้าหมาย'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(context: context, builder: (context) => _buildSaveMoneyDialog());
  }

  Widget _buildSaveMoneyDialog() {
    Goal? selectedGoal = goals.isNotEmpty ? goals.first : null;

    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          backgroundColor: Color(0xFF21262D),
          title: Text('เก็บเงิน', style: TextStyle(color: Color(0xFFE6EDF3))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Goal>(
                value: selectedGoal,
                decoration: InputDecoration(
                  labelText: 'เลือกเป้าหมาย',
                  labelStyle: TextStyle(color: Color(0xFF7D8590)),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF30363D)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF30363D)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF238636)),
                  ),
                ),
                dropdownColor: Color(0xFF21262D),
                style: TextStyle(color: Color(0xFFE6EDF3)),
                items: goals
                    .map(
                      (goal) => DropdownMenuItem<Goal>(
                        value: goal,
                        child: Text(
                          goal.name,
                          style: TextStyle(color: Color(0xFFE6EDF3)),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (Goal? newValue) {
                  setDialogState(() {
                    selectedGoal = newValue;
                  });
                },
              ),
              SizedBox(height: 16),
              TextField(
                controller: _savingsController,
                keyboardType: TextInputType.number,
                style: TextStyle(color: Color(0xFFE6EDF3)),
                decoration: InputDecoration(
                  hintText: 'จำนวนเงินหรือเปอร์เซ็นต์',
                  hintStyle: TextStyle(color: Color(0xFF7D8590)),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF30363D)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF30363D)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF238636)),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Text(
                'ใส่ตัวเลขธรรมดา หรือใส่เปอร์เซ็นต์ เช่น 20%',
                style: TextStyle(color: Color(0xFF7D8590), fontSize: 12),
              ),
              SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(0xFF0D1117),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFF30363D)),
                ),
                child: Column(
                  children: [
                    Text(
                      'เงินคงเหลือ: ฿${formatCurrency(balance)}',
                      style: TextStyle(
                        color: Color(0xFFE6EDF3),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (selectedGoal != null) ...[
                      SizedBox(height: 8),
                      Text(
                        'เป้าหมาย "${selectedGoal!.name}"',
                        style: TextStyle(
                          color: Color(0xFF238636),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'ยอดปัจจุบัน: ฿${formatCurrency(selectedGoal!.currentAmount)}',
                        style: TextStyle(
                          color: Color(0xFF7D8590),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        'เป้าหมาย: ฿${formatCurrency(selectedGoal!.targetAmount)}',
                        style: TextStyle(
                          color: Color(0xFF7D8590),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                _savingsController.clear();
                Navigator.pop(context);
              },
              child: Text('ยกเลิก', style: TextStyle(color: Color(0xFF7D8590))),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedGoal != null) {
                  String input = _savingsController.text;
                  double amount = 0;

                  if (input.contains('%')) {
                    double percentage =
                        double.tryParse(input.replaceAll('%', '')) ?? 0;
                    amount = balance * (percentage / 100);
                  } else {
                    amount = double.tryParse(input) ?? 0;
                  }

                  if (amount > 0 && amount <= balance) {
                    setState(() {
                      balance -= amount;
                      savings += amount;
                      selectedGoal!.currentAmount += amount;
                    });

                    _balanceAnimationController.reset();
                    _balanceAnimationController.forward();

                    _savingsController.clear();
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'เก็บเงิน ฿${formatCurrency(amount)} ไปยังเป้าหมาย "${selectedGoal!.name}" เรียบร้อย',
                        ),
                        backgroundColor: Color(0xFF238636),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('จำนวนเงินไม่ถูกต้องหรือเงินไม่เพียงพอ'),
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF8B5CF6),
              ),
              child: Text('เก็บเงิน'),
            ),
          ],
        );
      },
    );
  }

  void _addGoal() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF21262D),
        title: Text(
          'ตั้งเป้าหมายใหม่',
          style: TextStyle(color: Color(0xFFE6EDF3)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _goalNameController,
              style: TextStyle(color: Color(0xFFE6EDF3)),
              decoration: InputDecoration(
                hintText: 'ชื่อเป้าหมาย',
                hintStyle: TextStyle(color: Color(0xFF7D8590)),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF30363D)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF30363D)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF238636)),
                ),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _goalAmountController,
              keyboardType: TextInputType.number,
              style: TextStyle(color: Color(0xFFE6EDF3)),
              decoration: InputDecoration(
                hintText: 'จำนวนเงินเป้าหมาย',
                hintStyle: TextStyle(color: Color(0xFF7D8590)),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF30363D)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF30363D)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF238636)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('ยกเลิก', style: TextStyle(color: Color(0xFF7D8590))),
          ),
          ElevatedButton(
            onPressed: () {
              if (_goalNameController.text.isNotEmpty &&
                  _goalAmountController.text.isNotEmpty) {
                double amount =
                    double.tryParse(_goalAmountController.text) ?? 0;
                if (amount > 0) {
                  setState(() {
                    goals.add(
                      Goal(
                        name: _goalNameController.text,
                        targetAmount: amount,
                      ),
                    );
                  });
                  _goalNameController.clear();
                  _goalAmountController.clear();
                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('สร้างเป้าหมายใหม่เรียบร้อย'),
                      backgroundColor: Color(0xFF238636),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Color(0xFF238636),
            ),
            child: Text('เพิ่ม'),
          ),
        ],
      ),
    );
  }

  void _editBalance() {
    _balanceController.text = balance.toString();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF21262D),
        title: Text(
          'แก้ไขเงินคงเหลือ',
          style: TextStyle(color: Color(0xFFE6EDF3)),
        ),
        content: TextField(
          controller: _balanceController,
          keyboardType: TextInputType.number,
          style: TextStyle(color: Color(0xFFE6EDF3)),
          decoration: InputDecoration(
            hintText: 'จำนวนเงินใหม่',
            hintStyle: TextStyle(color: Color(0xFF7D8590)),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF30363D)),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF30363D)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF238636)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('ยกเลิก', style: TextStyle(color: Color(0xFF7D8590))),
          ),
          ElevatedButton(
            onPressed: () {
              double newAmount = double.tryParse(_balanceController.text) ?? 0;
              if (newAmount >= 0) {
                setState(() {
                  balance = newAmount;
                  if (initialBalance == 0) initialBalance = newAmount;
                });
                _balanceAnimationController.reset();
                _balanceAnimationController.forward();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('แก้ไขเงินคงเหลือเรียบร้อย'),
                    backgroundColor: Color(0xFF238636),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF238636)),
            child: Text('ยืนยัน'),
          ),
        ],
      ),
    );
  }

  void _navigateToStockCalculator() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => StockCalculatorPage()),
    );
  }

  // Callback functions for Goals management
  void _withdrawFromGoal(Goal goal, double amount) {
    if (amount > 0 && amount <= goal.currentAmount) {
      setState(() {
        goal.currentAmount -= amount;
        balance += amount;
        savings -= amount;
      });
      _balanceAnimationController.reset();
      _balanceAnimationController.forward();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'ถอนเงิน ฿${formatCurrency(amount)} จากเป้าหมาย "${goal.name}" เรียบร้อย',
          ),
          backgroundColor: Color(0xFF238636),
        ),
      );
    }
  }

  void _deleteGoal(Goal goal) {
    setState(() {
      // คืนเงินจากเป้าหมายกลับสู่ balance
      balance += goal.currentAmount;
      savings -= goal.currentAmount;
      goals.remove(goal);
    });

    _balanceAnimationController.reset();
    _balanceAnimationController.forward();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ลบเป้าหมาย "${goal.name}" เรียบร้อย'),
        backgroundColor: Color(0xFFDA3633),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isLargeScreen = MediaQuery.of(context).size.width > 600;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AppBar(
              title: Text(
                'Wallet Manager',
                style: TextStyle(color: Color(0xFFE6EDF3)),
              ),
              backgroundColor: Color(0xFF21262D).withOpacity(0.7),
              elevation: 0,
            ),
          ),
        ),
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Color(0xFF21262D).withOpacity(0.7),
              border: Border(
                top: BorderSide(
                  color: Color(0xFF30363D).withOpacity(0.3),
                  width: 0.5,
                ),
              ),
            ),
            child: SafeArea(
              child: Container(
                height: 60, // ลดความสูงลง
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildBottomNavItem(
                      icon: Icons.home_rounded,
                      label: 'หน้าหลัก',
                      isSelected: true,
                      onTap: () {},
                    ),
                    _buildBottomNavItem(
                      icon: Icons.trending_up_rounded,
                      label: 'หุ้น',
                      isSelected: false,
                      onTap: _navigateToStockCalculator,
                    ),
                    _buildBottomNavItem(
                      icon: Icons.analytics_rounded,
                      label: 'สถิติ',
                      isSelected: false,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('ฟีเจอร์สถิติกำลังพัฒนา'),
                            backgroundColor: Color(0xFF238636),
                            behavior: SnackBarBehavior.floating,
                            margin: EdgeInsets.only(
                              bottom: 80,
                              left: 16,
                              right: 16,
                            ),
                          ),
                        );
                      },
                    ),
                    _buildBottomNavItem(
                      icon: Icons.settings_rounded,
                      label: 'ตั้งค่า',
                      isSelected: false,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('ฟีเจอร์ตั้งค่ากำลังพัฒนา'),
                            backgroundColor: Color(0xFF238636),
                            behavior: SnackBarBehavior.floating,
                            margin: EdgeInsets.only(
                              bottom: 80,
                              left: 16,
                              right: 16,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: kToolbarHeight + 16,
          left: isLargeScreen ? 24 : 16,
          right: isLargeScreen ? 24 : 16,
          bottom: 75, // ปรับตามความสูง bottom nav
        ),
        child: Column(
          children: [
            Container(
              child: Column(
                children: [
                  if (isLargeScreen) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            children: [
                              _buildBalanceSection(),
                              SizedBox(height: 24),
                              _buildActionButtons(),
                            ],
                          ),
                        ),
                        SizedBox(width: 24),
                        Expanded(
                          flex: 3,
                          child: DailySummary(transactions: transactions),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 1,
                          child: GoalsSection(
                            goals: goals,
                            savings: savings,
                            onAddGoal: _addGoal,
                            onWithdrawFromGoal: _withdrawFromGoal,
                            onDeleteGoal: _deleteGoal,
                            formatCurrency: formatCurrency,
                          ),
                        ),
                        SizedBox(width: 24),
                        Expanded(
                          flex: 1,
                          child: TransactionsSection(
                            transactions: transactions,
                            formatCurrency: formatCurrency,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    _buildBalanceSection(),
                    SizedBox(height: 24),
                    _buildActionButtons(),
                    SizedBox(height: 24),
                    DailySummary(transactions: transactions),
                    SizedBox(height: 20),
                    GoalsSection(
                      goals: goals,
                      savings: savings,
                      onAddGoal: _addGoal,
                      onWithdrawFromGoal: _withdrawFromGoal,
                      onDeleteGoal: _deleteGoal,
                      formatCurrency: formatCurrency,
                    ),
                    SizedBox(height: 20),
                    TransactionsSection(
                      transactions: transactions,
                      formatCurrency: formatCurrency,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          splashColor: Color(0xFF238636).withOpacity(0.1),
          child: Container(
            height: 52, // กำหนดความสูงแน่นอน
            padding: EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Color(0xFF238636).withOpacity(0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? Color(0xFF238636) : Color(0xFF7D8590),
                    size: 18,
                  ),
                ),
                SizedBox(height: 2),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Color(0xFF238636) : Color(0xFF7D8590),
                      fontSize: 9,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceSection() {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([_balanceAnimation, _pulseAnimation]),
          builder: (context, child) {
            return Transform.scale(
              scale: _balanceAnimation.value * _pulseAnimation.value,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Color(0xFF30363D), width: 2),
                  color: Color(0xFF21262D),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: Color(0xFF238636).withOpacity(0.08),
                      blurRadius: 16,
                      offset: Offset(0, 0),
                      spreadRadius: 3,
                    ),
                  ],
                  gradient: RadialGradient(
                    colors: [Color(0xFF21262D), Color(0xFF0D1117)],
                    stops: [0.7, 1.0],
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Color(0xFF238636).withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        GestureDetector(
          onDoubleTap: _editBalance,
          child: Container(
            width: 180,
            height: 180,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [Color(0xFF238636), Color(0xFF2EA043)],
                  ).createShader(bounds),
                  child: Text(
                    '฿${formatCurrency(balance)}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'เงินคงเหลือ',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF7D8590),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF238636).withOpacity(0.8),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF238636).withOpacity(0.4),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
