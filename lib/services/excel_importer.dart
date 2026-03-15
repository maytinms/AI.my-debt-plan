import 'dart:io';
import 'package:excel/excel.dart';
import '../models/debt_model.dart';
import '../services/database_service.dart';

/// Excel导入服务
class ExcelImporter {
  final DatabaseService _db = DatabaseService();
  
  /// 导入Excel文件
  Future<ImportResult> importExcel(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return ImportResult(success: false, message: '文件不存在');
      }
      
      final bytes = await file.readAsBytes();
      final excel = Excel.decodeBytes(bytes);
      
      // 获取第一个sheet
      final sheetName = excel.tables.keys.first;
      final table = excel.tables[sheetName];
      
      if (table == null || table.rows.isEmpty) {
        return ImportResult(success: false, message: '表格为空');
      }
      
      // 解析表格数据
      final parseResult = _parseExcelTable(table);
      if (!parseResult.success) {
        return parseResult;
      }
      
      // 保存到数据库
      int platformCount = 0;
      for (var platform in parseResult.platforms!) {
        final id = await _db.insertPlatform(platform);
        
        // 创建月度还款记录
        final records = <PaymentRecord>[];
        for (var entry in platform.monthlyPayments.entries) {
          records.add(PaymentRecord(
            platformId: id,
            year: platform.year,
            month: entry.key,
            amount: entry.value,
            isPaid: false,
          ));
        }
        
        if (records.isNotEmpty) {
          await _db.batchInsertPaymentRecords(records);
        }
        
        platformCount++;
      }
      
      return ImportResult(
        success: true,
        message: '成功导入 $platformCount 个平台',
        platformCount: platformCount,
      );
      
    } catch (e) {
      return ImportResult(success: false, message: '导入失败: $e');
    }
  }
  
  /// 解析Excel表格
  ImportResult _parseExcelTable(Sheet sheet) {
    try {
      final rows = sheet.rows;
      if (rows.length < 3) {
        return ImportResult(success: false, message: '表格数据不足');
      }
      
      // 解析表头
      final yearRow = rows[0];
      final headerRow = rows[1];
      
      // 找到年份对应的列范围
      final yearColumns = <int, List<int>>{};
      int currentYear = 0;
      
      for (int i = 0; i < yearRow.length; i++) {
        final cellValue = _getCellValue(yearRow[i]);
        final yearMatch = RegExp(r'^(\d{4})年$').firstMatch(cellValue);
        
        if (yearMatch != null) {
          currentYear = int.parse(yearMatch.group(1)!);
          yearColumns[currentYear] = [i, i];
        } else if (currentYear > 0) {
          if (RegExp(r'^\d+月$').hasMatch(cellValue)) {
            yearColumns[currentYear]![1] = i;
          }
        }
      }
      
      // 解析数据行
      final platforms = <DebtPlatform>[];
      
      for (int rowIndex = 2; rowIndex < rows.length; rowIndex++) {
        final row = rows[rowIndex];
        if (row.isEmpty) continue;
        
        final firstCell = _getCellValue(row[0]);
        if (firstCell.isEmpty || firstCell.contains('合计')) {
          continue;
        }
        
        final totalAmount = _parseDouble(firstCell);
        final platformName = row.length > 1 ? _getCellValue(row[1]) : '';
        
        // 解析日期
        int dueDay = 1;
        if (row.length > 2) {
          final dateStr = _getCellValue(row[2]);
          final dayMatch = RegExp(r'(\d+)日').firstMatch(dateStr);
          if (dayMatch != null) {
            dueDay = int.tryParse(dayMatch.group(1)!) ?? 1;
          }
        }
        
        if (platformName.isEmpty) continue;
        
        // 解析月度还款金额
        final monthlyPayments = <int, double>{};
        
        for (var entry in yearColumns.entries) {
          final year = entry.key;
          final startCol = entry.value[0];
          final endCol = entry.value[1];
          
          for (int col = startCol; col <= endCol && col < row.length; col++) {
            if (col >= headerRow.length) continue;
            
            final monthHeader = _getCellValue(headerRow[col]);
            final monthMatch = RegExp(r'^(\d+)月$').firstMatch(monthHeader);
            
            if (monthMatch != null) {
              final month = int.parse(monthMatch.group(1)!);
              final amount = _parseDouble(_getCellValue(row[col]));
              
              if (amount > 0) {
                // 转换为月份索引（2026年3月 = 索引0）
                int monthIndex = (year - 2026) * 12 + month - 3;
                if (monthIndex >= 0) {
                  monthlyPayments[monthIndex] = amount;
                }
              }
            }
          }
        }
        
        if (monthlyPayments.isNotEmpty) {
          platforms.add(DebtPlatform(
            platformName: platformName,
            totalAmount: totalAmount,
            dueDay: dueDay,
            monthlyPayments: monthlyPayments,
            year: 2026,
          ));
        }
      }
      
      if (platforms.isEmpty) {
        return ImportResult(success: false, message: '未找到有效的平台数据');
      }
      
      return ImportResult(
        success: true,
        message: '解析成功',
        platforms: platforms,
      );
      
    } catch (e) {
      return ImportResult(success: false, message: '解析失败: $e');
    }
  }
  
  String _getCellValue(Data? cell) {
    if (cell == null) return '';
    if (cell.value is TextCellValue) {
      return (cell.value as TextCellValue).value.toString().trim();
    }
    return cell.value?.toString().trim() ?? '';
  }
  
  double _parseDouble(String value) {
    if (value.isEmpty) return 0.0;
    final cleaned = value.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }
}

/// 导入结果
class ImportResult {
  final bool success;
  final String message;
  final int platformCount;
  final List<DebtPlatform>? platforms;
  
  ImportResult({
    required this.success,
    required this.message,
    this.platformCount = 0,
    this.platforms,
  });
}
