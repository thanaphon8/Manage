import 'package:flutter/material.dart';
import 'main.dart'; // นำเข้าเพื่อใช้ Transaction class

class TransactionsSection extends StatefulWidget {
  final List<Transaction> transactions;
  final Function(double) formatCurrency;
  final VoidCallback? onRefresh; // เพิ่มฟังก์ชัน refresh

  const TransactionsSection({
    Key? key,
    required this.transactions,
    required this.formatCurrency,
    this.onRefresh,
  }) : super(key: key);

  @override
  _TransactionsSectionState createState() => _TransactionsSectionState();
}

class _TransactionsSectionState extends State<TransactionsSection>
    with SingleTickerProviderStateMixin {
  String transactionFilter = 'all'; // 'all', 'income', 'expense'
  bool showAllTransactions = false; // สำหรับการย่อ/ขยายประวัติ
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // ปรับปรุงการกรองรายการให้ปลอดภัยยิ่งขึ้น
  List<Transaction> get filteredTransactions {
    if (widget.transactions.isEmpty) return [];

    try {
      switch (transactionFilter) {
        case 'income':
          return widget.transactions
              .where((t) => t.type.toLowerCase() == 'income')
              .toList();
        case 'expense':
          return widget.transactions
              .where((t) => t.type.toLowerCase() == 'expense')
              .toList();
        default:
          return List<Transaction>.from(widget.transactions);
      }
    } catch (e) {
      debugPrint('Error filtering transactions: $e');
      return List<Transaction>.from(widget.transactions);
    }
  }

  // ปรับปรุงการจัดรูปแบบวันที่และเวลาให้ชัดเจนยิ่งขึ้น
  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'ไม่ระบุวันที่';

    try {
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      // วันที่เป็นวันเดียวกัน
      if (difference.inDays == 0) {
        if (difference.inMinutes < 1) {
          return 'เมื่อสักครู่นี้';
        } else if (difference.inMinutes < 60) {
          return '${difference.inMinutes} นาทีที่แล้ว';
        } else {
          return 'วันนี้ ${_formatTime(dateTime)}';
        }
      }
      // เมื่อวาน
      else if (difference.inDays == 1) {
        return 'เมื่อวาน ${_formatTime(dateTime)}';
      }
      // วันก่อนหน้า
      else if (difference.inDays < 7) {
        return '${difference.inDays} วันที่แล้ว ${_formatTime(dateTime)}';
      }
      // มากกว่า 7 วัน แสดงวันที่เต็ม
      else {
        return '${_formatDate(dateTime)} ${_formatTime(dateTime)}';
      }
    } catch (e) {
      debugPrint('Error formatting date: $e');
      return 'ไม่ระบุวันที่';
    }
  }

  // ฟังก์ชันจัดรูปแบบวันที่
  String _formatDate(DateTime dateTime) {
    final months = [
      'ม.ค.',
      'ก.พ.',
      'มี.ค.',
      'เม.ย.',
      'พ.ค.',
      'มิ.ย.',
      'ก.ค.',
      'ส.ค.',
      'ก.ย.',
      'ต.ค.',
      'พ.ย.',
      'ธ.ค.',
    ];

    return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year + 543}';
  }

  // ฟังก์ชันจัดรูปแบบเวลา
  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  // ฟังก์ชันจัดรูปแบบวันที่และเวลาแบบเต็ม (สำหรับ detail popup)
  String _formatFullDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'ไม่ระบุวันที่';

    try {
      final weekdays = [
        'อาทิต',
        'จันทร์',
        'อังคาร',
        'พุธ',
        'พฤหัสบดี',
        'ศุกร์',
        'เสาร์',
      ];
      final months = [
        'มกราคม',
        'กุมภาพันธ์',
        'มีนาคม',
        'เมษายน',
        'พฤษภาคม',
        'มิถุนายน',
        'กรกฎาคม',
        'สิงหาคม',
        'กันยายน',
        'ตุลาคม',
        'พฤศจิกายน',
        'ธันวาคม',
      ];

      return 'วัน${weekdays[dateTime.weekday % 7]}ที่ ${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year + 543}\nเวลา ${_formatTime(dateTime)} น.';
    } catch (e) {
      debugPrint('Error formatting full date: $e');
      return 'ไม่ระบุวันที่';
    }
  }

  // ปรับปรุงการจัดรูปแบบจำนวนเงิน
  String _formatAmount(double? amount, bool isIncome) {
    if (amount == null || amount.isNaN) return '฿0.00';

    try {
      final formattedAmount = widget.formatCurrency(amount.abs());
      return '${isIncome ? '+' : '-'}฿$formattedAmount';
    } catch (e) {
      debugPrint('Error formatting amount: $e');
      return '฿0.00';
    }
  }

  // เพิ่มฟังก์ชันรีเฟรช
  Future<void> _onRefresh() async {
    if (widget.onRefresh != null) {
      widget.onRefresh!();
      // เพิ่ม animation เมื่อรีเฟรช
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Card(
        elevation: 2,
        color: const Color(0xFF21262D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF30363D), width: 1),
        ),
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          color: const Color(0xFF238636),
          backgroundColor: const Color(0xFF21262D),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 16),
                _buildTransactionsList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.history, color: Color(0xFFE6EDF3), size: 20),
            const SizedBox(width: 8),
            const Text(
              'รายการล่าสุด',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE6EDF3),
              ),
            ),
            if (filteredTransactions.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF238636).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${filteredTransactions.length}',
                  style: const TextStyle(
                    color: Color(0xFF238636),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        _buildFilterDropdown(),
      ],
    );
  }

  Widget _buildFilterDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF30363D)),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFF0D1117),
      ),
      child: DropdownButton<String>(
        value: transactionFilter,
        underline: const SizedBox(),
        dropdownColor: const Color(0xFF21262D),
        style: const TextStyle(color: Color(0xFFE6EDF3), fontSize: 14),
        icon: const Icon(
          Icons.keyboard_arrow_down,
          color: Color(0xFF7D8590),
          size: 20,
        ),
        items: const [
          DropdownMenuItem(
            value: 'all',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.all_inclusive, size: 16, color: Color(0xFF7D8590)),
                SizedBox(width: 8),
                Text('ทั้งหมด'),
              ],
            ),
          ),
          DropdownMenuItem(
            value: 'income',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.trending_up, size: 16, color: Color(0xFF238636)),
                SizedBox(width: 8),
                Text('รายรับ'),
              ],
            ),
          ),
          DropdownMenuItem(
            value: 'expense',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.trending_down, size: 16, color: Color(0xFFDA3633)),
                SizedBox(width: 8),
                Text('รายจ่าย'),
              ],
            ),
          ),
        ],
        onChanged: (String? newValue) {
          if (newValue != null && newValue != transactionFilter) {
            setState(() {
              transactionFilter = newValue;
              showAllTransactions = false; // รีเซ็ตการแสดงทั้งหมด
            });
          }
        },
      ),
    );
  }

  Widget _buildTransactionsList() {
    if (filteredTransactions.isEmpty) {
      return _buildEmptyState();
    }

    final displayTransactions = showAllTransactions
        ? filteredTransactions.reversed.toList()
        : filteredTransactions.reversed.take(5).toList();

    return Column(
      children: [
        ...displayTransactions
            .map((transaction) => _buildTransactionItem(transaction))
            .toList(),
        if (filteredTransactions.length > 5) _buildExpandButton(),
      ],
    );
  }

  Widget _buildEmptyState() {
    String emptyMessage;
    IconData emptyIcon;

    switch (transactionFilter) {
      case 'income':
        emptyMessage = 'ยังไม่มีรายรับ';
        emptyIcon = Icons.trending_up;
        break;
      case 'expense':
        emptyMessage = 'ยังไม่มีรายจ่าย';
        emptyIcon = Icons.trending_down;
        break;
      default:
        emptyMessage = 'ยังไม่มีรายการ';
        emptyIcon = Icons.receipt_long;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Column(
        children: [
          Icon(emptyIcon, color: const Color(0xFF7D8590), size: 48),
          const SizedBox(height: 12),
          Text(
            emptyMessage,
            style: const TextStyle(
              color: Color(0xFF7D8590),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'เริ่มต้นการบันทึกรายรับรายจ่าย',
            style: TextStyle(color: Color(0xFF7D8590), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Transaction transaction) {
    final bool isIncome = transaction.type.toLowerCase() == 'income';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          // เพิ่มการแสดง detail popup หรือ navigation
          _showTransactionDetail(transaction);
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF30363D)),
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFF0D1117).withOpacity(0.5),
          ),
          child: Row(
            children: [
              _buildTransactionIcon(isIncome),
              const SizedBox(width: 12),
              _buildTransactionInfo(transaction, isIncome),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionIcon(bool isIncome) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isIncome
            ? const Color(0xFF238636).withOpacity(0.1)
            : const Color(0xFFDA3633).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isIncome
              ? const Color(0xFF238636).withOpacity(0.3)
              : const Color(0xFFDA3633).withOpacity(0.3),
        ),
      ),
      child: Icon(
        isIncome ? Icons.add_circle_outline : Icons.remove_circle_outline,
        color: isIncome ? const Color(0xFF238636) : const Color(0xFFDA3633),
        size: 20,
      ),
    );
  }

  Widget _buildTransactionInfo(Transaction transaction, bool isIncome) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  isIncome ? 'รายรับ' : 'รายจ่าย',
                  style: const TextStyle(
                    color: Color(0xFFE6EDF3),
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                _formatAmount(transaction.amount, isIncome),
                style: TextStyle(
                  color: isIncome
                      ? const Color(0xFF238636)
                      : const Color(0xFFDA3633),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // แสดงวันที่และเวลาในบรรทัดแยกกัน
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                color: const Color(0xFF7D8590),
                size: 14,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _formatDate(transaction.date ?? DateTime.now()),
                  style: const TextStyle(
                    color: Color(0xFF7D8590),
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Icon(Icons.access_time, color: const Color(0xFF7D8590), size: 14),
              const SizedBox(width: 6),
              Text(
                _formatTime(transaction.date ?? DateTime.now()),
                style: const TextStyle(color: Color(0xFF7D8590), fontSize: 13),
              ),
              const SizedBox(width: 12),
              Text(
                _formatDateTime(transaction.date),
                style: const TextStyle(
                  color: Color(0xFF8B5CF6),
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpandButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() {
                showAllTransactions = !showAllTransactions;
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    showAllTransactions ? Icons.expand_less : Icons.expand_more,
                    color: const Color(0xFF238636),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    showAllTransactions
                        ? 'ย่อประวัติ'
                        : 'ดูทั้งหมด (${filteredTransactions.length} รายการ)',
                    style: const TextStyle(
                      color: Color(0xFF238636),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // เพิ่มฟังก์ชันแสดงรายละเอียดของรายการ
  void _showTransactionDetail(Transaction transaction) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final isIncome = transaction.type.toLowerCase() == 'income';
        return AlertDialog(
          backgroundColor: const Color(0xFF21262D),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFF30363D)),
          ),
          title: Row(
            children: [
              Icon(
                isIncome ? Icons.trending_up : Icons.trending_down,
                color: isIncome
                    ? const Color(0xFF238636)
                    : const Color(0xFFDA3633),
              ),
              const SizedBox(width: 8),
              Text(
                isIncome ? 'รายรับ' : 'รายจ่าย',
                style: const TextStyle(
                  color: Color(0xFFE6EDF3),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // แสดงจำนวนเงิน
              const Text(
                'จำนวนเงิน',
                style: TextStyle(color: Color(0xFF7D8590), fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                _formatAmount(transaction.amount, isIncome),
                style: TextStyle(
                  color: isIncome
                      ? const Color(0xFF238636)
                      : const Color(0xFFDA3633),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              // แสดงวันที่และเวลาแบบเต็ม
              const Text(
                'วันที่และเวลา',
                style: TextStyle(color: Color(0xFF7D8590), fontSize: 14),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1117),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF30363D)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          color: Color(0xFF238636),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(transaction.date ?? DateTime.now()),
                          style: const TextStyle(
                            color: Color(0xFFE6EDF3),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          color: Color(0xFF8B5CF6),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_formatTime(transaction.date ?? DateTime.now())} น.',
                          style: const TextStyle(
                            color: Color(0xFFE6EDF3),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'ปิด',
                style: TextStyle(color: Color(0xFF238636)),
              ),
            ),
          ],
        );
      },
    );
  }
}
