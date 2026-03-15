const ExcelJS = require('exceljs');

async function generateExample() {
  const workbook = new ExcelJS.Workbook();
  workbook.creator = 'Debt Tracker';
  workbook.created = new Date();
  
  const sheet = workbook.addWorksheet('Debt Repayment');
  
  // Row 1: Years
  const years = [2026, 2027];
  sheet.getCell(1, 1).value = 'Total Amount';
  sheet.getCell(1, 2).value = 'Platform Name';
  sheet.getCell(1, 3).value = 'Due Day';
  
  let col = 4;
  for (const year of years) {
    for (let month = 1; month <= 12; month++) {
      sheet.getCell(1, col).value = `${year}`;
      col++;
    }
  }
  
  // Row 2: Months
  sheet.getCell(2, 1).value = '';
  sheet.getCell(2, 2).value = '';
  sheet.getCell(2, 3).value = '';
  
  col = 4;
  for (const year of years) {
    for (let month = 1; month <= 12; month++) {
      sheet.getCell(2, col).value = `${month}`;
      col++;
    }
  }
  
  // Row 3: Example 1 - Ant Credit (Equal payments)
  sheet.getCell(3, 1).value = 12000;
  sheet.getCell(3, 2).value = 'Ant Credit';
  sheet.getCell(3, 3).value = '15';
  
  col = 4;
  for (let i = 0; i < 24; i++) {
    sheet.getCell(3, col).value = 500;  // 12000/24
    col++;
  }
  
  // Row 4: Example 2 - WeBank
  sheet.getCell(4, 1).value = 8000;
  sheet.getCell(4, 2).value = 'WeBank';
  sheet.getCell(4, 3).value = '20';
  
  col = 4;
  for (let i = 0; i < 24; i++) {
    sheet.getCell(4, col).value = 333.33;
    col++;
  }
  
  // Row 5: Example 3 - JD Cash (First month full)
  sheet.getCell(5, 1).value = 5000;
  sheet.getCell(5, 2).value = 'JD Cash';
  sheet.getCell(5, 3).value = '1';
  
  sheet.getCell(5, 4).value = 5000;  // First month full
  for (let i = 1; i < 24; i++) {
    sheet.getCell(5, col).value = 0;
    col++;
  }
  
  // Set column widths
  sheet.getColumn(1).width = 15;
  sheet.getColumn(2).width = 18;
  sheet.getColumn(3).width = 10;
  for (let i = 4; i <= 27; i++) {
    sheet.getColumn(i).width = 8;
  }
  
  // Save file
  await workbook.xlsx.writeFile('sample_debt_import.xlsx');
  console.log('Generated: sample_debt_import.xlsx');
}

generateExample().catch(console.error);
