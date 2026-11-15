# U 模式单位换算实现指南

## 1. 单位数据结构统一设计

### 1.1 Objective-C 数据结构

基于当前 `unit_conversion_test.m` 的测试框架，建议统一的数据结构：

```objc
// UnitConversionDefinitions.h
typedef NS_ENUM(NSInteger, UnitCategory) {
  UnitCategoryLength,        // 长度
  UnitCategoryArea,          // 面积
  UnitCategoryVolume,        // 体积
  UnitCategoryMass,          // 质量
  UnitCategoryTemperature,   // 温度
  UnitCategoryTime,          // 时间
  UnitCategorySpeed,         // 速度
  UnitCategoryPressure,      // 压力
  UnitCategoryEnergy,        // 能量
  UnitCategoryPower,         // 功率
  UnitCategoryElectrical,    // 电气
  UnitCategoryCurrency,      // 货币
  UnitCategoryOrderOfMagnitude, // 数量级
};

typedef struct {
  NSString *chineseName;           // "帕"
  NSString *symbol;                // "Pa"
  NSString *fullEnglishName;       // "Pascal"
  NSArray<NSString *> *aliases;    // @[@"pa", @"PA"]
  NSArray<NSString *> *chineseAliases;  // @[@"帕斯卡"]
  UnitCategory category;
  double baseUnitFactor;           // 相对于基本单位的因子
  BOOL isBaseUnit;                 // 是否为该类别的基本单位
} UnitDefinition;

// 单位转换表
typedef struct {
  NSString *inputUnit;
  NSString *outputUnit;
  double factor;
  NSString *inputLabel;    // 显示用："帕 (Pa)"
  NSString *outputLabel;   // 显示用："千帕 (kPa)"
} QuickConversionRow;
```

### 1.2 快速转换行定义

基于测试中的 `RowsForQuickConversions()` 函数，优化其返回数据：

```objc
// 原来的方式：返回 @[label, value]
// 改进方式：返回结构化数据
@[
  @{
    @"label": @"帕 (Pa)",
    @"value": @(1000),
    @"unit": @"Pa",
    @"category": @"pressure",
    @"alternative": @[@"pa", @"PA"]
  },
  // ...
]
```

### 1.3 完整单位转换表结构

```objc
typedef struct {
  NSString *category;           // "pressure"
  NSArray<NSDictionary *> *units;  // 该类别的所有单位
  NSArray<QuickConversionRow *> *quickPairs;  // 常用转换对
  double (*parse)(NSString *input);           // 单位识别解析函数
  NSString * (*format)(double value, NSString *unit); // 格式化输出
} UnitConversionCategory;
```

## 2. 压力单位的完整实现

### 2.1 压力单位定义

```objc
// PressureConversion.h
static const struct {
  NSString *chineseName;
  NSString *symbol;
  NSString *fullName;
  NSArray<NSString *> *aliases;
  double pascalFactor;  // 转换为帕的倍数
} PressureUnits[] = {
  // 基本单位
  {@"帕", @"Pa", @"Pascal", @[@"pa", @"PA", @"帕斯卡"], 1.0},
  
  // SI 前缀
  {@"千帕", @"kPa", @"Kilopascal", @[@"kpa", @"KPA"], 1000.0},
  {@"兆帕", @"MPa", @"Megapascal", @[@"mpa", @"mp"], 1000000.0},
  
  // 其他常用
  {@"巴", @"bar", @"Bar", @[@"bar"], 100000.0},
  {@"大气压", @"atm", @"Atmosphere", @[@"atm", @"标准大气压"], 101325.0},
  
  // 工程单位
  {@"公斤压力", @"kgf/cm²", @"Technical atmosphere", 
    @[@"kg/cm²", @"kgf/cm2", @"kg/cm2", @"公斤力/平方厘米", @"千克力每平方厘米"],
    98066.5},
  
  // 非 SI 单位
  {@"毫米汞柱", @"mmHg", @"Millimeter of mercury",
    @[@"mmhg", @"mmHG", @"毫米水银柱"], 133.3224},
  {@"水柱高度", @"mH₂O", @"Meter of water",
    @[@"mH2O", @"mh2o", @"m水柱", @"米水柱", @"水柱"], 9806.65},
  
  // 英制
  {@"磅力/平方英寸", @"psi", @"Pounds per square inch",
    @[@"psi", @"PSI"], 6894.757},
};

#define PRESSURE_UNIT_COUNT (sizeof(PressureUnits) / sizeof(PressureUnits[0]))
```

### 2.2 压力转换核心函数

```objc
// PressureConversion.m

// 解析压力单位输入，返回帕为单位的值
double ParsePressureInput(NSString *input, NSString **recognizedUnit) {
  // 1. 提取数值部分
  NSScanner *scanner = [NSScanner scannerWithString:input];
  double value = 0;
  if (![scanner scanDouble:&value]) return NAN;
  
  // 2. 提取单位部分（大小写不敏感）
  NSString *unit = [[input substringFromIndex:scanner.scanLocation]
      stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]
      .lowercaseString;
  
  // 3. 匹配到标准单位
  for (NSUInteger i = 0; i < PRESSURE_UNIT_COUNT; ++i) {
    for (NSString *alias in PressureUnits[i].aliases) {
      if ([unit isEqualToString:alias.lowercaseString]) {
        *recognizedUnit = PressureUnits[i].symbol;
        return value * PressureUnits[i].pascalFactor;
      }
    }
  }
  
  return NAN;  // 单位不识别
}

// 格式化压力值为指定单位
NSString *FormatPressure(double pascals, NSString *targetUnit) {
  for (NSUInteger i = 0; i < PRESSURE_UNIT_COUNT; ++i) {
    if ([PressureUnits[i].symbol isEqualToString:targetUnit]) {
      double value = pascals / PressureUnits[i].pascalFactor;
      return [NSString stringWithFormat:@"%.6g", value];
    }
  }
  return nil;
}

// 生成完整压力转换表
NSArray<NSArray *> *GeneratePressureConversionTable(NSString *inputUnit, 
                                                   double basePascals) {
  NSMutableArray *result = [NSMutableArray array];
  
  // 显示所有基本单位
  for (NSUInteger i = 0; i < PRESSURE_UNIT_COUNT; ++i) {
    double value = basePascals / PressureUnits[i].pascalFactor;
    NSString *label = [NSString stringWithFormat:@"%@ (%@)", 
        PressureUnits[i].chineseName, PressureUnits[i].symbol];
    [result addObject:@[label, @(value)]];
  }
  
  return result;
}

// 层数估算（使用公式 ΔP = ρgΔh）
NSString *FormatFloorEstimate(double pascals, double floorHeightMeters) {
  // 淡水：ρ ≈ 1000 kg/m³，g = 9.80665 m/s²
  // 1 米水柱 ≈ 9806.65 Pa
  double floorCount = pascals / (floorHeightMeters * 9806.65);
  
  // 保留 1 位小数
  NSString *formatted = [NSString stringWithFormat:@"%.1f", floorCount];
  
  return [NSString stringWithFormat:@"%@层（按层高%.1f米估算）",
      formatted, floorHeightMeters];
}

// 消防压力类别处理
typedef NS_ENUM(NSInteger, FirePressureCategory) {
  FirePressureCategoryOther = 3,  // 其他建筑（默认）
  FirePressureCategoryClass1 = 1, // 一类高层公共建筑
  FirePressureCategoryClass2 = 2, // 二类高层公共建筑及多层公共建筑
};

NSString *FirePressureCategoryName(FirePressureCategory category) {
  switch (category) {
    case FirePressureCategoryClass1: return @"一类高层公共建筑";
    case FirePressureCategoryClass2: return @"二类高层公共建筑及多层公共建筑";
    case FirePressureCategoryOther: return @"其他建筑";
  }
}

double FireStaticPressureReference(FirePressureCategory category) {
  // 最不利点最低静水压力（单位：MPa）
  switch (category) {
    case FirePressureCategoryClass1: return 0.10;  // 0.10 MPa
    case FirePressureCategoryClass2: return 0.07;  // 0.07 MPa
    case FirePressureCategoryOther: return 0.01;   // 0.01 MPa (默认)
  }
}

// 生成消防压力转换表（带类别）
NSArray<NSArray *> *GenerateFirePressureTable(NSString *input) {
  // 1. 解析 uconv2.6mpa1 格式
  NSRegularExpression *regex = [NSRegularExpression 
      regularExpressionWithPattern:@"^([\\d.]+)\\s*([a-zA-Z]+)(\\d?)$"
      options:NSRegularExpressionCaseInsensitive error:nil];
  
  NSTextCheckingResult *match = [regex firstMatchInString:input
      options:0 range:NSMakeRange(0, input.length)];
  
  double value = [[input substringWithRange:[match rangeAtIndex:1]] doubleValue];
  NSString *unit = [[input substringWithRange:[match rangeAtIndex:2]]
      lowercaseString];
  NSInteger category = 3;  // 默认其他
  if (match.numberOfRanges > 3) {
    NSString *catStr = [input substringWithRange:[match rangeAtIndex:3]];
    if (catStr.length > 0) {
      category = [catStr integerValue];
    }
  }
  
  // 2. 转换为帕
  double pascals = ParsePressureInput([NSString stringWithFormat:@"%.6g%@", value, unit],
      nil);
  if (isnan(pascals)) return @[];
  
  // 3. 生成表格，包含类别信息
  NSMutableArray *result = [NSMutableArray array];
  
  // 添加基本转换
  for (NSUInteger i = 0; i < PRESSURE_UNIT_COUNT; ++i) {
    double converted = pascals / PressureUnits[i].pascalFactor;
    [result addObject:@[
        [NSString stringWithFormat:@"%@ (%@)",
            PressureUnits[i].chineseName, PressureUnits[i].symbol],
        @(converted)
    ]];
  }
  
  // 添加层数估算（考虑静压）
  double floorHeight = QueryConfiguredFloorHeight();  // 用户配置或默认 3.0
  FirePressureCategory fireCategory = (FirePressureCategory)category;
  double staticPressure = FireStaticPressureReference(fireCategory) * 1000000;  // 转为 Pa
  
  // 总压力 = 表压 + 静压
  double totalPressure = pascals + staticPressure;
  double estimatedFloors = totalPressure / (floorHeight * 9806.65);
  
  NSString *floorLabel = [NSString stringWithFormat:@"%.1f层（按层高%.1f米、%@静压估算）",
      estimatedFloors, floorHeight, FirePressureCategoryName(fireCategory)];
  [result addObject:@[@"大约几层", floorLabel]];
  
  // 添加层高设置行
  NSString *floorSettingHint = [NSString stringWithFormat:
      @"ufloorheight%.1f（%.1f：层高；可设置范围2-12米；默认3米）",
      floorHeight, floorHeight];
  [result addObject:@[@"层高设置", floorSettingHint]];
  
  // 添加静压设置行
  NSString *fireSettings = @"ufiredefault1-0.15（一类高层：0.1MPa；二类高层：0.07MPa；其它建筑：0.01MPa；默认0.01MPa）";
  [result addObject:@[@"静压设置", fireSettings]];
  
  return result;
}
```

## 3. 面积和体积的几何计算

### 3.1 面积转换中的边长计算

```objc
// AreaConversion.m

NSArray<NSArray *> *GenerateAreaConversionTable(double squareMeters) {
  NSMutableArray *result = [NSMutableArray array];
  
  // 定义面积单位（以平方米为基准）
  NSDictionary *areaUnits = @{
    @"km²": @(1e6),
    @"m²": @(1),
    @"cm²": @(1e-4),
    @"mm²": @(1e-6),
    @"ha": @(10000),      // 公顷
    @"acre": @(4046.856),  // 英亩
    @"ft²": @(0.092903),   // 平方英尺
    @"in²": @(0.00064516), // 平方英寸
  };
  
  // 生成转换表
  for (NSString *unit in areaUnits) {
    double factor = [areaUnits[unit] doubleValue];
    double convertedValue = squareMeters / factor;
    NSString *label = [NSString stringWithFormat:@"平方%@", unit];
    [result addObject:@[label, @(convertedValue)]];
  }
  
  // 计算正方形边长
  double sideLengthMeters = sqrt(squareMeters);
  NSString *sideLabel = [NSString stringWithFormat:@"正方形边长 (m)", sideLengthMeters];
  [result addObject:@[sideLabel, @(sideLengthMeters)]];
  
  return result;
}

// 单位别名处理
BOOL TryParseAreaInput(NSString *input, double *outSquareMeters, NSString **outUnit) {
  // 支持的格式：
  // uconv50m2 / uconv50m² / uconv50pingfang
  
  NSRegularExpression *regex = [NSRegularExpression
      regularExpressionWithPattern:@"^([\\d.]+)\\s*([a-zA-Z²m°/]*(?:pingfang|方米)?)$"
      options:NSRegularExpressionCaseInsensitive error:nil];
  
  NSTextCheckingResult *match = [regex firstMatchInString:input
      options:0 range:NSMakeRange(0, input.length)];
  
  if (!match) return NO;
  
  double value = [[input substringWithRange:[match rangeAtIndex:1]] doubleValue];
  NSString *unitPart = [[input substringWithRange:[match rangeAtIndex:2]]
      lowercaseString];
  
  // 规范化单位
  NSString *normalizedUnit = unitPart;
  if ([unitPart containsString:@"pingfang"] || [unitPart containsString:@"方米"]) {
    normalizedUnit = @"m²";
  } else if ([unitPart containsString:@"m"]) {
    normalizedUnit = @"m²";
  }
  
  *outSquareMeters = value;  // 假设已经是平方米
  *outUnit = normalizedUnit;
  
  return YES;
}
```

### 3.2 体积转换中的立方体边长计算

```objc
// VolumeConversion.m

NSArray<NSArray *> *GenerateVolumeConversionTable(double cubicMeters) {
  NSMutableArray *result = [NSMutableArray array];
  
  // 定义体积单位（以立方米为基准）
  NSDictionary *volumeUnits = @{
    @"km³": @(1e9),
    @"m³": @(1),
    @"dm³": @(0.001),
    @"cm³": @(1e-6),
    @"L": @(0.001),
    @"mL": @(1e-6),
    @"gal": @(0.00378541),  // 美制加仑
    @"qt": @(0.000946353),  // 夸脱
    @"pt": @(0.000473176),  // 品脱
    @"fl oz": @(0.0000295735), // 液体盎司
  };
  
  // 生成转换表
  for (NSString *unit in volumeUnits) {
    double factor = [volumeUnits[unit] doubleValue];
    double convertedValue = cubicMeters / factor;
    NSString *label = [NSString stringWithFormat:@"立方%@", unit];
    [result addObject:@[label, @(convertedValue)]];
  }
  
  // 计算立方体边长
  double edgeLengthMeters = cbrt(cubicMeters);
  NSString *edgeLabel = @"立方体边长 (m)";
  [result addObject:@[edgeLabel, @(edgeLengthMeters)]];
  
  return result;
}

// 中文单位识别
BOOL TryParseVolumeInput(NSString *input, double *outCubicMeters, NSString **outUnit) {
  // 支持：uconv50m3 / uconv50m³ / uconv50lifang
  
  NSString *lowercase = input.lowercaseString;
  double value = 0;
  NSScanner *scanner = [NSScanner scannerWithString:input];
  
  if (![scanner scanDouble:&value]) return NO;
  
  NSString *unitPart = [[input substringFromIndex:scanner.scanLocation]
      stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]
      .lowercaseString;
  
  // 识别立方米或立方体相关单位
  if ([unitPart containsString:@"lifang"] || [unitPart containsString:@"立方"]) {
    *outCubicMeters = value;
    *outUnit = @"m³";
    return YES;
  } else if ([unitPart hasPrefix:@"m"] && [unitPart containsString:@"3"]) {
    *outCubicMeters = value;
    *outUnit = @"m³";
    return YES;
  }
  
  return NO;
}
```

## 4. 数量级转换的规范化

### 4.1 数量级单位定义

```objc
// OrderOfMagnitudeConversion.m

typedef struct {
  NSString *chineseName;
  NSString *symbol;
  double factor;      // 相对于 1 的倍数
  NSArray<NSString *> *aliases;
} OrderOfMagnitudeUnit;

static const OrderOfMagnitudeUnit MagnitudeUnits[] = {
  {@"千", @"K", 1e3, @[@"k", @"K"]},
  {@"百万", @"M", 1e6, @[@"m", @"M"]},
  {@"亿", @"亿", 1e8, @[@"yi", @"亿"]},       // 新增
  {@"十亿", @"B", 1e9, @[@"b", @"B"]},
  {@"万亿", @"T", 1e12, @[@"t", @"T"]},
};

NSArray<NSArray *> *GenerateMagnitudeConversionTable(double inputValue,
                                                    NSString *inputUnit) {
  NSMutableArray *result = [NSMutableArray array];
  
  // 找到输入单位的因子
  double baseFactor = 0;
  for (NSUInteger i = 0; i < sizeof(MagnitudeUnits)/sizeof(MagnitudeUnits[0]); ++i) {
    if ([MagnitudeUnits[i].symbol isEqualToString:inputUnit.uppercaseString]) {
      baseFactor = MagnitudeUnits[i].factor;
      break;
    }
  }
  
  if (baseFactor == 0) return @[];
  
  // 转换为绝对值
  double absoluteValue = inputValue * baseFactor;
  
  // 显示所有单位的转换
  for (NSUInteger i = 0; i < sizeof(MagnitudeUnits)/sizeof(MagnitudeUnits[0]); ++i) {
    double convertedValue = absoluteValue / MagnitudeUnits[i].factor;
    NSString *label = [NSString stringWithFormat:@"%@ (%@)",
        MagnitudeUnits[i].chineseName, MagnitudeUnits[i].symbol];
    
    // 对于亿，特殊显示为中文表示
    if ([MagnitudeUnits[i].symbol isEqualToString:@"亿"]) {
      NSString *chineseFormat = [NSString stringWithFormat:@"%.6g亿", convertedValue];
      [result addObject:@[label, chineseFormat]];
    } else {
      [result addObject:@[label, @(convertedValue)]];
    }
  }
  
  return result;
}
```

## 5. 单位识别解析器（UnitParser）

### 5.1 统一的单位识别接口

```objc
// UnitParser.h
typedef BOOL (*UnitParserFunction)(NSString *input, 
                                   double *outValue, 
                                   NSString **outNormalizedUnit);

@interface UnitParser : NSObject
+ (BOOL)parseInput:(NSString *)input
           forCategory:(UnitCategory)category
            outValue:(double *)value
            outUnit:(NSString **)unit;

+ (NSString *)normalizeUnit:(NSString *)unit
                 forCategory:(UnitCategory)category;

+ (BOOL)isValidUnit:(NSString *)unit
          forCategory:(UnitCategory)category;

+ (NSArray<NSString *> *)aliasesForUnit:(NSString *)unit
                             inCategory:(UnitCategory)category;
@end
```

### 5.2 识别器实现

```objc
// UnitParser.m
@implementation UnitParser

+ (BOOL)parseInput:(NSString *)input
       forCategory:(UnitCategory)category
        outValue:(double *)value
        outUnit:(NSString **)unit {
  
  // 1. 提取数值
  NSScanner *scanner = [NSScanner scannerWithString:input];
  double numValue = 0;
  if (![scanner scanDouble:&numValue]) {
    return NO;
  }
  
  // 2. 提取单位部分
  NSString *unitPart = [[input substringFromIndex:scanner.scanLocation]
      stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
  
  if (unitPart.length == 0) {
    return NO;  // 无单位
  }
  
  // 3. 根据分类调用相应的识别器
  NSString *normalizedUnit = [self normalizeUnit:unitPart forCategory:category];
  if (!normalizedUnit) {
    return NO;
  }
  
  if (value) *value = numValue;
  if (unit) *unit = normalizedUnit;
  
  return YES;
}

+ (NSString *)normalizeUnit:(NSString *)unit forCategory:(UnitCategory)category {
  NSString *lowercase = unit.lowercaseString;
  
  switch (category) {
    case UnitCategoryPressure:
      return [self normalizePressureUnit:lowercase];
    case UnitCategoryArea:
      return [self normalizeAreaUnit:lowercase];
    case UnitCategoryVolume:
      return [self normalizeVolumeUnit:lowercase];
    case UnitCategoryOrderOfMagnitude:
      return [self normalizeMagnitudeUnit:lowercase];
    // ... 其他类别
    default:
      return nil;
  }
}

+ (NSString *)normalizePressureUnit:(NSString *)lowercase {
  // 映射表
  static NSDictionary *mapping;
  static dispatch_once_t token;
  dispatch_once(&token, ^{
    mapping = @{
      // Pa
      @"pa": @"Pa",
      // kPa
      @"kpa": @"kPa", @"kp": @"kPa",
      // MPa
      @"mpa": @"MPa", @"mp": @"MPa",
      // bar
      @"bar": @"bar",
      // atm
      @"atm": @"atm",
      // kgf/cm²
      @"kgf/cm²": @"kgf/cm²", @"kg/cm²": @"kgf/cm²",
      @"kgf/cm2": @"kgf/cm²", @"kg/cm2": @"kgf/cm²",
      // mmHg
      @"mmhg": @"mmHg",
      // mH₂O
      @"mh2o": @"mH₂O", @"m水柱": @"mH₂O",
      // psi
      @"psi": @"psi",
    };
  });
  return mapping[lowercase] ?: nil;
}

// ... 其他 normalize 方法
@end
```

## 6. 快速列表优化

### 6.1 快速转换对的排序

```objc
// QuickConversionRows.h
// 根据使用频率排序的快速转换表

static const struct {
  NSString *fromUnit;
  NSString *toUnit;
  double factor;
  NSInteger priority;  // 优先级：0-最高，100-最低
} QuickPressureConversions[] = {
  // 常用转换（优先级 0-10）
  {@"Pa", @"mmHg", 1/133.3224, 0},
  {@"mmHg", @"Pa", 133.3224, 0},
  {@"Pa", @"kgf/cm²", 1/98066.5, 1},
  {@"kgf/cm²", @"Pa", 98066.5, 1},
  {@"Pa", @"mH₂O", 1/9806.65, 2},
  
  // 工程常用（优先级 20-30）
  {@"kPa", @"MPa", 0.001, 20},
  {@"MPa", @"kPa", 1000, 20},
  
  // 其他（优先级 50+）
  {@"bar", @"Pa", 100000, 50},
  {@"atm", @"Pa", 101325, 50},
};

NSArray<NSArray *> *GetQuickConversionsForCategory(UnitCategory category,
                                                   NSInteger maxCount) {
  NSMutableArray *result = [NSMutableArray array];
  
  if (category == UnitCategoryPressure) {
    // 按优先级排序
    NSArray *sorted = [NSArray arrayWithObjects:QuickPressureConversions
        count:sizeof(QuickPressureConversions)/sizeof(QuickPressureConversions[0])]
        sortedArrayUsingComparator:^(id a, id b) {
          return [a[@"priority"] compare:b[@"priority"]];
        }];
    
    for (NSDictionary *conversion in sorted) {
      if (result.count >= maxCount) break;
      [result addObject:@[
          [NSString stringWithFormat:@"%@ → %@",
              conversion[@"fromUnit"], conversion[@"toUnit"]],
          conversion[@"factor"]
      ]];
    }
  }
  
  return result;
}
```

## 7. 配置持久化

### 7.1 用户偏好存储

```objc
// UnitConversionPreferences.h
@interface UnitConversionPreferences : NSObject

// 层高设置（2.0-12.0 米，默认 3.0）
+ (double)floorHeight;
+ (void)setFloorHeight:(double)meters;

// 消防压力类别（1, 2, 3，默认 3）
+ (NSInteger)fireCategory;
+ (void)setFireCategory:(NSInteger)category;

// 消防静压参考值（每个类别一个）
+ (double)firePressureMPaForCategory:(NSInteger)category;
+ (void)setFirePressureMPa:(double)value forCategory:(NSInteger)category;

@end

// 实现：使用 NSUserDefaults
@implementation UnitConversionPreferences

static NSString *const FloorHeightKey = @"com.squirrel.unit.floorHeight";
static NSString *const FireCategoryKey = @"com.squirrel.unit.fireCategory";
static NSString *const FirePressureBaseKey = @"com.squirrel.unit.firePressure";

+ (double)floorHeight {
  NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
  double value = [defaults doubleForKey:FloorHeightKey];
  return value > 0 ? value : 3.0;  // 默认 3.0 米
}

+ (void)setFloorHeight:(double)meters {
  if (meters >= 2.0 && meters <= 12.0) {
    [[NSUserDefaults standardUserDefaults] setDouble:meters forKey:FloorHeightKey];
  }
}

// ... 其他设置方法
@end
```

## 8. 测试用例补充

### 8.1 在 unit_conversion_test.m 中添加

```objc
// 压力转换完整性测试
static void TestPressureConversionCompleteness(void) {
  // 测试所有压力单位都能相互转换
  NSString *baseInput = @"1000pa";
  NSArray *rows = RowsForUnitInput(baseInput);
  
  // 验证包含所有必需的单位
  NSArray *requiredLabels = @[
    @"帕 (Pa)",
    @"千帕 (kPa)",
    @"兆帕 (MPa)",
    @"公斤压力 (kgf/cm²)",
    @"毫米汞柱 (mmHg)",
    @"水柱高度 (mH₂O)",
  ];
  
  for (NSString *label in requiredLabels) {
    BOOL found = NO;
    for (NSArray *row in rows) {
      if ([row[0] isEqualToString:label]) {
        found = YES;
        break;
      }
    }
    assert(found && "Missing required pressure unit");
  }
}

// 面积几何计算测试
static void TestAreaGeometryCalculation(void) {
  NSArray *rows = RowsForUnitInput(@"100m2");
  
  // 找到"正方形边长"行
  for (NSArray *row in rows) {
    if ([row[0] containsString:@"正方形边长"]) {
      double edgeLength = [row[1] doubleValue];
      double expectedEdge = sqrt(100);  // ≈ 10
      assert(fabs(edgeLength - expectedEdge) < 0.01);
      return;
    }
  }
  assert(!"Missing geometry calculation");
}

// 数量级亿的显示测试
static void TestChineseHundredMillionDisplay(void) {
  NSArray *rows = RowsForUnitInput(@"2.7B");
  
  BOOL found = NO;
  for (NSArray *row in rows) {
    if ([row[0] isEqualToString:@"亿 (亿)"]) {
      assert([row[1] isEqualToString:@"27亿"]);
      found = YES;
      break;
    }
  }
  assert(found);
}
```

## 总结

本实现指南提供了：

1. **统一的数据结构** - 便于扩展和维护
2. **压力单位的完整支持** - 包括消防应用
3. **几何计算集成** - 面积和体积的边长/体积
4. **数量级规范化** - 完整的中文展示
5. **单位解析框架** - 统一的识别接口
6. **配置持久化** - 用户偏好保存
7. **测试覆盖** - 完整的测试用例

可以按优先级分阶段实现，每个部分都是模块化的、可独立测试的。
