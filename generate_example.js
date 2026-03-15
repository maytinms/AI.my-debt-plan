const ExcelJS = require('exceljs');

async function generateExample() {
  const workbook = new ExcelJS.Workbook();
  workbook.creator = 'Debt Tracker';
  workbook.created = new Date();
  
  const sheet = workbook.addWorksheet('负债还款表');
  
  // 第1行：年份
  const years = [2026, 2027];
  sheet.getCell(1, 1).value = '总金额';
  sheet.getCell(1, 2).value = '平台名称';
  sheet.getCell(1, 3).value = '还款日';
  
  let col = 4;
  for (const year of years) {
    for (let month = 1; month <= 12; month++) {
      sheet.getCell(1, col).value = `${year}年`;
      col++;
    }
  }
  
  // 第2行：月份
  sheet.getCell(2, 1).value = '';
  sheet.getCell(2, 2).value = '';
  sheet.getCell(2, 3).value = '';
  
  col = 4;
  for (const year of years) {
    for (let month = 1; month <= 12; month++) {
      sheet.getCell(2, col).value = `${month}月`;
      col++;
    }
  }
  
  // 第3行：示例1 - 蚂蚁借呗（等额本息）
  sheet.getCell(3, 1).value = 12000;
  sheet.getCell(3, 2).value = '蚂蚁借呗';
  sheet.getCell(3, 3).value = '15日';
  
  col = 4;
  for (let i = 0; i < 24; i++) {
    sheet.getCell(3, col).value = 500;  // 12000/24
    col++;
  }
  
  // 第4行：示例2 - 微粒贷
  sheet.getCell(4, 1).value = 8000;
  sheet.getCell(4, 2).value = '微粒贷';
  sheet.getCell(4, 3).value = '20日';
  
  col = 4;
  for (let i = 0; i < 24; i++) {
    sheet.getCell(4, col).value = 333.33;  // 8000/24
    col++;
  }
  
  // 第5行：示例3 - 京东金条（首月全额）
  sheet.getCell(5, 1).value = 5000;
  sheet.getCell(5, 2).value = '京东金条';
  sheet.getCell(5, 3).value = '1日';
  
  sheet.getCell(5, 4).value = 5000;  // 首月全额
  for (let i = 1; i < 24; i++) {
    sheet.getCell(5, col).value = 0;
    col++;
  }
  
  // 设置列宽
  sheet.getColumn(1).width = 12;
  sheet.getColumn(2).width = 15;
  sheet.getColumn(3).width = 10;
  for (let i = 4; i <= 27; i++) {
    sheet.getColumn(i).width = 8;
  }
  
  // 保存文件
  await workbook.xlsx.writeFile('示例_负债还款表.xlsx');
  console.log('已生成示例文件：示例_负债还款表.xlsx');
  console.log('');
  console.log('文件格式说明：');
  console.log('- 第1行：年份（2026年、2027年）');
  console.log('- 第2行：月份（1月-12月）');
  console.log('- 第3行起：平台数据');
  console.log('  - 第1列：总债务金额');
  console.log('  - 第2列：平台名称');
  console.log('  - 第3列：每月还款日（如15日）');
  console.log('  - 第4列起：各月还款金额');
  console.log('');
  console.log('示例数据：');
  console.log('- 蚂蚁借呗：总额12000，还款日15日，24期等额本息（每月500）');
  console.log('- 微粒贷：总额8000，还款日20日，24期等额本息（每月333.33）');
  console.log('- 京东金条：总额5000，还款日1日，首月全额5000，后续为0');
}

generateExample().catch(console.error);
