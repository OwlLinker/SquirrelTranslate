# U 模式单位换算快速参考

## 🎯 一页纸总结

### 关键问题

| 问题 | 当前 | 改进 |
|-----|-----|-----|
| 压力表完整吗？ | 基础 | ✅ 添加所有 8 个单位 |
| 支持消防压力吗？ | ❌ | ✅ 3 类静压计算 |
| 显示层数吗？ | ✅ | ✅ 改进显示，加消防标记 |
| 面积显示尺寸吗？ | ❌ | ✅ 正方形边长 |
| 体积显示尺寸吗？ | ❌ | ✅ 立方体边长 |
| 数量级显示亿吗？ | ❌ | ✅ 27亿 |

### 快速实现清单

```
□ 修改 unit_conversion_test.m，添加完整的压力单位测试
□ 实现 PressureConversion.cc，包含所有压力单位和消防逻辑
□ 实现 AreaConversion.cc，添加边长计算
□ 实现 VolumeConversion.cc，添加边长计算  
□ 更新 RowsForQuickConversions，添加亿的显示
□ 创建 UnitParser，统一单位识别
□ 创建 UnitConversionPreferences，配置持久化
□ 更新前端显示，添加单位符号和分组
□ 扩展测试，覆盖所有新功能
□ 多语言翻译，支持 5 种语言
```

## 💾 重要常数

### 压力转换系数（相对于帕）
```
1 Pa = 1 Pa
1 kPa = 1000 Pa
1 MPa = 1,000,000 Pa
1 bar = 100,000 Pa
1 atm = 101,325 Pa
1 psi = 6,894.757 Pa
1 mmHg = 133.3224 Pa
1 mH₂O = 9,806.65 Pa
1 kgf/cm² = 98,066.5 Pa
```

### 几何计算
```
面积 → 边长：√(面积平方米) = 米
体积 → 边长：³√(体积立方米) = 米
```

### 层数估算
```
基础公式：层数 = 压力(Pa) / (层高m × 9806.65)
消防公式：层数 = (压力 + 静压) / (层高m × 9806.65)

默认层高：3.0 m（可调 2-12 m）
消防静压：
  - 一类高层：0.10 MPa
  - 二类高层：0.07 MPa
  - 其他建筑：0.01 MPa
```

### 数量级
```
K (千)    = 10³ = 1,000
M (百万)  = 10⁶ = 1,000,000
亿 (中文) = 10⁸ = 100,000,000
B (十亿) = 10⁹ = 1,000,000,000
T (万亿) = 10¹²= 1,000,000,000,000
```

## 🔧 代码模板

### 压力单位定义
```objc
{@"帕", @"Pa", 1.0},
{@"千帕", @"kPa", 1000.0},
{@"毫米汞柱", @"mmHg", 133.3224},
```

### 单位转换函数
```objc
double ConvertPressure(double value, NSString *fromUnit, NSString *toUnit) {
  double inPa = value * FactorToPascal(fromUnit);
  return inPa / FactorToPascal(toUnit);
}
```

### 快速测试
```objc
assert(fabs(ConvertPressure(1000, @"Pa", @"kPa") - 1.0) < 1e-6);
```

## 📊 优先级和时间

| 任务 | 优先级 | 估计 | 风险 |
|-----|--------|------|------|
| 压力表完整 | P0 | 2 天 | 低 |
| 层数估算 | P0 | 1 天 | 低 |
| 几何计算 | P0 | 1 天 | 低 |
| 数量级亿 | P0 | 0.5 天 | 低 |
| 单位解析 | P1 | 3 天 | 中 |
| 配置持久化 | P1 | 2 天 | 低 |
| UI 优化 | P2 | 3 天 | 中 |
| 测试完善 | P2 | 3 天 | 低 |
| 国际化 | P3 | 5 天 | 中 |

**总计**：P0 需要 4-5 天，全部需要 3-4 周

## 🧪 测试用例模板

```objc
// 压力转换精度测试
ExpectValue(RowsForUnitInput(@"1000pa"), @"千帕 (kPa)", 1.0);
ExpectValue(RowsForUnitInput(@"760mmhg"), @"帕 (Pa)", 101325.024);

// 层数估算测试
NSArray *rows = RowsForUnitInput(@"2.6mpa1");
assert([rows[6][1] containsString:@"88.4层"]);

// 几何计算测试
NSArray *area = RowsForUnitInput(@"100m2");
assert(ContainsGeometry(area, @"正方形边长", 10.0));

// 数量级测试
NSArray *magnitude = RowsForUnitInput(@"2.7B");
assert(FindRow(magnitude, @"亿 (亿)").value == "27亿");
```

## 🎨 UI 显示示例

### 快速列表（uconv5）
```
Pa ⇄ mmHg      | 0.0375
mmHg ⇄ Pa      | 266,648
Pa ⇄ kgf/cm²   | 0.0000510
kgf/cm² ⇄ Pa   | 98,066.5
Pa ⇄ mH₂O      | 0.000510
Pa ⇄ 层数      | 0.00017
```

### 完整列表（uconv5kpa）
```
[基本单位]
帕 (Pa)              | 5,000 Pa
千帕 (kPa)           | 5.00 kPa

[工程单位]
公斤压力 (kgf/cm²)   | 0.0510 kgf/cm²
毫米汞柱 (mmHg)      | 37.5 mmHg
水柱高度 (mH₂O)      | 0.510 m

[估算值]
大约几层(3.0m)       | 0.17 层
层高设置             | ufloorheight3.2...
静压设置             | ufiredefault1-0.15...
```

### 消防压力（uconv2.6mpa1）
```
[通用压力]
帕 (Pa)              | 2,600,000 Pa
...

[消防估算-一类高层]
大约几层             | 88.4 层 (按 3.0m、一类高层静压估算)
层高设置             | ufloorheight3.2...
静压设置             | ufiredefault1-0.15...
```

## 📱 关键输入格式

```
基础：
  uconv5         → 快速转换 5
  uconv5Pa       → 5 帕的完整表
  
单位别名：
  uconv5pa       → 同 uconv5Pa
  uconv5KPA      → 同 uconv5kPa
  uconv5kg/cm2   → 同 uconv5kgf/cm²
  
配置：
  ufloorheight3.5    → 设置层高 3.5m
  ufiredefault1-0.15 → 设置一类高层 0.15MPa
  
特殊单位：
  uconv5m2        → 面积转换（含边长）
  uconv5m3        → 体积转换（含边长）
  uconv2.7B       → 数量级（显示 27亿）
```

## 🔗 关键文件

| 文件 | 作用 | 修改 |
|------|------|------|
| unit_conversion_test.m | 单位转换测试 | ✏️ 扩展 |
| query_translation_service.* | 查询服务 | ✏️ 可能 |
| SquirrelPanel.swift | 前端面板 | ✏️ 显示优化 |
| STQueryBridgeViewV4.swift | 查询视图 | ✏️ 布局优化 |

新建文件：
- pressure_conversion.* → 压力转换
- area_volume_conversion.* → 面积体积
- unit_parser.* → 单位识别
- unit_conversion_preferences.* → 配置

## ✅ 完成标志

每个功能完成后的验证方式：

```
[ ] 压力表：所有 8 个单位能相互转换，精度 ±1e-6
[ ] 层数：显示为 "X.X层（按Y.Y米估算）"
[ ] 消防：显示 "X.X层（按Y.Y米、类别Z静压估算）"  
[ ] 几何：面积末尾显示 "正方形边长"，体积显示 "立方体边长"
[ ] 亿：2.7B 显示为 "27亿"
[ ] 快速列表：按优先级排序，消防压力在分页时保持可达
[ ] 配置：ufloorheight 和 ufiredefault 能正确保存和恢复
[ ] 国际化：5 种语言都能正确显示
[ ] 性能：1000 次转换 < 100ms
[ ] 兼容：macOS 10.15+，鼠须管 0.15+
```

## 🎓 学习资源

```
单位转换基础：unit_conversion_test.m 中的现有实现
Objective-C 最佳实践：项目中的其他 .mm 文件
鼠须管集成：ARCH.md 中的查询引擎部分
UI 实现：SquirrelFrontend/sources 中的现有代码
```

## 🆘 常见问题

**Q: 为什么要分 P0/P1/P2？**
A: P0 是基础功能，必须先完成。P1 和 P2 可以分阶段实现。

**Q: 如何验证压力转换的精度？**
A: 使用 `fabs(actual - expected) <= fmax(1e-9, fabs(expected) * 1e-6)` 判断。

**Q: 消防压力和普通压力的区别是什么？**
A: 消防压力要加上静压参考值（0.01-0.10 MPa）。

**Q: 怎样快速测试新添加的单位？**
A: 在 unit_conversion_test.m 中添加对应的 ExpectValue 测试。

**Q: 国际化需要做什么？**
A: 提取所有字符串到 .strings 文件，按语言提供翻译。

---

**最后：先读 CONV_OPTIMIZATION.md 了解全貌，再按 CONV_IMPLEMENTATION_GUIDE.md 开始编码！**
