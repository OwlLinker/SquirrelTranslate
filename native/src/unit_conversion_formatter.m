// unit_conversion_formatter.m
// 单位转换结果格式化实现

#import "unit_conversion_formatter.h"
#import "unit_conversion_i18n.h"
#import <math.h>

#pragma mark - ConversionResultRow Implementation

@implementation ConversionResultRow

- (instancetype)initWithFromValue:(double)fromVal
                         fromUnit:(NSString *)fromUnit
                           toValue:(double)toVal
                           toUnit:(NSString *)toUnit
                   isBidirectional:(BOOL)bidirectional {
  return [self initWithFromValue:fromVal
                       fromUnit:fromUnit
                         toValue:toVal
                         toUnit:toUnit
                           info:nil
                 isBidirectional:bidirectional];
}

- (instancetype)initWithFromValue:(double)fromVal
                         fromUnit:(NSString *)fromUnit
                           toValue:(double)toVal
                           toUnit:(NSString *)toUnit
                             info:(nullable NSString *)info
                   isBidirectional:(BOOL)bidirectional {
  self = [super init];
  if (self) {
    UnitConversionI18n *i18n = [UnitConversionI18n sharedI18n];
    NSNumberFormatter *formatter = [i18n numberFormatter];
    formatter.minimumFractionDigits = 0;
    formatter.maximumFractionDigits = 8;
    
    _fromValue = [formatter stringFromNumber:@(fromVal)];
    _fromUnit = [i18n localizedUnitSymbol:fromUnit];
    _toValue = [formatter stringFromNumber:@(toVal)];
    _toUnit = [i18n localizedUnitSymbol:toUnit];
    _info = info;
    _isBidirectional = bidirectional;
  }
  return self;
}

- (NSString *)displayText {
  NSMutableString *text = [NSMutableString string];
  [text appendFormat:@"%@ %@", self.fromValue, self.fromUnit];
  
  if (self.isBidirectional) {
    [text appendString:@" ⇄ "];
  } else {
    [text appendString:@" → "];
  }
  
  [text appendFormat:@"%@ %@", self.toValue, self.toUnit];
  
  if (self.info) {
    [text appendFormat:@" (%@)", self.info];
  }
  
  return [text copy];
}

- (NSString *)valueText {
  NSMutableString *text = [NSMutableString string];
  [text appendFormat:@"%@ %@", self.fromValue, self.fromUnit];
  [text appendString:@" = "];
  [text appendFormat:@"%@ %@", self.toValue, self.toUnit];
  return [text copy];
}

- (NSString *)description {
  return [NSString stringWithFormat:@"<ConversionResultRow: %@>", self.displayText];
}

@end

#pragma mark - UnitConversionFormatter Implementation

@interface UnitConversionFormatter ()
@property (nonatomic, assign) ConversionDisplayFormat displayFormat;
@property (nonatomic, assign) NSInteger minimumFractionDigits;
@property (nonatomic, assign) NSInteger maximumFractionDigits;
@end

@implementation UnitConversionFormatter

#pragma mark - Singleton

+ (instancetype)sharedFormatter {
  static UnitConversionFormatter *sharedInstance = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    sharedInstance = [[UnitConversionFormatter alloc] init];
  });
  return sharedInstance;
}

- (instancetype)init {
  self = [super init];
  if (self) {
    _displayFormat = ConversionDisplayFormatWithSymbol;
    _minimumFractionDigits = 0;
    _maximumFractionDigits = 8;
  }
  return self;
}

#pragma mark - Format Management

- (void)setDisplayFormat:(ConversionDisplayFormat)format {
  self.displayFormat = format;
}

- (ConversionDisplayFormat)currentDisplayFormat {
  return self.displayFormat;
}

- (void)setMinimumFractionDigits:(NSInteger)minimumDigits
              maximumFractionDigits:(NSInteger)maximumDigits {
  self.minimumFractionDigits = minimumDigits;
  self.maximumFractionDigits = maximumDigits;
}

- (NSInteger)minimumFractionDigits {
  return self.minimumFractionDigits;
}

- (NSInteger)maximumFractionDigits {
  return self.maximumFractionDigits;
}

#pragma mark - Core Formatting

- (ConversionResultRow *)formatResult:(double)fromValue
                              fromUnit:(NSString *)fromUnit
                                toValue:(double)toValue
                                toUnit:(NSString *)toUnit {
  return [self formatResult:fromValue
                  fromUnit:fromUnit
                    toValue:toValue
                    toUnit:toUnit
                     info:nil];
}

- (ConversionResultRow *)formatResult:(double)fromValue
                              fromUnit:(NSString *)fromUnit
                                toValue:(double)toValue
                                toUnit:(NSString *)toUnit
                                 info:(nullable NSString *)info {
  ConversionResultRow *row = [[ConversionResultRow alloc] initWithFromValue:fromValue
                                                                   fromUnit:fromUnit
                                                                     toValue:toValue
                                                                     toUnit:toUnit
                                                                       info:info
                                                             isBidirectional:NO];
  return row;
}

#pragma mark - Pressure Formatting

- (NSArray<ConversionResultRow *> *)formatPressureResults:(double)pressurePa
                                                  fromUnit:(NSString *)fromUnit
                                                    toUnit:(NSString *)toUnit
                                               floorHeight:(double)floorHeight {
  NSMutableArray<ConversionResultRow *> *results = [NSMutableArray array];
  
  UnitConversionI18n *i18n = [UnitConversionI18n sharedI18n];
  
  // 基础转换结果（转换为 toUnit）
  // 这里简化处理，实际需要使用真实的转换因子
  double toValue = pressurePa;  // 占位符
  ConversionResultRow *basicRow = [self formatResult:pressurePa
                                            fromUnit:fromUnit
                                              toValue:toValue
                                              toUnit:toUnit];
  [results addObject:basicRow];
  
  // 层数估算
  if (floorHeight > 0 && floorHeight <= 12.0) {
    double floorCount = pressurePa / (floorHeight * 9806.65);
    NSString *floorInfo = [NSString stringWithFormat:@"%.1f%@", floorCount, [i18n textFloors]];
    
    ConversionResultRow *floorRow = [self formatResult:pressurePa
                                             fromUnit:fromUnit
                                               toValue:floorCount
                                               toUnit:[i18n textFloors]
                                                 info:floorInfo];
    [results addObject:floorRow];
  }
  
  return [results copy];
}

- (NSArray<ConversionResultRow *> *)formatFirePressureResults:(double)pressurePa
                                                     fromUnit:(NSString *)fromUnit
                                                       toUnit:(NSString *)toUnit
                                                  floorHeight:(double)floorHeight
                                                  fireCategory:(NSInteger)category
                                            staticPressureMPa:(double)staticPressure {
  NSMutableArray<ConversionResultRow *> *results = [NSMutableArray array];
  
  UnitConversionI18n *i18n = [UnitConversionI18n sharedI18n];
  
  // 基础转换
  double toValue = pressurePa;  // 占位符
  ConversionResultRow *basicRow = [self formatResult:pressurePa
                                            fromUnit:fromUnit
                                              toValue:toValue
                                              toUnit:toUnit];
  [results addObject:basicRow];
  
  // 消防层数估算
  if (floorHeight > 0 && floorHeight <= 12.0) {
    double floorCount = pressurePa / (floorHeight * 9806.65);
    
    NSString *categoryName;
    switch (category) {
      case 1:
        categoryName = @"一类";
        break;
      case 2:
        categoryName = @"二类";
        break;
      default:
        categoryName = @"其他";
        break;
    }
    
    NSString *floorInfo = [NSString stringWithFormat:@"%.1f%@(%@%@,静压%.2fMPa)",
                          floorCount, [i18n textFloors], categoryName, [i18n textFirePressure], staticPressure];
    
    ConversionResultRow *floorRow = [self formatResult:pressurePa
                                             fromUnit:fromUnit
                                               toValue:floorCount
                                               toUnit:[i18n textFloors]
                                                 info:floorInfo];
    [results addObject:floorRow];
  }
  
  return [results copy];
}

#pragma mark - Area/Volume Formatting

- (NSArray<ConversionResultRow *> *)formatAreaResults:(double)areaM2
                                              fromUnit:(NSString *)fromUnit
                                                toUnit:(NSString *)toUnit {
  NSMutableArray<ConversionResultRow *> *results = [NSMutableArray array];
  
  // 基础转换结果
  double toValue = areaM2;  // 占位符
  ConversionResultRow *basicRow = [self formatResult:areaM2
                                            fromUnit:fromUnit
                                              toValue:toValue
                                              toUnit:toUnit];
  [results addObject:basicRow];
  
  // 边长计算
  double edgeLength = sqrt(areaM2);
  UnitConversionI18n *i18n = [UnitConversionI18n sharedI18n];
  NSString *edgeInfo = [NSString stringWithFormat:@"边长%.2f%@", edgeLength, [i18n textMeter]];
  
  ConversionResultRow *edgeRow = [self formatResult:areaM2
                                          fromUnit:fromUnit
                                            toValue:edgeLength
                                            toUnit:@"m"
                                              info:edgeInfo];
  [results addObject:edgeRow];
  
  return [results copy];
}

- (NSArray<ConversionResultRow *> *)formatVolumeResults:(double)volumeM3
                                                fromUnit:(NSString *)fromUnit
                                                  toUnit:(NSString *)toUnit {
  NSMutableArray<ConversionResultRow *> *results = [NSMutableArray array];
  
  // 基础转换结果
  double toValue = volumeM3;  // 占位符
  ConversionResultRow *basicRow = [self formatResult:volumeM3
                                            fromUnit:fromUnit
                                              toValue:toValue
                                              toUnit:toUnit];
  [results addObject:basicRow];
  
  // 边长计算
  double edgeLength = cbrt(volumeM3);
  UnitConversionI18n *i18n = [UnitConversionI18n sharedI18n];
  NSString *edgeInfo = [NSString stringWithFormat:@"边长%.2f%@", edgeLength, [i18n textMeter]];
  
  ConversionResultRow *edgeRow = [self formatResult:volumeM3
                                          fromUnit:fromUnit
                                            toValue:edgeLength
                                            toUnit:@"m"
                                              info:edgeInfo];
  [results addObject:edgeRow];
  
  return [results copy];
}

#pragma mark - Quick Conversions

- (NSArray<ConversionResultRow *> *)formatQuickConversions:(double)value
                                                  fromUnit:(NSString *)fromUnit
                                             conversions:(NSArray *)conversions
                                              maxResults:(NSInteger)maxResults {
  NSMutableArray<ConversionResultRow *> *results = [NSMutableArray array];
  
  NSInteger count = 0;
  for (NSDictionary *conversion in conversions) {
    if (count >= maxResults) break;
    
    NSString *toUnit = conversion[@"toUnit"];
    if (!toUnit) continue;
    
    // 转换值（这里是占位符，实际需要真实转换）
    double toValue = value;  // 应该根据转换因子计算
    
    ConversionResultRow *row = [self formatResult:value
                                        fromUnit:fromUnit
                                          toValue:toValue
                                          toUnit:toUnit];
    [results addObject:row];
    count++;
  }
  
  return [results copy];
}

@end
