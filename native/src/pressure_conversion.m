// pressure_conversion.m
// 优化的压力单位转换实现

#import "pressure_conversion.h"
#import <math.h>

// 完整的压力单位定义表
const PressureUnitDef kPressureUnits[PRESSURE_UNIT_COUNT] = {
  // 基本 SI 单位
  {
    .key = @"pa",
    .symbol = @"Pa",
    .chineseName = @"帕",
    .pascalFactor = 1.0,
    .needsFullFormat = NO
  },
  {
    .key = @"kpa",
    .symbol = @"kPa",
    .chineseName = @"千帕",
    .pascalFactor = 1000.0,
    .needsFullFormat = NO
  },
  {
    .key = @"mpa",
    .symbol = @"MPa",
    .chineseName = @"兆帕",
    .pascalFactor = 1000000.0,
    .needsFullFormat = NO
  },
  
  // 工程常用单位
  {
    .key = @"bar",
    .symbol = @"bar",
    .chineseName = @"巴",
    .pascalFactor = 100000.0,
    .needsFullFormat = NO
  },
  {
    .key = @"atm",
    .symbol = @"atm",
    .chineseName = @"标准大气压",
    .pascalFactor = 101325.0,
    .needsFullFormat = NO
  },
  
  // 压力工程单位
  {
    .key = @"kgf/cm²",
    .symbol = @"kgf/cm²",
    .chineseName = @"公斤压力",
    .pascalFactor = 98066.5,
    .needsFullFormat = YES  // 完整格式，不标为质量单位
  },
  
  // 非 SI 单位
  {
    .key = @"mmhg",
    .symbol = @"mmHg",
    .chineseName = @"毫米汞柱",
    .pascalFactor = 133.3224,
    .needsFullFormat = NO
  },
  {
    .key = @"mh2o",
    .symbol = @"mH₂O",
    .chineseName = @"水柱高度",
    .pascalFactor = 9806.65,
    .needsFullFormat = NO
  },
  
  // 英制单位
  {
    .key = @"psi",
    .symbol = @"psi",
    .chineseName = @"磅力/平方英寸",
    .pascalFactor = 6894.757,
    .needsFullFormat = NO
  }
};

// 单位别名映射表
static NSDictionary<NSString *, NSString *> *PressureUnitAliases(void) {
  static NSDictionary *aliases = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    aliases = @{
      // Pa
      @"pa": @"pa", @"Pa": @"pa", @"PA": @"pa", @"帕": @"pa", @"帕斯卡": @"pa",
      
      // kPa
      @"kpa": @"kpa", @"kPa": @"kpa", @"KPA": @"kpa", @"千帕": @"kpa", @"kp": @"kpa", @"KP": @"kpa",
      
      // MPa
      @"mpa": @"mpa", @"MPa": @"mpa", @"MPA": @"mpa", @"兆帕": @"mpa", @"mp": @"mpa", @"MP": @"mpa",
      
      // bar
      @"bar": @"bar", @"Bar": @"bar", @"BAR": @"bar",
      
      // atm
      @"atm": @"atm", @"Atm": @"atm", @"ATM": @"atm", @"标准大气压": @"atm",
      
      // kgf/cm²
      @"kgf/cm²": @"kgf/cm²", @"kgf/cm^2": @"kgf/cm²",
      @"kg/cm²": @"kgf/cm²", @"kg/cm^2": @"kgf/cm²",
      @"kg/cm2": @"kgf/cm²", @"kgf/cm2": @"kgf/cm²",
      @"公斤压力": @"kgf/cm²", @"千克力每平方厘米": @"kgf/cm²",
      
      // mmHg
      @"mmhg": @"mmhg", @"mmHg": @"mmhg", @"MMHG": @"mmhg", @"毫米汞柱": @"mmhg",
      
      // mH₂O
      @"mh2o": @"mh2o", @"mH2O": @"mh2o", @"MH2O": @"mh2o",
      @"m水柱": @"mh2o", @"米水柱": @"mh2o", @"米水头": @"mh2o",
      @"mwater": @"mh2o", @"mwc": @"mh2o",
      
      // psi
      @"psi": @"psi", @"PSI": @"psi", @"磅力/平方英寸": @"psi",
      
      // 层数特殊处理
      @"层": @"floor", @"层高": @"floor", @"floor": @"floor",
      @"floors": @"floor", @"storeys": @"floor", @"stories": @"floor",
    };
  });
  return aliases;
}

// 层数估算
double EstimateFloors(double pressurePa, double floorHeightMeters) {
  if (floorHeightMeters <= 0 || !isfinite(pressurePa) || pressurePa < 0) {
    return NAN;
  }
  // 公式：层数 = 压力(Pa) / (层高m × 9806.65)
  // 其中 9806.65 Pa/m ≈ ρg (淡水密度 × 重力加速度)
  return pressurePa / (floorHeightMeters * 9806.65);
}

// 消防层数估算
double EstimateFireFloors(double pressurePa,
                          double floorHeightMeters,
                          FirePressureCategory category) {
  if (floorHeightMeters <= 0 || !isfinite(pressurePa) || pressurePa < 0) {
    return NAN;
  }
  
  // 加上静压参考值
  double staticPressurePa = FireStaticPressureReferenceMPa(category) * 1000000.0;
  double totalPressurePa = pressurePa + staticPressurePa;
  
  return EstimateFloors(totalPressurePa, floorHeightMeters);
}

// 获取消防压力类别的静压参考值
double FireStaticPressureReferenceMPa(FirePressureCategory category) {
  switch (category) {
    case FirePressureCategoryClass1:
      return 0.10;  // 0.10 MPa
    case FirePressureCategoryClass2:
      return 0.07;  // 0.07 MPa
    case FirePressureCategoryOther:
    default:
      return 0.01;  // 0.01 MPa（默认）
  }
}

// 获取消防类别的中文名称
NSString *FireCategoryChineseName(FirePressureCategory category) {
  switch (category) {
    case FirePressureCategoryClass1:
      return @"一类高层";
    case FirePressureCategoryClass2:
      return @"二类高层";
    case FirePressureCategoryOther:
    default:
      return @"其它建筑";
  }
}

// 解析压力输入
double ParsePressureInput(NSString *input, NSString * _Nullable * _Nullable outUnit) {
  if (!input || !input.length) {
    return NAN;
  }
  
  // 1. 提取数值部分
  NSScanner *scanner = [NSScanner scannerWithString:input];
  scanner.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
  double value = 0;
  
  if (![scanner scanDouble:&value] || !isfinite(value)) {
    return NAN;
  }
  
  // 2. 提取单位部分
  NSString *unitPart = [[input substringFromIndex:scanner.scanLocation]
      stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
  
  if (!unitPart.length) {
    return NAN;  // 无单位
  }
  
  // 3. 处理度数符号
  unitPart = [unitPart stringByReplacingOccurrencesOfString:@"°" withString:@""];
  
  // 4. 查找别名映射
  NSDictionary *aliases = PressureUnitAliases();
  NSString *normalizedUnit = aliases[unitPart];
  
  if (!normalizedUnit) {
    // 尝试小写匹配
    normalizedUnit = aliases[unitPart.lowercaseString];
  }
  
  if (!normalizedUnit) {
    // 尝试大写匹配（处理 MPa/MPA 等大小写敏感单位）
    normalizedUnit = aliases[unitPart.uppercaseString];
  }
  
  if (!normalizedUnit) {
    return NAN;  // 单位不识别
  }
  
  // 5. 根据规范化单位查找转换因子
  double factor = 0;
  NSString *recognizedUnit = nil;
  
  for (NSUInteger i = 0; i < PRESSURE_UNIT_COUNT; ++i) {
    if ([normalizedUnit caseInsensitiveCompare:kPressureUnits[i].key] == NSOrderedSame) {
      factor = kPressureUnits[i].pascalFactor;
      recognizedUnit = kPressureUnits[i].symbol;
      break;
    }
  }
  
  if (factor == 0) {
    return NAN;  // 单位表中未找到
  }
  
  if (outUnit != NULL) {
    *outUnit = recognizedUnit;
  }
  
  return value * factor;  // 转换为帕
}

// 格式化压力值
NSString *FormatPressure(double pascals, NSString *targetUnit) {
  if (!targetUnit || !isfinite(pascals)) {
    return nil;
  }
  
  for (NSUInteger i = 0; i < PRESSURE_UNIT_COUNT; ++i) {
    if ([kPressureUnits[i].symbol isEqualToString:targetUnit]) {
      double value = pascals / kPressureUnits[i].pascalFactor;
      
      // 使用科学计数法表示非常小或非常大的数
      if (fabs(value) > 1e-9 && fabs(value) < 1e9) {
        return [NSString stringWithFormat:@"%.7g", value];
      } else {
        return [NSString stringWithFormat:@"%.7e", value];
      }
    }
  }
  
  return nil;  // 单位不支持
}
