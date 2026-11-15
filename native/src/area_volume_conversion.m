// area_volume_conversion.m
// 面积和体积单位转换实现

#import "area_volume_conversion.h"
#import <math.h>

// 面积单位换算表（平方米为基准）
static NSDictionary<NSString *, NSNumber *> *AreaUnitsToSquareMeters(void) {
  static NSDictionary *units = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    units = @{
      @"km²": @(1000000.0), @"km2": @(1000000.0), @"km^2": @(1000000.0), @"平方公里": @(1000000.0),
      @"m²": @(1.0), @"m2": @(1.0), @"m^2": @(1.0), @"平方米": @(1.0), @"平米": @(1.0), @"pingfang": @(1.0),
      @"dm²": @(0.01), @"dm2": @(0.01), @"dm^2": @(0.01), @"平方分米": @(0.01),
      @"cm²": @(0.0001), @"cm2": @(0.0001), @"cm^2": @(0.0001), @"平方厘米": @(0.0001),
      @"mm²": @(1e-6), @"mm2": @(1e-6), @"mm^2": @(1e-6), @"平方毫米": @(1e-6),
      @"ha": @(10000.0), @"公顷": @(10000.0),
      @"acre": @(4046.856), @"英亩": @(4046.856),
      @"ft²": @(0.092903), @"ft2": @(0.092903), @"ft^2": @(0.092903), @"平方英尺": @(0.092903),
    };
  });
  return units;
}

// 体积单位换算表（立方米为基准）
static NSDictionary<NSString *, NSNumber *> *VolumeUnitsToCubicMeters(void) {
  static NSDictionary *units = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    units = @{
      @"km³": @(1e9), @"km3": @(1e9), @"km^3": @(1e9), @"立方公里": @(1e9),
      @"m³": @(1.0), @"m3": @(1.0), @"m^3": @(1.0), @"立方米": @(1.0), @"lifang": @(1.0), @"立方": @(1.0),
      @"dm³": @(0.001), @"dm3": @(0.001), @"dm^3": @(0.001), @"立方分米": @(0.001),
      @"cm³": @(1e-6), @"cm3": @(1e-6), @"cm^3": @(1e-6), @"立方厘米": @(1e-6),
      @"mm³": @(1e-9), @"mm3": @(1e-9), @"mm^3": @(1e-9), @"立方毫米": @(1e-9),
      @"L": @(0.001), @"l": @(0.001), @"升": @(0.001),
      @"mL": @(1e-6), @"ml": @(1e-6), @"毫升": @(1e-6),
      @"gal": @(0.00378541), @"加仑": @(0.00378541),
      @"qt": @(0.000946353), @"夸脱": @(0.000946353),
      @"pt": @(0.000473176), @"品脱": @(0.000473176),
    };
  });
  return units;
}

// 单位符号表
static NSDictionary<NSString *, NSString *> *AreaUnitSymbols(void) {
  static NSDictionary *symbols = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    symbols = @{
      @"km²": @"km²", @"m²": @"m²", @"dm²": @"dm²", @"cm²": @"cm²",
      @"mm²": @"mm²", @"ha": @"ha", @"acre": @"acre", @"ft²": @"ft²",
    };
  });
  return symbols;
}

static NSDictionary<NSString *, NSString *> *VolumeUnitSymbols(void) {
  static NSDictionary *symbols = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    symbols = @{
      @"km³": @"km³", @"m³": @"m³", @"dm³": @"dm³", @"cm³": @"cm³",
      @"mm³": @"mm³", @"L": @"L", @"mL": @"mL", @"gal": @"gal",
      @"qt": @"qt", @"pt": @"pt",
    };
  });
  return symbols;
}

// 几何计算函数

double SquareSideLengthFromArea(double squareMeters) {
  if (squareMeters < 0 || !isfinite(squareMeters)) {
    return NAN;
  }
  return sqrt(squareMeters);
}

double CubeSideLengthFromVolume(double cubicMeters) {
  if (cubicMeters < 0 || !isfinite(cubicMeters)) {
    return NAN;
  }
  return cbrt(cubicMeters);
}

// 单位识别和转换函数

double ParseAreaInput(NSString *input, NSString * _Nullable * _Nullable outUnit) {
  if (!input || !input.length) {
    return NAN;
  }
  
  // 提取数值
  NSScanner *scanner = [NSScanner scannerWithString:input];
  scanner.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
  double value = 0;
  
  if (![scanner scanDouble:&value] || !isfinite(value)) {
    return NAN;
  }
  
  // 提取单位
  NSString *unitPart = [[input substringFromIndex:scanner.scanLocation]
      stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
  
  if (!unitPart.length) {
    return NAN;
  }
  
  // 查找单位
  NSDictionary *areaUnits = AreaUnitsToSquareMeters();
  NSNumber *factor = areaUnits[unitPart];
  
  if (!factor) {
    factor = areaUnits[unitPart.lowercaseString];
  }
  
  if (!factor) {
    return NAN;
  }
  
  // 确定标准符号
  NSDictionary *symbols = AreaUnitSymbols();
  NSString *standardSymbol = nil;
  
  if (areaUnits[unitPart]) {
    // 直接找到的，查找它的标准符号
    if ([unitPart hasPrefix:@"km"]) standardSymbol = @"km²";
    else if ([unitPart hasPrefix:@"dm"]) standardSymbol = @"dm²";
    else if ([unitPart hasPrefix:@"cm"]) standardSymbol = @"cm²";
    else if ([unitPart hasPrefix:@"mm"]) standardSymbol = @"mm²";
    else if ([unitPart hasPrefix:@"m"]) standardSymbol = @"m²";
    else standardSymbol = symbols[unitPart] ?: unitPart;
  } else {
    standardSymbol = symbols[unitPart.lowercaseString] ?: symbols[areaUnits[unitPart.lowercaseString]];
  }
  
  if (!standardSymbol) {
    standardSymbol = @"m²";  // 默认
  }
  
  if (outUnit != NULL) {
    *outUnit = standardSymbol;
  }
  
  return value * factor.doubleValue;
}

double ParseVolumeInput(NSString *input, NSString * _Nullable * _Nullable outUnit) {
  if (!input || !input.length) {
    return NAN;
  }
  
  // 提取数值
  NSScanner *scanner = [NSScanner scannerWithString:input];
  scanner.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
  double value = 0;
  
  if (![scanner scanDouble:&value] || !isfinite(value)) {
    return NAN;
  }
  
  // 提取单位
  NSString *unitPart = [[input substringFromIndex:scanner.scanLocation]
      stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
  
  if (!unitPart.length) {
    return NAN;
  }
  
  // 查找单位
  NSDictionary *volumeUnits = VolumeUnitsToCubicMeters();
  NSNumber *factor = volumeUnits[unitPart];
  
  if (!factor) {
    factor = volumeUnits[unitPart.lowercaseString];
  }
  
  if (!factor) {
    return NAN;
  }
  
  // 确定标准符号
  NSDictionary *symbols = VolumeUnitSymbols();
  NSString *standardSymbol = symbols[unitPart] ?: symbols[unitPart.lowercaseString];
  
  if (!standardSymbol) {
    standardSymbol = @"m³";  // 默认
  }
  
  if (outUnit != NULL) {
    *outUnit = standardSymbol;
  }
  
  return value * factor.doubleValue;
}

NSString * _Nullable FormatArea(double squareMeters, NSString *targetUnit) {
  if (!targetUnit || !isfinite(squareMeters)) {
    return nil;
  }
  
  NSDictionary *areaUnits = AreaUnitsToSquareMeters();
  NSNumber *factor = areaUnits[targetUnit];
  
  if (!factor) {
    return nil;
  }
  
  double value = squareMeters / factor.doubleValue;
  
  if (fabs(value) > 1e-9 && fabs(value) < 1e9) {
    return [NSString stringWithFormat:@"%.7g", value];
  } else {
    return [NSString stringWithFormat:@"%.7e", value];
  }
}

NSString * _Nullable FormatVolume(double cubicMeters, NSString *targetUnit) {
  if (!targetUnit || !isfinite(cubicMeters)) {
    return nil;
  }
  
  NSDictionary *volumeUnits = VolumeUnitsToCubicMeters();
  NSNumber *factor = volumeUnits[targetUnit];
  
  if (!factor) {
    return nil;
  }
  
  double value = cubicMeters / factor.doubleValue;
  
  if (fabs(value) > 1e-9 && fabs(value) < 1e9) {
    return [NSString stringWithFormat:@"%.7g", value];
  } else {
    return [NSString stringWithFormat:@"%.7e", value];
  }
}
