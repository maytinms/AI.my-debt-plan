import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/debt_model.dart';
import '../services/database_service.dart';
import 'platform_detail_screen.dart';
import 'add_platform_screen.dart';
import 'edit_platform_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _db = DatabaseService();
  double _totalDebt = 0;
  double _totalPaid = 0;
  double _totalPending = 0;
  int _platformCount = 0;
  List<MonthlySummary> _monthlyData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final platforms = await _db.getAllPlatforms();
      _totalDebt = platforms.fold(0.0, (sum, p) => sum + p.totalAmount);
      _platformCount = platforms.length;
      _totalPaid = await _db.getTotalPaidAmount();
      _totalPending = await _db.getTotalPendingAmount();
      _monthlyData = await _db.getMonthlySummary();
    } catch (e) {
      debugPrint('加载数据失败: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的上岸计划'), centerTitle: true),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : RefreshIndicator(
            onRefresh: _loadData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOverviewCard(),
                  const SizedBox(height: 20),
                  if (_monthlyData.isNotEmpty) ...[_buildChartCard(), const SizedBox(height: 20)],
                  _buildQuickActions(),
                  const SizedBox(height: 24),
                  Center(child: Text('Powered BY @MayTinms - V1.1.2', style: TextStyle(color: Colors.grey.shade400, fontSize: 12))),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildOverviewCard() {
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
            colors: [Colors.blue.shade700, Colors.blue.shade900],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('总债务概况', style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(FormatUtils.formatCurrency(_totalDebt), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                    const Text('总债务金额', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withAlpha(51), borderRadius: BorderRadius.circular(20)),
                  child: Text('$_platformCount 个平台', style: const TextStyle(color: Colors.white, fontSize: 14)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: Colors.white30),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(FormatUtils.formatCurrency(_totalPaid), style: const TextStyle(color: Colors.greenAccent, fontSize: 20, fontWeight: FontWeight.bold)),
                      const Text('已还金额', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(FormatUtils.formatCurrency(_totalPending), style: const TextStyle(color: Colors.orangeAccent, fontSize: 20, fontWeight: FontWeight.bold)),
                      const Text('待还金额', style: TextStyle(color: Colors.white70, fontSize: 12)),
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

  Widget _buildChartCard() {
    final currentYear = FormatUtils.getCurrentYear();
    final currentMonth = FormatUtils.getCurrentMonth();
    final recentData = _monthlyData.where((m) {
      final idx = m.year * 12 + m.month;
      final curIdx = currentYear * 12 + currentMonth;
      return idx >= curIdx && idx <= curIdx + 5;
    }).where((m) => m.totalPayment > 0 || m.paidAmount > 0).toList();
    
    if (recentData.isEmpty) return const SizedBox.shrink();
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('月度还款趋势', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: recentData.map((m) => m.totalPayment).reduce((a, b) => a > b ? a : b) * 1.2,
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() < recentData.length) {
                            return Text(recentData[value.toInt()].month.toString() + '月', style: const TextStyle(fontSize: 10));
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: 1000,
                        getTitlesWidget: (value, meta) {
                          if (value == 0 || value % 1000 == 0) {
                            return Text('¥' + (value / 1000).toStringAsFixed(0) + 'K', style: const TextStyle(fontSize: 10));
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: recentData.asMap().entries.map((e) {
                    final total = (e.value.totalPayment * 100).round() / 100;
                    Color barColor;
                    if (e.value.paymentRate >= 100) {
                      barColor = Colors.green; // 已还清
                    } else if (e.value.paidAmount > 0) {
                      barColor = Colors.blue; // 部分还款
                    } else {
                      barColor = Colors.orange; // 待还
                    }
                    return BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: total,
                          color: barColor,
                          width: 16,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _legendItem('已还清', Colors.green),
                const SizedBox(width: 16),
                _legendItem('部分还款', Colors.blue),
                const SizedBox(width: 16),
                _legendItem('待还', Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('快捷操作', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _actionBtn(Icons.add_circle, '手动添加', Colors.purple, _addPlatform)),
                const SizedBox(width: 12),
                Expanded(child: _actionBtn(Icons.list_alt, '平台列表', Colors.green, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlatformListScreen())).then((_) => _loadData()))),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _actionBtn(Icons.analytics, '数据统计', Colors.orange, _showStats)),
                const SizedBox(width: 12),
                Expanded(child: _actionBtn(Icons.calendar_month, '每月待还', Colors.teal, _showMonthly)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: color.withAlpha(25), borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Future<void> _addPlatform() async {
    final r = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const AddPlatformScreen()));
    if (r == true) _loadData();
  }

  void _showStats() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _StatsSheet(totalDebt: _totalDebt, totalPaid: _totalPaid, totalPending: _totalPending, platformCount: _platformCount),
    );
  }

  void _showMonthly() {
    final y = FormatUtils.getCurrentYear();
    final m = FormatUtils.getCurrentMonth();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _MonthlySheet(monthlyData: _monthlyData, startYear: y, startMonth: m),
    );
  }
}

class _StatsSheet extends StatelessWidget {
  final double totalDebt;
  final double totalPaid;
  final double totalPending;
  final int platformCount;
  
  const _StatsSheet({required this.totalDebt, required this.totalPaid, required this.totalPending, required this.platformCount});
  
  @override
  Widget build(BuildContext context) {
    final rate = totalDebt > 0 ? totalPaid / totalDebt * 100 : 0.0;
    return Container(
      padding: const EdgeInsets.all(20),
      child: ListView(
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          const Text('数据统计', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _statCard('总债务金额', FormatUtils.formatCurrency(totalDebt), Icons.account_balance_wallet, Colors.blue),
          const SizedBox(height: 12),
          _statCard('已还金额', FormatUtils.formatCurrency(totalPaid), Icons.check_circle, Colors.green),
          const SizedBox(height: 12),
          _statCard('待还金额', FormatUtils.formatCurrency(totalPending), Icons.pending, Colors.orange),
          const SizedBox(height: 12),
          _statCard('平台数量', platformCount.toString() + ' 个', Icons.apps, Colors.purple),
          const SizedBox(height: 12),
          _statCard('总体还款率', FormatUtils.formatPercent(rate), Icons.pie_chart, Colors.teal),
        ],
      ),
    );
  }
  
  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withAlpha(25), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlySheet extends StatelessWidget {
  final List<MonthlySummary> monthlyData;
  final int startYear;
  final int startMonth;
  
  const _MonthlySheet({required this.monthlyData, required this.startYear, required this.startMonth});
  
  @override
  Widget build(BuildContext context) {
    final filtered = monthlyData.where((m) {
      final idx = m.year * 12 + m.month;
      return idx >= startYear * 12 + startMonth;
    }).toList()
      ..sort((a, b) => (a.year * 12 + a.month).compareTo(b.year * 12 + b.month));
    
    final totalPending = filtered.fold(0.0, (sum, m) => sum + m.pendingAmount);
    
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('每月待还', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(16)),
                child: Text('待还 ' + FormatUtils.formatCurrency(totalPending), style: TextStyle(color: Colors.orange.shade700, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('从 ' + startYear.toString() + ' 年 ' + startMonth.toString() + ' 月起', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 16),
          Flexible(
            child: filtered.isEmpty 
              ? const Center(child: Text('暂无还款计划', style: TextStyle(color: Colors.grey)))
              : ListView.builder(shrinkWrap: true, itemCount: filtered.length, itemBuilder: (_, i) => _payItem(filtered[i])),
          ),
        ],
      ),
    );
  }
  
  Widget _payItem(MonthlySummary m) {
    Color statusColor;
    String statusText;
    if (m.paymentRate >= 100) {
      statusColor = Colors.green;
      statusText = '已还清';
    } else if (m.paidAmount > 0) {
      statusColor = Colors.blue;
      statusText = '部分还款';
    } else {
      statusColor = Colors.orange;
      statusText = '待还';
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          Container(
            width: 50,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
            child: Text(m.month.toString() + '月', textAlign: TextAlign.center, style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.year.toString() + '年', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: statusColor.withAlpha(25), borderRadius: BorderRadius.circular(4)),
                  child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(FormatUtils.formatCurrency(m.pendingAmount), style: TextStyle(fontWeight: FontWeight.bold, color: m.pendingAmount > 0 ? Colors.orange : Colors.green)),
              if (m.paidAmount > 0) Text('已还 ' + FormatUtils.formatCurrency(m.paidAmount), style: TextStyle(fontSize: 10, color: Colors.green.shade600)),
            ],
          ),
        ],
      ),
    );
  }
}

class PlatformListScreen extends StatefulWidget {
  const PlatformListScreen({super.key});
  @override
  State<PlatformListScreen> createState() => _PlatformListScreenState();
}

class _PlatformListScreenState extends State<PlatformListScreen> {
  final _db = DatabaseService();
  List<DebtPlatform> _list = [];
  bool _loading = true;
  
  @override
  void initState() {
    super.initState();
    _load();
  }
  
  Future<void> _load() async {
    setState(() => _loading = true);
    _list = await _db.getAllPlatforms();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('平台列表'),
        actions: _list.isNotEmpty ? [
          IconButton(icon: const Icon(Icons.delete_sweep), onPressed: _clearAll),
        ] : null,
      ),
      body: _loading 
        ? const Center(child: CircularProgressIndicator())
        : _list.isEmpty 
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_open, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('暂无平台数据', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('请先添加数据', style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _list.length,
                itemBuilder: (_, i) => _card(_list[i]),
              ),
            ),
    );
  }

  Widget _card(DebtPlatform p) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlatformDetailScreen(platformId: p.id!))).then((_) => _load()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.account_balance, color: Colors.blue.shade700),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.platformName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('总额: ' + FormatUtils.formatCurrency(p.totalAmount) + ' | 每月' + p.dueDay.toString() + '日', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(FormatUtils.formatCurrency(p.pendingAmount), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange.shade700)),
                  Text('待还', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                ],
              ),
              IconButton(
                icon: Icon(Icons.edit, color: Colors.blue.shade400, size: 20),
                onPressed: () async {
                  final r = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => EditPlatformScreen(platform: p)));
                  if (r == true) _load();
                },
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _clearAll() async {
    final c = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('确认清空'),
        content: const Text('确定清空所有数据?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('确认'),
          ),
        ],
      ),
    );
    if (c == true) {
      await _db.clearAllData();
      _load();
    }
  }
}
