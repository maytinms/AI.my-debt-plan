import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/debt_model.dart';

/// 数据库服务
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();
  
  Database? _database;
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'debt_tracker.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    // 平台表
    await db.execute('''
      CREATE TABLE platforms(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        platformName TEXT NOT NULL,
        totalAmount REAL NOT NULL,
        dueDay INTEGER NOT NULL,
        year INTEGER NOT NULL
      )
    ''');
    
    // 还款记录表
    await db.execute('''
      CREATE TABLE payment_records(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        platformId INTEGER NOT NULL,
        year INTEGER NOT NULL,
        month INTEGER NOT NULL,
        amount REAL NOT NULL,
        isPaid INTEGER DEFAULT 0,
        paidDate INTEGER,
        createdAt INTEGER NOT NULL,
        FOREIGN KEY (platformId) REFERENCES platforms(id) ON DELETE CASCADE
      )
    ''');
    
    // 创建索引
    await db.execute('CREATE INDEX idx_payment_platform ON payment_records(platformId)');
    await db.execute('CREATE INDEX idx_payment_date ON payment_records(year, month)');
  }
  
  // ==================== 平台操作 ====================
  
  /// 添加平台
  Future<int> insertPlatform(DebtPlatform platform) async {
    final db = await database;
    return await db.insert('platforms', platform.toMap());
  }
  
  /// 获取所有平台
  Future<List<DebtPlatform>> getAllPlatforms() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('platforms');
    return List.generate(maps.length, (i) => DebtPlatform.fromMap(maps[i]));
  }
  
  /// 根据ID获取平台
  Future<DebtPlatform?> getPlatformById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'platforms',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    final platform = DebtPlatform.fromMap(maps.first);
    // 获取该平台的月度还款记录
    final payments = await getPaymentRecordsByPlatform(id);
    final monthlyPayments = <int, double>{};
    for (var payment in payments) {
      monthlyPayments[payment.month] = payment.amount;
    }
    return DebtPlatform(
      id: platform.id,
      platformName: platform.platformName,
      totalAmount: platform.totalAmount,
      dueDay: platform.dueDay,
      year: platform.year,
      monthlyPayments: monthlyPayments,
    );
  }
  
  /// 更新平台
  Future<int> updatePlatform(DebtPlatform platform) async {
    final db = await database;
    return await db.update(
      'platforms',
      platform.toMap(),
      where: 'id = ?',
      whereArgs: [platform.id],
    );
  }
  
  /// 删除平台
  Future<int> deletePlatform(int id) async {
    final db = await database;
    // 先删除相关的还款记录
    await db.delete('payment_records', where: 'platformId = ?', whereArgs: [id]);
    return await db.delete('platforms', where: 'id = ?', whereArgs: [id]);
  }
  
  /// 清空所有数据
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('payment_records');
    await db.delete('platforms');
  }
  
  // ==================== 还款记录操作 ====================
  
  /// 添加还款记录
  Future<int> insertPaymentRecord(PaymentRecord record) async {
    final db = await database;
    return await db.insert('payment_records', record.toMap());
  }
  
  /// 批量添加还款记录
  Future<void> batchInsertPaymentRecords(List<PaymentRecord> records) async {
    final db = await database;
    final batch = db.batch();
    for (var record in records) {
      batch.insert('payment_records', record.toMap());
    }
    await batch.commit(noResult: true);
  }
  
  /// 获取平台的所有还款记录
  Future<List<PaymentRecord>> getPaymentRecordsByPlatform(int platformId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'payment_records',
      where: 'platformId = ?',
      whereArgs: [platformId],
      orderBy: 'year ASC, month ASC',
    );
    return List.generate(maps.length, (i) => PaymentRecord.fromMap(maps[i]));
  }
  
  /// 获取指定年月的所有还款记录
  Future<List<PaymentRecord>> getPaymentRecordsByMonth(int year, int month) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'payment_records',
      where: 'year = ? AND month = ?',
      whereArgs: [year, month],
    );
    return List.generate(maps.length, (i) => PaymentRecord.fromMap(maps[i]));
  }
  
  /// 删除平台的所有还款记录
  Future<int> deletePaymentRecordsByPlatform(int platformId) async {
    final db = await database;
    return await db.delete(
      'payment_records',
      where: 'platformId = ?',
      whereArgs: [platformId],
    );
  }
  
  /// 更新还款记录状态（标记为已还/未还）
  Future<int> updatePaymentStatus(int recordId, bool isPaid) async {
    final db = await database;
    return await db.update(
      'payment_records',
      {
        'isPaid': isPaid ? 1 : 0,
        'paidDate': isPaid ? DateTime.now().millisecondsSinceEpoch : null,
      },
      where: 'id = ?',
      whereArgs: [recordId],
    );
  }
  
  // ==================== 统计操作 ====================
  
  /// 获取总待还款金额
  Future<double> getTotalPendingAmount() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total FROM payment_records WHERE isPaid = 0
    ''');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
  
  /// 获取总已还金额
  Future<double> getTotalPaidAmount() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total FROM payment_records WHERE isPaid = 1
    ''');
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
  
  /// 获取月度汇总（支持多年）
  Future<List<MonthlySummary>> getMonthlySummary({int? startYear, int? endYear}) async {
    final db = await database;
    final List<MonthlySummary> summaries = [];
    
    // 如果没有指定年份范围，获取所有年份
    List<int> years = [];
    if (startYear != null && endYear != null) {
      for (int y = startYear; y <= endYear; y++) {
        years.add(y);
      }
    } else {
      // 获取数据库中的所有年份
      final yearResult = await db.rawQuery(
        'SELECT DISTINCT year FROM payment_records ORDER BY year'
      );
      years = yearResult.map((r) => r['year'] as int).toList();
    }
    
    for (int year in years) {
      for (int month = 1; month <= 12; month++) {
        final result = await db.rawQuery('''
          SELECT 
            COUNT(DISTINCT platformId) as platformCount,
            SUM(amount) as totalPayment,
            SUM(CASE WHEN isPaid = 1 THEN amount ELSE 0 END) as paidAmount
          FROM payment_records 
          WHERE year = ? AND month = ?
        ''', [year, month]);
        
        final row = result.first;
        final totalPayment = (row['totalPayment'] as num?)?.toDouble() ?? 0.0;
        final paidAmount = (row['paidAmount'] as num?)?.toDouble() ?? 0.0;
        
        if (totalPayment > 0 || paidAmount > 0) {
          summaries.add(MonthlySummary(
            year: year,
            month: month,
            totalPayment: totalPayment,
            paidAmount: paidAmount,
            pendingAmount: totalPayment - paidAmount,
            platformCount: (row['platformCount'] as int?) ?? 0,
          ));
        }
      }
    }
    
    return summaries;
  }
}
