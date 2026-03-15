import 'package:flutter/material.dart';
import '../models/debt_model.dart';
import '../services/database_service.dart';

/// 平台详情页面
class PlatformDetailScreen extends StatefulWidget {
  final int platformId;
  
  const PlatformDetailScreen({super.key, required this.platformId});
  
  @override
  State<PlatformDetailScreen> createState() => _PlatformDetailScreenState();
}

class _PlatformDetailScreenState extends State<PlatformDetailScreen> {
  final DatabaseService _db = DatabaseService();
  
  DebtPlatform? _platform;
  List<PaymentRecord> _paymentRecords = [];
  bool _isLoading = true;
  
  void _showSnackBar(String message, {Color? bgColor}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: bgColor, behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height - 100, left: 16, right: 16), duration: const Duration(seconds: 2)),
    );
  }
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    _platform = await _db.getPlatformById(widget.platformId);
    if (_platform != null) {
      _paymentRecords = await _db.getPaymentRecordsByPlatform(widget.platformId);
    }
    
    setState(() => _isLoading = false);
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_platform?.platformName ?? '平台详情'),
        actions: [
          if (_platform != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deletePlatform,
              tooltip: '删除平台',
            ),
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _platform == null
          ? const Center(child: Text('平台不存在'))
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderCard(),
                    const SizedBox(height: 20),
                    _buildPaymentList(),
                  ],
                ),
              ),
            ),
    );
  }
  
  Widget _buildHeaderCard() {
    final platform = _platform!;
    final paidCount = _paymentRecords.where((r) => r.isPaid).length;
    final pendingCount = _paymentRecords.length - paidCount;
    
    // 从还款记录中计算已还和待还金额（修复跨年计算问题）
    final paidAmount = _paymentRecords
        .where((r) => r.isPaid)
        .fold(0.0, (sum, r) => sum + r.amount);
    final pendingAmount = _paymentRecords
        .where((r) => !r.isPaid)
        .fold(0.0, (sum, r) => sum + r.amount);
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.teal.shade700,
              Colors.teal.shade900,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  platform.platformName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '每月${platform.dueDay}日',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              FormatUtils.formatCurrency(platform.totalAmount),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              '总债务金额',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.white30),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.greenAccent, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '$paidCount 期已还',
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        FormatUtils.formatCurrency(paidAmount),
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.pending, color: Colors.orangeAccent, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '$pendingCount 期待还',
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        FormatUtils.formatCurrency(pendingAmount),
                        style: const TextStyle(
                          color: Colors.orangeAccent,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildPaymentList() {
    // 按年份分组
    final groupedRecords = <int, List<PaymentRecord>>{};
    for (var record in _paymentRecords) {
      groupedRecords.putIfAbsent(record.year, () => []).add(record);
    }
    
    final years = groupedRecords.keys.toList()..sort();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '还款计划',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...years.map((year) => _buildYearSection(year, groupedRecords[year]!)),
      ],
    );
  }
  
  Widget _buildYearSection(int year, List<PaymentRecord> records) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$year年',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...records.map((record) => _buildPaymentItem(record)),
          ],
        ),
      ),
    );
  }
  
  Widget _buildPaymentItem(PaymentRecord record) {
    final isCurrentMonth = record.year == FormatUtils.getCurrentYear() && 
                           record.month == FormatUtils.getCurrentMonth();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isCurrentMonth ? Colors.orange.shade50 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: isCurrentMonth ? Border.all(color: Colors.orange, width: 1) : null,
      ),
      child: InkWell(
        onTap: () => _togglePaymentStatus(record),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Checkbox(
                value: record.isPaid,
                onChanged: (value) => _togglePaymentStatus(record),
                activeColor: Colors.green,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${record.month}月',
                      style: TextStyle(
                        fontWeight: isCurrentMonth ? FontWeight.bold : FontWeight.normal,
                        color: record.isPaid ? Colors.grey : Colors.black87,
                      ),
                    ),
                    Text(
                      record.isPaid 
                        ? '已还 (${record.paidDate != null ? FormatUtils.formatDate(record.paidDate!) : ''})'
                        : (isCurrentMonth ? '本期待还' : '待还'),
                      style: TextStyle(
                        color: record.isPaid ? Colors.green : (isCurrentMonth ? Colors.orange : Colors.grey),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                FormatUtils.formatCurrency(record.amount),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: record.isPaid ? Colors.green : Colors.black87,
                  decoration: record.isPaid ? TextDecoration.lineThrough : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Future<void> _togglePaymentStatus(PaymentRecord record) async {
    final newStatus = !record.isPaid;
    await _db.updatePaymentStatus(record.id!, newStatus);
    _loadData();
    if (mounted) _showSnackBar(newStatus ? '已标记为已还' : '已标记为未还');
  }
  
  Future<void> _deletePlatform() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除此平台吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      await _db.deletePlatform(widget.platformId);
      if (mounted) { Navigator.pop(context); _showSnackBar('平台已删除'); }
    }
  }
}
