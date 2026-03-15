import 'package:intl/intl.dart';

/// 平台还款记录模型
class DebtPlatform {
  final int? id;
  final String platformName;
  final double totalAmount;
  final int dueDay; // 每月几号还款
  final Map<int, double> monthlyPayments; // 月份 -> 还款金额
  final int year;
  
  DebtPlatform({
    this.id,
    required this.platformName,
    required this.totalAmount,
    required this.dueDay,
    required this.monthlyPayments,
    required this.year,
  });
  
  /// 获取指定月份的待还款金额
  double getPaymentForMonth(int month) {
    return monthlyPayments[month] ?? 0.0;
  }
  
  /// 获取已还总额
  double get paidAmount {
    return monthlyPayments.values.fold(0.0, (sum, val) => sum + val);
  }
  
  /// 获取待还总额
  double get pendingAmount {
    return totalAmount - paidAmount;
  }
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'platformName': platformName,
      'totalAmount': totalAmount,
      'dueDay': dueDay,
      'year': year,
    };
  }
  
  factory DebtPlatform.fromMap(Map<String, dynamic> map) {
    return DebtPlatform(
      id: map['id'],
      platformName: map['platformName'],
      totalAmount: map['totalAmount'],
      dueDay: map['dueDay'],
      monthlyPayments: {},
      year: map['year'],
    );
  }
}

/// 月度汇总模型
class MonthlySummary {
  final int year;
  final int month;
  final double totalPayment;
  final double paidAmount;
  final double pendingAmount;
  final int platformCount;
  
  MonthlySummary({
    required this.year,
    required this.month,
    required this.totalPayment,
    required this.paidAmount,
    required this.pendingAmount,
    required this.platformCount,
  });
  
  double get paymentRate => totalPayment > 0 ? (paidAmount / totalPayment) * 100 : 0;
}

/// 还款记录模型（用于跟踪已还/待还状态）
class PaymentRecord {
  final int? id;
  final int platformId;
  final int year;
  final int month;
  final double amount;
  final bool isPaid;
  final DateTime? paidDate;
  final DateTime createdAt;
  
  PaymentRecord({
    this.id,
    required this.platformId,
    required this.year,
    required this.month,
    required this.amount,
    this.isPaid = false,
    this.paidDate,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'platformId': platformId,
      'year': year,
      'month': month,
      'amount': amount,
      'isPaid': isPaid ? 1 : 0,
      'paidDate': paidDate?.millisecondsSinceEpoch,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
  
  factory PaymentRecord.fromMap(Map<String, dynamic> map) {
    return PaymentRecord(
      id: map['id'],
      platformId: map['platformId'],
      year: map['year'],
      month: map['month'],
      amount: map['amount'],
      isPaid: map['isPaid'] == 1,
      paidDate: map['paidDate'] != null 
        ? DateTime.fromMillisecondsSinceEpoch(map['paidDate']) 
        : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
    );
  }
  
  PaymentRecord copyWith({
    int? id,
    int? platformId,
    int? year,
    int? month,
    double? amount,
    bool? isPaid,
    DateTime? paidDate,
    DateTime? createdAt,
  }) {
    return PaymentRecord(
      id: id ?? this.id,
      platformId: platformId ?? this.platformId,
      year: year ?? this.year,
      month: month ?? this.month,
      amount: amount ?? this.amount,
      isPaid: isPaid ?? this.isPaid,
      paidDate: paidDate ?? this.paidDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// 格式化工具类
class FormatUtils {
  static final NumberFormat _currencyFormat = NumberFormat('#,##0.00');
  static final NumberFormat _percentFormat = NumberFormat('0.0');
  
  /// 格式化金额（解决浮点数精度问题）
  static String formatCurrency(double amount) {
    // 使用 round 到分，避免浮点数精度问题
    final rounded = (amount * 100).round() / 100;
    return '¥${_currencyFormat.format(rounded)}';
  }
  
  /// 格式化百分比
  static String formatPercent(double percent) {
    return '${_percentFormat.format(percent)}%';
  }
  
  /// 格式化日期
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
  
  /// 格式化月份
  static String formatMonth(int year, int month) {
    return '$year年${month}月';
  }
  
  /// 获取当前月份
  static int getCurrentMonth() {
    return DateTime.now().month;
  }
  
  /// 获取当前年份
  static int getCurrentYear() {
    return DateTime.now().year;
  }
}
