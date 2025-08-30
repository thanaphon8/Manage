import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';

// ใส่ไฟล์นี้ในโฟลเดอร์ lib และตั้งชื่อว่า stock_calculator.dart

class StockCalculatorPage extends StatefulWidget {
  @override
  _StockCalculatorPageState createState() => _StockCalculatorPageState();
}

class _StockCalculatorPageState extends State<StockCalculatorPage>
    with TickerProviderStateMixin {
  final TextEditingController _monthlyInvestmentController =
      TextEditingController();
  final TextEditingController _dividendRateController = TextEditingController();

  double monthlyInvestment = 0.0;
  double dividendRate = 0.0;
  bool _showResults = false;

  late AnimationController _resultAnimationController;
  late Animation<double> _resultAnimation;

  @override
  void initState() {
    super.initState();
    _resultAnimationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _resultAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _resultAnimationController,
        curve: Curves.easeOutBack,
      ),
    );
  }

  @override
  void dispose() {
    _resultAnimationController.dispose();
    _monthlyInvestmentController.dispose();
    _dividendRateController.dispose();
    super.dispose();
  }

  String formatCurrency(double amount) {
    if (amount.isNaN || amount.isInfinite) return '0.00';

    try {
      String amountStr = amount.toStringAsFixed(2);
      List<String> parts = amountStr.split('.');
      String wholePart = parts[0];
      String decimalPart = parts.length > 1 ? parts[1] : '00';

      String formattedWhole = '';
      for (int i = 0; i < wholePart.length; i++) {
        if (i > 0 && (wholePart.length - i) % 3 == 0) {
          formattedWhole += ',';
        }
        formattedWhole += wholePart[i];
      }

      return '$formattedWhole.$decimalPart';
    } catch (e) {
      return '0.00';
    }
  }

  // คำนวณเงินลงทุนสะสมใน 1 ปี
  double get yearlyInvestment => monthlyInvestment * 12;

  // คำนวณเงินปันผลต่อปี
  double get yearlyDividend => yearlyInvestment * (dividendRate / 100);

  // คำนวณรวมทั้งหมดต่อปี (เงินลงทุน + ปันผล)
  double get totalYearlyReturn => yearlyInvestment + yearlyDividend;

  // คำนวณรายได้ต่อเดือน
  double get monthlyReturn => totalYearlyReturn / 12;

  // คำนวณรายได้ต่อวัน
  double get dailyReturn => totalYearlyReturn / 365;

  void _calculate() {
    // ตรวจสอบและทำความสะอาดข้อมูลก่อน
    String monthlyText = _monthlyInvestmentController.text.trim();
    String dividendText = _dividendRateController.text.trim();

    if (monthlyText.isEmpty || dividendText.isEmpty) {
      // แสดง SnackBar เมื่อข้อมูลไม่ครบ
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('กรุณากรอกข้อมูลให้ครบถ้วน'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    double? parsedMonthly = double.tryParse(monthlyText);
    double? parsedDividend = double.tryParse(dividendText);

    if (parsedMonthly == null || parsedDividend == null) {
      // แสดง SnackBar เมื่อข้อมูลไม่ถูกต้อง
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('กรุณากรอกตัวเลขที่ถูกต้อง'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (parsedMonthly <= 0 || parsedDividend < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('กรุณากรอกจำนวนเงินที่มากกว่า 0'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // รอให้ animation หยุดก่อน (ถ้ากำลังทำงานอยู่)
    if (_resultAnimationController.isAnimating) {
      _resultAnimationController.stop();
    }

    // อัปเดตค่าและแสดงผล
    setState(() {
      monthlyInvestment = parsedMonthly;
      dividendRate = parsedDividend;
      _showResults = true;
    });

    // รอ 1 frame แล้วค่อยเริ่ม animation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resultAnimationController.reset();
      _resultAnimationController.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isLargeScreen = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AppBar(
              title: Text(
                'คำนวณการลงทุนหุ้น',
                style: TextStyle(color: Color(0xFFE6EDF3)),
              ),
              backgroundColor: Color(0xFF21262D).withOpacity(0.7),
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: Color(0xFFE6EDF3)),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
      ),
      backgroundColor: Color(0xFF0D1117),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: kToolbarHeight + 16,
          left: isLargeScreen ? 24 : 16,
          right: isLargeScreen ? 24 : 16,
          bottom: 16,
        ),
        child: Column(
          children: [
            // Input Section
            _buildInputSection(),
            SizedBox(height: 24),

            // Calculate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF238636),
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'คำนวณ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            SizedBox(height: 24),

            // Results Section
            if (_showResults && monthlyInvestment > 0 && dividendRate >= 0)
              AnimatedBuilder(
                animation: _resultAnimation,
                builder: (context, child) {
                  double animationValue = _resultAnimation.value.clamp(
                    0.0,
                    1.0,
                  );
                  return Transform.scale(
                    scale: animationValue,
                    child: Opacity(
                      opacity: animationValue,
                      child: _buildResultsSection(),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return Card(
      color: Color(0xFF21262D),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ข้อมูลการลงทุน',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE6EDF3),
              ),
            ),
            SizedBox(height: 20),

            // Monthly Investment Input
            Text(
              'จำนวนเงินลงทุนต่อเดือน (บาท)',
              style: TextStyle(
                color: Color(0xFFE6EDF3),
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Color(0xFF0D1117),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF30363D)),
              ),
              child: TextField(
                controller: _monthlyInvestmentController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                style: TextStyle(color: Color(0xFFE6EDF3), fontSize: 18),
                decoration: InputDecoration(
                  hintText: 'เช่น 5000',
                  hintStyle: TextStyle(color: Color(0xFF7D8590)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  prefixIcon: Icon(
                    Icons.monetization_on,
                    color: Color(0xFF238636),
                  ),
                ),
              ),
            ),

            SizedBox(height: 20),

            // Dividend Rate Input
            Text(
              'อัตราเงินปันผลต่อปี (%)',
              style: TextStyle(
                color: Color(0xFFE6EDF3),
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Color(0xFF0D1117),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF30363D)),
              ),
              child: TextField(
                controller: _dividendRateController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                style: TextStyle(color: Color(0xFFE6EDF3), fontSize: 18),
                decoration: InputDecoration(
                  hintText: 'เช่น 4.5',
                  hintStyle: TextStyle(color: Color(0xFF7D8590)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  prefixIcon: Icon(Icons.percent, color: Color(0xFF8B5CF6)),
                ),
              ),
            ),

            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFF238636).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Color(0xFF238636).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Color(0xFF238636), size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'อัตราเงินปันผลเป็นเปอร์เซ็นต์ต่อปีของมูลค่าหุ้นที่ลงทุน',
                      style: TextStyle(color: Color(0xFF238636), fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    return Column(
      children: [
        // Summary Card
        Card(
          color: Color(0xFF21262D),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  Color(0xFF238636).withOpacity(0.1),
                  Color(0xFF8B5CF6).withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Text(
                  'ผลตอบแทนรวมต่อปี',
                  style: TextStyle(color: Color(0xFF7D8590), fontSize: 16),
                ),
                SizedBox(height: 8),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [Color(0xFF238636), Color(0xFF8B5CF6)],
                  ).createShader(bounds),
                  child: Text(
                    '฿${formatCurrency(totalYearlyReturn)}',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSummaryItem(
                      'เงินลงทุน',
                      '฿${formatCurrency(yearlyInvestment)}',
                      Color(0xFF238636),
                      Icons.account_balance_wallet,
                    ),
                    Container(width: 1, height: 40, color: Color(0xFF30363D)),
                    _buildSummaryItem(
                      'เงินปันผล',
                      '฿${formatCurrency(yearlyDividend)}',
                      Color(0xFF8B5CF6),
                      Icons.trending_up,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 16),

        // Breakdown Cards
        Row(
          children: [
            Expanded(
              child: _buildBreakdownCard(
                'รายได้ต่อเดือน',
                monthlyReturn,
                Color(0xFF238636),
                Icons.calendar_month,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildBreakdownCard(
                'รายได้ต่อวัน',
                dailyReturn,
                Color(0xFF8B5CF6),
                Icons.today,
              ),
            ),
          ],
        ),

        SizedBox(height: 16),

        // Investment Details
        _buildInvestmentDetails(),
      ],
    );
  }

  Widget _buildSummaryItem(
    String title,
    String amount,
    Color color,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        SizedBox(height: 4),
        Text(title, style: TextStyle(color: Color(0xFF7D8590), fontSize: 12)),
        Text(
          amount,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildBreakdownCard(
    String title,
    double amount,
    Color color,
    IconData icon,
  ) {
    return Card(
      color: Color(0xFF21262D),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(color: Color(0xFF7D8590), fontSize: 14),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4),
            Text(
              '฿${formatCurrency(amount)}',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvestmentDetails() {
    return Card(
      color: Color(0xFF21262D),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'รายละเอียดการลงทุน',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE6EDF3),
              ),
            ),
            SizedBox(height: 16),
            _buildDetailRow(
              'เงินลงทุนต่อเดือน',
              '฿${formatCurrency(monthlyInvestment)}',
              Icons.monetization_on,
              Color(0xFF238636),
            ),
            _buildDetailRow(
              'อัตราเงินปันผลต่อปี',
              '${dividendRate.toStringAsFixed(2)}%',
              Icons.percent,
              Color(0xFF8B5CF6),
            ),
            _buildDetailRow(
              'เงินลงทุนสะสมต่อปี',
              '฿${formatCurrency(yearlyInvestment)}',
              Icons.account_balance,
              Color(0xFF238636),
            ),
            _buildDetailRow(
              'เงินปันผลต่อปี',
              '฿${formatCurrency(yearlyDividend)}',
              Icons.trending_up,
              Color(0xFF8B5CF6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFF30363D)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Color(0xFFE6EDF3),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
