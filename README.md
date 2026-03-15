# 负债还款管理 APP

一款用于管理个人债务还款的 Flutter 应用，支持多平台债务管理、月度还款跟踪。

## 功能特点

### 1. 数据管理
- **Excel 导入**：支持从 Excel 文件批量导入平台数据
- **手动添加**：支持手动输入添加还款平台
- **跨年支持**：支持设置还款周期跨多年（如 2026年12月 → 2028年12月）

### 2. 还款跟踪
- 按月查看待还/已还状态
- 标记还款状态（已还/未还）
- 查看每月还款金额

### 3. 数据统计
- 总债务金额统计
- 已还/待还金额汇总
- 月度还款趋势图表
- 总体还款率分析

## 快速开始

### 环境要求
- Flutter SDK 3.x
- Android SDK
- Dart 3.x

### 安装依赖
```bash
cd debt_tracker
flutter pub get
```

### 运行项目
```bash
# Debug 模式
flutter run

# Release 模式
flutter build apk --release
```

## 使用说明

### 导入数据

#### 方式一：Excel 导入
1. 准备 Excel 文件，格式如下：
   - 第1行：年份（如 2026年）
   - 第2行：月份（1月, 2月, ...12月）
   - 第3行起：平台数据
     - 第1列：总债务金额
     - 第2列：平台名称
     - 第3列：还款日（如 15日）

2. 点击首页「导入 Excel」按钮
3. 选择 xlsx 文件

#### 方式二：手动添加
1. 点击首页「手动添加」按钮
2. 填写平台信息：
   - 平台名称（如：蚂蚁借呗、微粒贷）
   - 总债务金额
   - 每月还款日
3. 设置还款周期：
   - 起始年份/结束年份（支持跨年）
4. 设置每月还款金额：
   - 可使用「等额本息」快速计算
   - 可使用「首月全额」快速设置
   - 也可手动输入每月金额

### 查看数据

- **首页**：总览所有平台的债务情况
- **平台列表**：查看所有已添加的平台
- **平台详情**：查看单个平台的还款计划

### 标记还款

在平台详情页面：
- 点击月份可标记为「已还」
- 再次点击可取消标记

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/
│   └── debt_model.dart       # 数据模型
├── screens/
│   ├── home_screen.dart      # 首页
│   ├── add_platform_screen.dart  # 添加平台
│   └── platform_detail_screen.dart  # 平台详情
└── services/
    ├── database_service.dart # 数据库服务
    └── excel_importer.dart   # Excel 导入服务
```

## 数据模型

### DebtPlatform（平台）
- `id`: 平台ID
- `platformName`: 平台名称
- `totalAmount`: 总债务金额
- `dueDay`: 每月还款日
- `year`: 起始年份
- `monthlyPayments`: 月度还款 Map

### PaymentRecord（还款记录）
- `id`: 记录ID
- `platformId`: 平台ID
- `year`: 年份
- `month`: 月份（1-12）
- `amount`: 还款金额
- `isPaid`: 是否已还
- `paidDate`: 还款日期

## 技术栈

- **Flutter**: UI 框架
- **SQLite**: 本地数据库（sqflite）
- **Excel**: Excel 解析（excel 包）
- **fl_chart**: 图表展示

## 注意事项

1. 还款日建议设置为 1-28 日，避免月末天数不一致问题
2. Excel 导入会自动跳过「合计」行
3. 数据存储在本地 SQLite 数据库中
4. 清除数据后无法恢复，请谨慎操作
