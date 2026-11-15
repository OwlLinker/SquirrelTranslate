// magnitude_conversion.m
// 数量级转换实现

#import "magnitude_conversion.h"
#import <math.h>

// 数量级映射（相对于 1 的倍数）
static NSDictionary<NSString *, NSNumber *> *MagnitudeFactors(void) {
  static NSDictionary *factors = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    factors = @{
      @"K": @(1e3),          // 千
      @"k": @(1e3),
      @"千": @(1e3),
      @"thousand": @(1e3),
      
      @"M": @(1e6),          // 百万
      @"m": @(1e6),
      @"百万": @(1e6),
      @"million": @(1e6),
      
      @"亿": @(1e8),         // 一亿
      @"yi": @(1e8),
      
      @"B": @(1e9),          // 十亿
      @"b": @(1e9),
      @"十亿": @(1e9),
      @"billion": @(1e9),
      
      @"T": @(1e12),         // 万亿
      @"t": @(1e12),
      @"万亿": @(1e12),
      @"trillion": @(1e12),
    };
  });
  return factors;
}

// 标准单位符号表
static NSDictionary<NSString *, NSString *> *MagnitudeSymbols(void) {
  static NSDictionary *symbols = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    symbols = @{
      @"K": @"K", @"k": @"K", @"千": @"K", @"thousand": @"K",
      @"M": @"M", @"m": @"M", @"百万": @"M", @"million": @"M",
      @"亿": @"亿", @"yi": @"亿",
      @"B": @"B", @"b": @"B", @"十亿": @"B", @"billion": @"B",
      @"T": @"T", @"t": @"T", @"万亿": @"T", @"trillion": @"T",
    };
  });
  return symbols;
}

double ParseMagnitudeInput(NSString *input, NSString * _Nullable * _Nullable outUnit) {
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
  NSDictionary *factors = MagnitudeFactors();
  NSNumber *factor = factors[unitPart];
  
  if (!factor) {
    return NAN;
  }
  
  // 获取标准符号
  NSDictionary *symbols = MagnitudeSymbols();
  NSString *standardSymbol = symbols[unitPart] ?: unitPart;
  
  if (outUnit != NULL) {
    *outUnit = standardSymbol;
  }
  
  return value * factor.doubleValue;
}

NSString * _Nullable FormatMagnitude(double value, NSString *targetUnit) {
  if (!targetUnit || !isfinite(value)) {
    return nil;
  }
  
  NSDictionary *factors = MagnitudeFactors();
  NSNumber *factor = factors[targetUnit];
  
  if (!factor) {
    return nil;
  }
  
  double converted = value / factor.doubleValue;
  
  if (fabs(converted) > 1e-9 && fabs(converted) < 1e9) {
    return [NSString stringWithFormat:@"%.7g", converted];
  } else {
    return [NSString stringWithFormat:@"%.7e", converted];
  }
}

NSString * _Nullable GetChineseHundredMillionRepresentation(double billions) {
  if (!isfinite(billions) || billions < 0) {
    return nil;
  }
  
  // 十亿(B) 转换为 亿
  // 1B = 10亿，所以需要乘以 10
  double yiCount = billions * 10.0;
  
  // 格式化为中文表示
  if (fabs(yiCount - round(yiCount)) < 1e-9) {
    // 是整数
    return [NSString stringWithFormat:@"%lld亿", (long long)round(yiCount)];
  } else {
    // 浮点数
    return [NSString stringWithFormat:@"%.7g亿", yiCount];
  }
}
