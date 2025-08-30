import 'package:flutter/material.dart';
import 'main.dart'; // นำเข้าเพื่อใช้ Transaction class

class DailySummary extends StatelessWidget {
  final List<Transaction> transactions;

  const DailySummary({Key? key, required this.transactions}) : super(key: key);

  double get todayIncome {
    DateTime today = DateTime.now();
    return transactions
        .where(
          (t) =>
              t.type == 'income' &&
              t.date.day == today.day &&
              t.date.month == today.month &&
              t.date.year == today.year,
        )
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get todayExpense {
    DateTime today = DateTime.now();
    return transactions
        .where(
          (t) =>
              t.type == 'expense' &&
              t.date.day == today.day &&
              t.date.month == today.month &&
              t.date.year == today.year,
        )
        .fold(0.0, (sum, t) => sum + t.amount);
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

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF21262D),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'สรุปรายรับ-รายจ่ายวันนี้',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE6EDF3),
              ),
            ),
            SizedBox(height: 16),
            // รายรับวันนี้
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              margin: EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Color(0xFF238636).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF238636).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF238636),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.add_circle,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'รายรับวันนี้',
                          style: TextStyle(
                            color: Color(0xFF238636),
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '+฿${formatCurrency(todayIncome)}',
                          style: TextStyle(
                            color: Color(0xFF238636),
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // รายจ่ายวันนี้
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              margin: EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Color(0xFFDA3633).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFFDA3633).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFFDA3633),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.remove_circle,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'รายจ่ายวันนี้',
                          style: TextStyle(
                            color: Color(0xFFDA3633),
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '-฿${formatCurrency(todayExpense)}',
                          style: TextStyle(
                            color: Color(0xFFDA3633),
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // สุทธิวันนี้
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF0D1117),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF30363D)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    todayIncome - todayExpense >= 0
                        ? Icons.trending_up
                        : Icons.trending_down,
                    color: todayIncome - todayExpense >= 0
                        ? Color(0xFF238636)
                        : Color(0xFFDA3633),
                    size: 24,
                  ),
                  SizedBox(width: 8),
                  Column(
                    children: [
                      Text(
                        'สุทธิวันนี้',
                        style: TextStyle(
                          color: Color(0xFF7D8590),
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${todayIncome - todayExpense >= 0 ? '+' : ''}฿${formatCurrency((todayIncome - todayExpense).abs())}',
                        style: TextStyle(
                          color: todayIncome - todayExpense >= 0
                              ? Color(0xFF238636)
                              : Color(0xFFDA3633),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
