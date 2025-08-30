import 'package:flutter/material.dart';
import 'main.dart'; // นำเข้าเพื่อใช้ Goal class

class GoalsSection extends StatelessWidget {
  final List<Goal> goals;
  final double savings;
  final VoidCallback onAddGoal;
  final Function(Goal, double) onWithdrawFromGoal;
  final Function(Goal) onDeleteGoal;
  final Function(double) formatCurrency;

  const GoalsSection({
    Key? key,
    required this.goals,
    required this.savings,
    required this.onAddGoal,
    required this.onWithdrawFromGoal,
    required this.onDeleteGoal,
    required this.formatCurrency,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(0xFF21262D),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'เป้าหมายการออม',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE6EDF3),
                  ),
                ),
                IconButton(
                  onPressed: onAddGoal,
                  icon: Icon(Icons.add, color: Color(0xFF238636)),
                ),
              ],
            ),

            if (savings > 0) _buildSavingsSummary(),

            if (goals.isEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Color(0xFF0D1117),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFF30363D)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.savings, color: Color(0xFF7D8590), size: 48),
                    SizedBox(height: 8),
                    Text(
                      'ยังไม่มีเป้าหมาย',
                      style: TextStyle(
                        color: Color(0xFF7D8590),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'กดปุ่ม + เพื่อเพิ่มเป้าหมาย',
                      style: TextStyle(color: Color(0xFF7D8590), fontSize: 14),
                    ),
                  ],
                ),
              )
            else
              ...goals.map((goal) => _buildGoalItem(context, goal)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSavingsSummary() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFF30363D)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.savings, color: Color(0xFF8B5CF6), size: 24),
          SizedBox(width: 8),
          Column(
            children: [
              Text(
                'เงินออมทั้งหมด',
                style: TextStyle(color: Color(0xFF7D8590), fontSize: 14),
              ),
              Text(
                '฿${formatCurrency(savings)}',
                style: TextStyle(
                  color: Color(0xFF8B5CF6),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoalItem(BuildContext context, Goal goal) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFF30363D)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  goal.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE6EDF3),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: () {
                  _showGoalManagementDialog(context, goal);
                },
                icon: Icon(Icons.more_vert, color: Color(0xFF7D8590), size: 20),
                constraints: BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          SizedBox(height: 8),
          LinearProgressIndicator(
            value: goal.progress.clamp(0.0, 1.0),
            backgroundColor: Color(0xFF30363D),
            valueColor: AlwaysStoppedAnimation<Color>(
              goal.progress >= 1.0 ? Color(0xFF238636) : Color(0xFF8B5CF6),
            ),
          ),
          SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '฿${formatCurrency(goal.currentAmount)} / ฿${formatCurrency(goal.targetAmount)}',
                  style: TextStyle(fontSize: 12, color: Color(0xFF7D8590)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: goal.progress >= 1.0
                      ? Color(0xFF238636).withOpacity(0.1)
                      : Color(0xFF8B5CF6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${goal.progressPercentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: goal.progress >= 1.0
                        ? Color(0xFF238636)
                        : Color(0xFF8B5CF6),
                  ),
                ),
              ),
            ],
          ),
          if (goal.progress >= 1.0) ...[
            SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(0xFF238636).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Color(0xFF238636).withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF238636), size: 16),
                  SizedBox(width: 4),
                  Text(
                    'เป้าหมายสำเร็จ!',
                    style: TextStyle(
                      color: Color(0xFF238636),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showGoalManagementDialog(BuildContext context, Goal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF21262D),
        title: Text(
          'จัดการเป้าหมาย',
          style: TextStyle(color: Color(0xFFE6EDF3)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (goal.currentAmount > 0)
              ListTile(
                leading: Icon(Icons.remove_circle, color: Color(0xFF8B5CF6)),
                title: Text(
                  'ถอนเงิน',
                  style: TextStyle(color: Color(0xFFE6EDF3)),
                ),
                subtitle: Text(
                  'ยอดปัจจุบัน: ฿${formatCurrency(goal.currentAmount)}',
                  style: TextStyle(color: Color(0xFF7D8590), fontSize: 12),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showWithdrawDialog(context, goal);
                },
              ),
            ListTile(
              leading: Icon(Icons.delete, color: Color(0xFFDA3633)),
              title: Text(
                'ลบเป้าหมาย',
                style: TextStyle(color: Color(0xFFE6EDF3)),
              ),
              subtitle: goal.currentAmount > 0
                  ? Text(
                      'เงินจะถูกคืนกลับไปยังเงินคงเหลือ',
                      style: TextStyle(color: Color(0xFF7D8590), fontSize: 12),
                    )
                  : null,
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmDialog(context, goal);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('ยกเลิก', style: TextStyle(color: Color(0xFF7D8590))),
          ),
        ],
      ),
    );
  }

  void _showWithdrawDialog(BuildContext context, Goal goal) {
    final TextEditingController amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF21262D),
        title: Text(
          'ถอนเงินจากเป้าหมาย',
          style: TextStyle(color: Color(0xFFE6EDF3)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
                    'เป้าหมาย "${goal.name}"',
                    style: TextStyle(
                      color: Color(0xFF238636),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'เงินในเป้าหมาย: ฿${formatCurrency(goal.currentAmount)}',
                    style: TextStyle(color: Color(0xFF7D8590)),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: TextStyle(color: Color(0xFFE6EDF3)),
              decoration: InputDecoration(
                hintText: 'จำนวนเงินที่ต้องการถอน',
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
                prefixIcon: Icon(
                  Icons.monetization_on,
                  color: Color(0xFF8B5CF6),
                ),
              ),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      amountController.text = (goal.currentAmount * 0.25)
                          .toStringAsFixed(0);
                    },
                    child: Text(
                      '25%',
                      style: TextStyle(color: Color(0xFF8B5CF6)),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      amountController.text = (goal.currentAmount * 0.5)
                          .toStringAsFixed(0);
                    },
                    child: Text(
                      '50%',
                      style: TextStyle(color: Color(0xFF8B5CF6)),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      amountController.text = goal.currentAmount
                          .toStringAsFixed(0);
                    },
                    child: Text(
                      'ทั้งหมด',
                      style: TextStyle(color: Color(0xFF8B5CF6)),
                    ),
                  ),
                ),
              ],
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
              double amount = double.tryParse(amountController.text) ?? 0;
              if (amount > 0 && amount <= goal.currentAmount) {
                onWithdrawFromGoal(goal, amount);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('จำนวนเงินไม่ถูกต้องหรือเกินยอดที่มี'),
                    backgroundColor: Color(0xFFDA3633),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF8B5CF6),
              foregroundColor: Colors.white,
            ),
            child: Text('ถอน'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, Goal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF21262D),
        title: Text('ยืนยันการลบ', style: TextStyle(color: Color(0xFFE6EDF3))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'คุณต้องการลบเป้าหมาย "${goal.name}" หรือไม่?',
              style: TextStyle(color: Color(0xFF7D8590)),
            ),
            if (goal.currentAmount > 0) ...[
              SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(0xFF238636).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFF238636).withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.info, color: Color(0xFF238636), size: 20),
                    SizedBox(height: 4),
                    Text(
                      'เงินจำนวน ฿${formatCurrency(goal.currentAmount)} จะถูกคืนกลับไปยังเงินคงเหลือ',
                      style: TextStyle(
                        color: Color(0xFF238636),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('ยกเลิก', style: TextStyle(color: Color(0xFF7D8590))),
          ),
          ElevatedButton(
            onPressed: () {
              onDeleteGoal(goal);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFDA3633),
              foregroundColor: Colors.white,
            ),
            child: Text('ลบ'),
          ),
        ],
      ),
    );
  }
}
