import 'package:excel/excel.dart';
import 'dart:io';

void main() async {
  // 创建Excel文件
  var excel = Excel.createExcel();
  
  // 删除默认的Sheet
  excel.delete('Sheet1');
  
  // 创建"还款计划"Sheet
  var sheet = excel['还款计划'];
  
  // 第一行：年份
  sheet.appendRow([
    TextCellValue(''),
    TextCellValue(''),
    TextCellValue(''),
    TextCellValue('2026年'),
    TextCellValue('2026年'),
    TextCellValue('2026年'),
    TextCellValue('2026年'),
    TextCellValue('2026年'),
    TextCellValue('2026年'),
    TextCellValue('2026年'),
    TextCellValue('2026年'),
    TextCellValue('2026年'),
    TextCellValue('2026年'),
    TextCellValue('2027年'),
    TextCellValue('2027年'),
    TextCellValue('2027年'),
    TextCellValue('2027年'),
    TextCellValue('2027年'),
    TextCellValue('2027年'),
    TextCellValue('2027年'),
    TextCellValue('2027年'),
    TextCellValue('2027年'),
    TextCellValue('2027年'),
    TextCellValue('2027年'),
    TextCellValue('2028年'),
  ]);
  
  // 第二行：月份标题
  sheet.appendRow([
    TextCellValue('平台合计'),
    TextCellValue('平台名称'),
    TextCellValue('日期'),
    TextCellValue('3月'),
    TextCellValue('4月'),
    TextCellValue('5月'),
    TextCellValue('6月'),
    TextCellValue('7月'),
    TextCellValue('8月'),
    TextCellValue('9月'),
    TextCellValue('10月'),
    TextCellValue('11月'),
    TextCellValue('12月'),
    TextCellValue('1月'),
    TextCellValue('2月'),
    TextCellValue('3月'),
    TextCellValue('4月'),
    TextCellValue('5月'),
    TextCellValue('6月'),
    TextCellValue('7月'),
    TextCellValue('8月'),
    TextCellValue('9月'),
    TextCellValue('10月'),
    TextCellValue('11月'),
    TextCellValue('12月'),
    TextCellValue('1月'),
  ]);
  
  // 数据行
  sheet.appendRow([
    TextCellValue('1011.52'),
    TextCellValue('抖音-放心借'),
    TextCellValue('2日'),
    TextCellValue('504.89'),
    TextCellValue('506.63'),
  ]);
  
  sheet.appendRow([
    TextCellValue('5969.20'),
    TextCellValue('支付宝-借呗'),
    TextCellValue('3日'),
    TextCellValue('852.75'),
    TextCellValue('852.75'),
    TextCellValue('852.75'),
    TextCellValue('852.75'),
    TextCellValue('852.75'),
    TextCellValue('852.75'),
    TextCellValue('852.70'),
  ]);
  
  sheet.appendRow([
    TextCellValue('5000.00'),
    TextCellValue('微信-微粒贷'),
    TextCellValue('5日'),
    TextCellValue('1000.00'),
    TextCellValue('1000.00'),
    TextCellValue('1000.00'),
    TextCellValue('1000.00'),
    TextCellValue('1000.00'),
  ]);
  
  sheet.appendRow([
    TextCellValue('3000.00'),
    TextCellValue('京东金条'),
    TextCellValue('8日'),
    TextCellValue('600.00'),
    TextCellValue('600.00'),
    TextCellValue('600.00'),
    TextCellValue('600.00'),
    TextCellValue('600.00'),
    TextCellValue('600.00'),
  ]);
  
  sheet.appendRow([
    TextCellValue('8000.00'),
    TextCellValue('美团生活费'),
    TextCellValue('10日'),
    TextCellValue('1600.00'),
    TextCellValue('1600.00'),
    TextCellValue('1600.00'),
    TextCellValue('1600.00'),
    TextCellValue('1600.00'),
  ]);
  
  // 空行
  sheet.appendRow([]);
  
  // 合计行
  sheet.appendRow([
    TextCellValue('87369.48'),
    TextCellValue('全部合计'),
    TextCellValue(''),
    TextCellValue('2231.76'),
    TextCellValue('8828.39'),
    TextCellValue('5233.85'),
    TextCellValue('4731.53'),
    TextCellValue('4727.18'),
    TextCellValue('4192.52'),
    TextCellValue('4192.51'),
    TextCellValue('1246.94'),
  ]);
  
  // 保存文件
  var file = File('sample_debt.xlsx');
  final bytes = excel.encode();
  if (bytes != null) {
    await file.writeAsBytes(bytes);
    print('示例文件已创建: ${file.path}');
  }
}
