import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/debt_model.dart';
import '../services/database_service.dart';

/// 手动添加平台页面
class AddPlatformScreen extends StatefulWidget {
  const AddPlatformScreen({super.key});
  
  @override
  State<AddPlatformScreen> createState() => _AddPlatformScreenState();
}

class _AddPlatformScreenState extends State<AddPlatformScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseService();
  
  final _platformNameController = TextEditingController();
  final _totalAmountController = TextEditingController();
  final _dueDayController = TextEditingController(text: '15');
  
  int _startYear = DateTime.now().year;
  int _endYear = DateTime.now().year;
  int _calcStartMonth = 1;
  int _calcEndMonth = 12;
  final int _minYear = 2020;
  final int _maxYear = 2035;
  
  final Map<int, TextEditingController> _monthlyControllers = {};
  
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _initControllers();
  }
  
  void _initControllers() {
    _monthlyControllers.clear();
    for (int year = _startYear; year <= _endYear; year++) {
      for (int month = 1; month <= 12; month++) {
        final key = year * 12 + month;
        _monthlyControllers[key] = TextEditingController();
      }
    }
  }
  
  void _updateYearRange() {
    for (var controller in _monthlyControllers.values) {
      controller.dispose();
    }
    _monthlyControllers.clear();
    for (int year = _startYear; year <= _endYear; year++) {
      for (int month = 1; month <= 12; month++) {
        final key = year * 12 + month;
        _monthlyControllers[key] = TextEditingController();
      }
    }
    setState(() {});
  }
  
  @override
  void dispose() {
    _platformNameController.dispose();
    _totalAmountController.dispose();
    _dueDayController.dispose();
    for (var controller in _monthlyControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
  
  int get _totalMonths => (_endYear - _startYear + 1) * 12;
  
  void _showSnackBar(String message, {Color? bgColor}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height - 100, left: 16, right: 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('手动添加平台'), centerTitle: true),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildBasicInfoSection(),
            const SizedBox(height: 24),
            _buildYearRangeSection(),
            const SizedBox(height: 24),
            _buildQuickActions(),
            const SizedBox(height: 24),
            _buildMonthlyPaymentsSection(),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildBasicInfoSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('平台信息', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _platformNameController,
              decoration: const InputDecoration(labelText: '平台名称', hintText: '例如：蚂蚁借呗', prefixIcon: Icon(Icons.account_balance), border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? '请输入平台名称' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _totalAmountController,
              decoration: const InputDecoration(labelText: '总债务金额', hintText: '例如：10000', prefixIcon: Icon(Icons.attach_money), border: OutlineInputBorder(), suffixText: '元'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
              validator: (v) {
                if (v == null || v.isEmpty) return '请输入总债务金额';
                final amt = double.tryParse(v);
                return (amt == null || amt <= 0) ? '请输入有效的金额' : null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dueDayController,
              decoration: const InputDecoration(labelText: '每月还款日', hintText: '例如：15', prefixIcon: Icon(Icons.calendar_today), border: OutlineInputBorder(), suffixText: '日'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
              validator: (v) {
                if (v == null || v.isEmpty) return '请输入还款日';
                final day = int.tryParse(v);
                return (day == null || day < 1 || day > 28) ? '请输入1-28之间的日期' : null;
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildYearRangeSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('还款周期（支持跨年）', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('共 $_totalMonths 个月', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _startYear,
                    decoration: const InputDecoration(labelText: '起始年份', border: OutlineInputBorder()),
                    items: List.generate(_maxYear - _minYear + 1, (i) => _minYear + i).map((y) => DropdownMenuItem(value: y, child: Text('$y年'))).toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _startYear = v;
                          if (_startYear > _endYear) _endYear = _startYear;
                          _updateYearRange();
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.arrow_forward, color: Colors.grey),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _endYear,
                    decoration: const InputDecoration(labelText: '结束年份', border: OutlineInputBorder()),
                    items: List.generate(_maxYear - _minYear + 1, (i) => _minYear + i).where((y) => y >= _startYear).map((y) => DropdownMenuItem(value: y, child: Text('$y年'))).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() { _endYear = v; _updateYearRange(); });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildQuickActions() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('快速设置', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('从'),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _calcStartMonth,
                  underline: const SizedBox(),
                  items: List.generate(12, (i) => i + 1).map((m) => DropdownMenuItem(value: m, child: Text('$m月'))).toList(),
                  onChanged: (v) { if (v != null) setState(() { _calcStartMonth = v; if (_calcStartMonth > _calcEndMonth) _calcEndMonth = _calcStartMonth; }); },
                ),
                const Text('到'),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _calcEndMonth,
                  underline: const SizedBox(),
                  items: List.generate(12, (i) => i + 1).where((m) => m >= _calcStartMonth).map((m) => DropdownMenuItem(value: m, child: Text('$m月'))).toList(),
                  onChanged: (v) { if (v != null) setState(() => _calcEndMonth = v); },
                ),
                const Text('计算'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: OutlinedButton.icon(onPressed: _setEqualPayments, icon: const Icon(Icons.equalizer, size: 18), label: const Text('等额本息'))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton.icon(onPressed: _setFirstMonthOnly, icon: const Icon(Icons.filter_1, size: 18), label: const Text('首月全额'))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton.icon(onPressed: _clearAll, icon: const Icon(Icons.clear_all, size: 18), label: const Text('清空'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMonthlyPaymentsSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('每月还款金额', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('点击金额可单独修改', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            const SizedBox(height: 16),
            ...List.generate(_endYear - _startYear + 1, (i) => _buildYearSection(_startYear + i)),
          ],
        ),
      ),
    );
  }
  
  Widget _buildYearSection(int year) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
          child: Text('$year年', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: List.generate(12, (i) {
            final month = i + 1;
            final key = year * 12 + month;
            return SizedBox(
              width: 85,
              child: TextFormField(
                controller: _monthlyControllers[key],
                decoration: InputDecoration(labelText: '${month}月', hintText: '0', border: const OutlineInputBorder(), contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8), suffixText: '元', isDense: true),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
  
  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submitForm,
      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('保存平台', style: TextStyle(fontSize: 16)),
    );
  }
  
  void _setEqualPayments() {
    final totalAmount = double.tryParse(_totalAmountController.text) ?? 0;
    if (totalAmount <= 0) { _showSnackBar('请先输入总债务金额', bgColor: Colors.red); return; }
    int monthsCount = 0;
    for (int year = _startYear; year <= _endYear; year++) {
      for (int month = 1; month <= 12; month++) {
        if (year == _startYear && month < _calcStartMonth) continue;
        if (year == _endYear && month > _calcEndMonth) continue;
        monthsCount++;
      }
    }
    final monthlyAmount = totalAmount / monthsCount;
    setState(() {
      for (var controller in _monthlyControllers.values) controller.text = '0';
      for (int year = _startYear; year <= _endYear; year++) {
        for (int month = 1; month <= 12; month++) {
          if (year == _startYear && month < _calcStartMonth) continue;
          if (year == _endYear && month > _calcEndMonth) continue;
          _monthlyControllers[year * 12 + month]?.text = monthlyAmount.toStringAsFixed(2);
        }
      }
    });
    _showSnackBar('已从 $_calcStartMonthLabel 到 $_calcEndMonthLabel 设置等额本息，每月 ${FormatUtils.formatCurrency(monthlyAmount)}');
  }
  
  void _setFirstMonthOnly() {
    final totalAmount = double.tryParse(_totalAmountController.text) ?? 0;
    if (totalAmount <= 0) { _showSnackBar('请先输入总债务金额', bgColor: Colors.red); return; }
    setState(() {
      for (var controller in _monthlyControllers.values) controller.text = '0';
      for (int year = _startYear; year <= _endYear; year++) {
        for (int month = 1; month <= 12; month++) {
          if (year == _startYear && month < _calcStartMonth) continue;
          final key = year * 12 + month;
          final isFirst = (year == _startYear && month == _calcStartMonth);
          _monthlyControllers[key]?.text = isFirst ? totalAmount.toStringAsFixed(2) : '0';
          if (isFirst) break;
        }
      }
    });
    _showSnackBar('已从 $_calcStartMonthLabel 设置首月全额 ${FormatUtils.formatCurrency(totalAmount)}');
  }
  
  void _clearAll() {
    setState(() { for (var c in _monthlyControllers.values) c.text = ''; });
    _showSnackBar('已清空所有金额');
  }
  
  String get _calcStartMonthLabel => '$_calcStartMonth月';
  String get _calcEndMonthLabel => '$_calcEndMonth月';
  
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    final hasPayment = _monthlyControllers.values.any((c) => (double.tryParse(c.text) ?? 0) > 0);
    if (!hasPayment) { _showSnackBar('请至少填写一个月的还款金额', bgColor: Colors.red); return; }
    setState(() => _isLoading = true);
    try {
      final monthlyPayments = <int, double>{};
      int monthIndex = 0;
      for (int year = _startYear; year <= _endYear; year++) {
        for (int month = 1; month <= 12; month++) {
          final amount = double.tryParse(_monthlyControllers[year * 12 + month]?.text ?? '') ?? 0;
          if (amount > 0) monthlyPayments[monthIndex] = amount;
          monthIndex++;
        }
      }
      final platform = DebtPlatform(platformName: _platformNameController.text.trim(), totalAmount: double.parse(_totalAmountController.text), dueDay: int.parse(_dueDayController.text), monthlyPayments: monthlyPayments, year: _startYear);
      final platformId = await _db.insertPlatform(platform);
      final records = <PaymentRecord>[];
      monthIndex = 0;
      for (int year = _startYear; year <= _endYear; year++) {
        for (int month = 1; month <= 12; month++) {
          final amount = double.tryParse(_monthlyControllers[year * 12 + month]?.text ?? '') ?? 0;
          if (amount > 0) records.add(PaymentRecord(platformId: platformId, year: year, month: month, amount: amount, isPaid: false));
          monthIndex++;
        }
      }
      if (records.isNotEmpty) await _db.batchInsertPaymentRecords(records);
      if (mounted) { _showSnackBar('平台添加成功！', bgColor: Colors.green); Navigator.pop(context, true); }
    } catch (e) {
      if (mounted) _showSnackBar('保存失败: $e', bgColor: Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
