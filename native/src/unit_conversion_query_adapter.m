// unit_conversion_query_adapter.m
// U模式单位换算查询适配器

#import "unit_conversion_query_adapter.h"
#import "unit_parser.h"
#import "unit_conversion_formatter.h"
#import "unit_conversion_preferences.h"
#import "unit_conversion_priorities.h"
#import "unit_conversion_i18n.h"

// Forward declarations for conversion functions
extern double EstimateFloors(double pressurePa, double floorHeightMeters);
extern double ParsePressureInput(NSString *input, NSString * _Nullable * _Nullable outUnit);
extern double SquareSideLengthFromArea(double squareMeters);
extern double CubeSideLengthFromVolume(double cubicMeters);
extern double ParseAreaInput(NSString *input, NSString * _Nullable * _Nullable outUnit);
extern double ParseVolumeInput(NSString *input, NSString * _Nullable * _Nullable outUnit);
extern double ParseMagnitudeInput(NSString *input, NSString * _Nullable * _Nullable outUnit);

#pragma mark - Query Result Implementation

@interface UnitConversionQueryResult ()
@property (nonatomic, assign, readwrite) BOOL isValid;
@property (nonatomic, copy, readwrite, nullable) NSString *title;
@property (nonatomic, copy, readwrite) NSArray<NSArray *> *rows;
@property (nonatomic, assign, readwrite) NSInteger rowCount;
@end

@implementation UnitConversionQueryResult

- (instancetype)initInvalid {
  self = [super init];
  if (self) {
    _isValid = NO;
    _title = nil;
    _rows = @[];
    _rowCount = 0;
  }
  return self;
}

- (instancetype)initWithTitle:(nullable NSString *)title
                        rows:(NSArray<NSArray *> *)rows {
  self = [super init];
  if (self) {
    _isValid = YES;
    _title = [title copy];
    _rows = [rows copy];
    _rowCount = (NSInteger)rows.count;
  }
  return self;
}

+ (NSArray<NSArray *> *)queryRowsFromTitle:(nullable NSString *)title
                                  details:(NSArray<NSArray *> *)details {
  NSMutableArray *result = [NSMutableArray array];
  if (title) {
    [result addObject:@[title, @""]];
  }
  [result addObjectsFromArray:details];
  return [result copy];
}

@end

#pragma mark - Query Adapter Implementation

static UnitConversionQueryAdapter *_sharedAdapter = nil;

@interface UnitConversionQueryAdapter ()
@property (nonatomic, strong) UnitParser *parser;
@property (nonatomic, strong) UnitConversionFormatter *formatter;
@property (nonatomic, strong) UnitConversionPreferences *preferences;
@property (nonatomic, strong) UnitConversionPriorityManager *priorityManager;
@property (nonatomic, strong) UnitConversionI18n *i18n;
@property (nonatomic, copy) NSString *currentLanguage;
@end

@implementation UnitConversionQueryAdapter

+ (instancetype)sharedAdapter {
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    _sharedAdapter = [[UnitConversionQueryAdapter alloc] init];
  });
  return _sharedAdapter;
}

- (instancetype)init {
  self = [super init];
  if (self) {
    _parser = [UnitParser sharedParser];
    _formatter = [UnitConversionFormatter sharedFormatter];
    _preferences = [UnitConversionPreferences sharedPreferences];
    _priorityManager = [UnitConversionPriorityManager sharedManager];
    _i18n = [UnitConversionI18n sharedI18n];
    _currentLanguage = @"zh-Hans";
    
    // 初始化默认配置
    [_preferences setFloorHeight:3.0];
    [_preferences setFirePressureCategory:FirePressureCategoryClass1];
    [_i18n setLanguage:UILanguageSimplifiedChinese];
  }
  return self;
}

#pragma mark - Main Query Processing

- (UnitConversionQueryResult *)processQuery:(NSString *)input {
  if (!input || input.length == 0) {
    return [[UnitConversionQueryResult alloc] initInvalid];
  }
  
  NSString *trimmed = [input stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
  if (![trimmed.lowercaseString hasPrefix:@"uconv"]) {
    return [[UnitConversionQueryResult alloc] initInvalid];
  }
  
  NSString *queryPart = [trimmed substringFromIndex:5];
  queryPart = [queryPart stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
  
  if (queryPart.length == 0) {
    return [self helpQueryResult];
  }
  
  NSDictionary *parsed = [self parseValueAndUnit:queryPart];
  if (!parsed) {
    return [[UnitConversionQueryResult alloc] initInvalid];
  }
  
  double value = [parsed[@"value"] doubleValue];
  NSString *sourceUnit = parsed[@"unit"];
  
  UnitInfo *sourceInfo = [self->_parser unitInfoForKey:sourceUnit];
  if (!sourceInfo) {
    return [[UnitConversionQueryResult alloc] initInvalid];
  }
  
  return [self processConversion:value sourceUnit:sourceUnit sourceCategory:sourceInfo.category];
}

#pragma mark - Conversion Routing

- (UnitConversionQueryResult *)processConversion:(double)value
                                       sourceUnit:(NSString *)sourceUnit
                                    sourceCategory:(UnitCategory)category {
  NSMutableArray *rows = [NSMutableArray array];
  NSString *title = nil;
  
  switch (category) {
    case UnitCategoryPressure:
      title = @"压力转换";
      [rows addObjectsFromArray:[self processPressureConversion:value sourceUnit:sourceUnit]];
      break;
      
    case UnitCategoryArea:
    case UnitCategoryVolume:
      title = category == UnitCategoryArea ? @"面积转换" : @"体积转换";
      [rows addObjectsFromArray:[self processAreaVolumeConversion:value sourceUnit:sourceUnit category:category]];
      break;
      
    case UnitCategoryMagnitude:
      title = @"数量级转换";
      [rows addObjectsFromArray:[self processMagnitudeConversion:value sourceUnit:sourceUnit]];
      break;
      
    case UnitCategoryLength:
    case UnitCategoryMass:
    case UnitCategoryTemperature:
    case UnitCategoryCurrency:
      title = [NSString stringWithFormat:@"%@ 转换", [self categoryDisplayName:category]];
      [rows addObjectsFromArray:[self processQuickConversions:value sourceUnit:sourceUnit category:category]];
      break;
      
    default:
      return [[UnitConversionQueryResult alloc] initInvalid];
  }
  
  if (rows.count == 0) {
    return [[UnitConversionQueryResult alloc] initInvalid];
  }
  
  return [[UnitConversionQueryResult alloc] initWithTitle:title
                                                    rows:[self formatRowsForQuery:rows]];
}

#pragma mark - Conversion Methods

- (NSArray<NSArray *> *)processPressureConversion:(double)value sourceUnit:(NSString *)sourceUnit {
  NSMutableArray *rows = [NSMutableArray array];
  
  NSString *normalizedUnit = nil;
  double valuePa = ParsePressureInput([NSString stringWithFormat:@"%f%@", value, sourceUnit], &normalizedUnit);
  
  if (valuePa <= 0 || !isfinite(valuePa)) {
    return rows;
  }
  
  NSArray<UnitConversionPriority *> *topPriorities = [self->_priorityManager topPrioritiesForCategory:@"pressure" limit:5];
  NSMutableArray<NSString *> *targetUnits = [NSMutableArray array];
  for (UnitConversionPriority *p in topPriorities) {
    [targetUnits addObject:p.toUnit];
  }
  
  if (targetUnits.count == 0) {
    targetUnits = [NSMutableArray arrayWithArray:@[@"Pa", @"kPa", @"MPa", @"bar", @"atm"]];
  }
  
  for (NSString *targetUnit in targetUnits) {
    ConversionResultRow *row = [self->_formatter formatResult:value
                                                     fromUnit:sourceUnit
                                                       toValue:valuePa
                                                       toUnit:targetUnit];
    [rows addObject:@[row.displayText, row.valueText]];
  }
  
  // 添加层高估计
  if (valuePa > 0 && valuePa < 1000000) {
    double floorHeight = [self->_preferences floorHeightInMeters];
    double floors = EstimateFloors(valuePa, floorHeight);
    if (floors > 0 && floors < 500) {
      NSString *floorInfo = [NSString stringWithFormat:@"约 %.0f 层 (层高%.1fm)", floors, floorHeight];
      [rows addObject:@[@"Pa → 层数", floorInfo]];
    }
  }
  
  return [rows copy];
}

- (NSArray<NSArray *> *)processAreaVolumeConversion:(double)value
                                          sourceUnit:(NSString *)sourceUnit
                                           category:(UnitCategory)category {
  NSMutableArray *rows = [NSMutableArray array];
  
  double baseSI;
  if (category == UnitCategoryArea) {
    baseSI = ParseAreaInput([NSString stringWithFormat:@"%f%@", value, sourceUnit], nil);
  } else {
    baseSI = ParseVolumeInput([NSString stringWithFormat:@"%f%@", value, sourceUnit], nil);
  }
  
  if (baseSI < 0) {
    return rows;
  }
  
  NSString *categoryName = category == UnitCategoryArea ? @"area" : @"volume";
  NSArray<UnitConversionPriority *> *topPriorities = [self->_priorityManager topPrioritiesForCategory:categoryName limit:5];
  NSMutableArray<NSString *> *targetUnits = [NSMutableArray array];
  for (UnitConversionPriority *p in topPriorities) {
    [targetUnits addObject:p.toUnit];
  }
  
  if (targetUnits.count == 0) {
    targetUnits = [NSMutableArray arrayWithArray:
      category == UnitCategoryArea ? @[@"m2", @"km2", @"acre", @"ha", @"mi2"] :
      @[@"m3", @"l", @"ml", @"cm3", @"gal"]];
  }
  
  for (NSString *targetUnit in targetUnits) {
    ConversionResultRow *row = [self->_formatter formatResult:value
                                                     fromUnit:sourceUnit
                                                       toValue:baseSI
                                                       toUnit:targetUnit];
    [rows addObject:@[row.displayText, row.valueText]];
  }
  
  return [rows copy];
}

- (NSArray<NSArray *> *)processMagnitudeConversion:(double)value sourceUnit:(NSString *)sourceUnit {
  NSMutableArray *rows = [NSMutableArray array];
  
  double baseValue = ParseMagnitudeInput([NSString stringWithFormat:@"%f%@", value, sourceUnit], nil);
  if (baseValue < 0) {
    return rows;
  }
  
  NSArray<UnitConversionPriority *> *topPriorities = [self->_priorityManager topPrioritiesForCategory:@"magnitude" limit:6];
  NSMutableArray<NSString *> *targetUnits = [NSMutableArray array];
  for (UnitConversionPriority *p in topPriorities) {
    [targetUnits addObject:p.toUnit];
  }
  if (targetUnits.count == 0) {
    targetUnits = [NSMutableArray arrayWithArray:@[@"", @"K", @"M", @"B", @"T", @"yi"]];
  }
  
  for (NSString *targetUnit in targetUnits) {
    ConversionResultRow *row = [self->_formatter formatResult:value
                                                     fromUnit:sourceUnit
                                                       toValue:baseValue
                                                       toUnit:targetUnit];
    [rows addObject:@[row.displayText, row.valueText]];
  }
  
  return [rows copy];
}

- (NSArray<NSArray *> *)processQuickConversions:(double)value
                                      sourceUnit:(NSString *)sourceUnit
                                       category:(UnitCategory)category {
  NSMutableArray *rows = [NSMutableArray array];
  
  NSString *categoryName = [self categoryNameForUnitCategory:category];
  NSArray<UnitConversionPriority *> *topPriorities = [self->_priorityManager topPrioritiesForCategory:categoryName limit:8];
  
  for (UnitConversionPriority *priority in topPriorities) {
    ConversionResultRow *row = [self->_formatter formatResult:value
                                                     fromUnit:sourceUnit
                                                       toValue:value
                                                       toUnit:priority.toUnit];
    [rows addObject:@[row.displayText, row.valueText]];
  }
  
  return [rows copy];
}

#pragma mark - Helpers

- (NSString *)categoryDisplayName:(UnitCategory)category {
  switch (category) {
    case UnitCategoryPressure: return @"压力";
    case UnitCategoryLength: return @"长度";
    case UnitCategoryArea: return @"面积";
    case UnitCategoryVolume: return @"体积";
    case UnitCategoryMass: return @"质量";
    case UnitCategoryTemperature: return @"温度";
    case UnitCategoryMagnitude: return @"数量级";
    case UnitCategoryCurrency: return @"货币";
    default: return @"单位";
  }
}

- (NSString *)categoryNameForUnitCategory:(UnitCategory)category {
  switch (category) {
    case UnitCategoryPressure: return @"pressure";
    case UnitCategoryLength: return @"length";
    case UnitCategoryArea: return @"area";
    case UnitCategoryVolume: return @"volume";
    case UnitCategoryMass: return @"mass";
    case UnitCategoryTemperature: return @"temperature";
    case UnitCategoryMagnitude: return @"magnitude";
    case UnitCategoryCurrency: return @"currency";
    default: return @"unknown";
  }
}

- (NSArray<NSArray *> *)formatRowsForQuery:(NSArray<NSArray *> *)rows {
  NSMutableArray *formatted = [NSMutableArray array];
  for (NSArray *row in rows) {
    if ([row isKindOfClass:NSArray.class] && row.count >= 1) {
      [formatted addObject:row.count >= 2 ? @[row[0], row[1]] : @[row[0], @""]];
    }
  }
  return [formatted copy];
}

- (UnitConversionQueryResult *)helpQueryResult {
  NSArray<NSArray *> *rows = @[
    @[@"uconv5kg", @"5 kg 转换"],
    @[@"uconv2.6mp1", @"2.6 MPa 消防类别 1"],
    @[@"uconv100rmb", @"100 RMB 转换"],
    @[@"uconv5mi / uconv5m", @"支持多单位查询"],
  ];
  
  return [[UnitConversionQueryResult alloc] initWithTitle:@"单位换算帮助" rows:rows];
}

- (nullable NSDictionary *)parseValueAndUnit:(NSString *)input {
  if (!input || input.length == 0) return nil;
  
  NSMutableString *valueStr = [NSMutableString string];
  NSMutableString *unitStr = [NSMutableString string];
  
  BOOL inDecimal = NO;
  for (NSUInteger i = 0; i < input.length; i++) {
    unichar ch = [input characterAtIndex:i];
    if ((ch >= '0' && ch <= '9') || (ch == '.' && !inDecimal)) {
      if (ch == '.') inDecimal = YES;
      [valueStr appendFormat:@"%c", ch];
    } else {
      [unitStr appendString:[input substringFromIndex:i]];
      break;
    }
  }
  
  if (valueStr.length == 0 || unitStr.length == 0) return nil;
  
  double value = valueStr.doubleValue;
  if (value <= 0 || !isfinite(value)) return nil;
  
  ParsedUnit *parsed = [self->_parser parseUnit:unitStr];
  if (!parsed.isValid) return nil;
  
  return @{@"value": @(value), @"unit": parsed.normalizedUnit};
}

- (NSArray<NSString *> *)recommendedTargetUnitsForSource:(NSString *)sourceUnit {
  UnitInfo *sourceInfo = [self->_parser unitInfoForKey:sourceUnit];
  if (!sourceInfo) return @[];
  
  NSString *categoryName = [self categoryNameForUnitCategory:sourceInfo.category];
  NSArray<UnitConversionPriority *> *topPriorities = [self->_priorityManager topPrioritiesForCategory:categoryName limit:10];
  
  NSMutableArray<NSString *> *result = [NSMutableArray array];
  for (UnitConversionPriority *p in topPriorities) {
    [result addObject:p.toUnit];
  }
  return [result copy];
}

#pragma mark - Configuration

- (void)setConfiguredFloorHeight:(double)height {
  [self->_preferences setFloorHeight:height];
}

- (double)configuredFloorHeight {
  return [self->_preferences floorHeightInMeters];
}

- (void)setConfiguredFireCategory:(NSInteger)category {
  [self->_preferences setFirePressureCategory:(FirePressureCategory)category];
}

- (NSInteger)configuredFireCategory {
  return (NSInteger)[self->_preferences firePressureCategory];
}

- (void)setLanguage:(NSString *)language {
  _currentLanguage = [language copy];
  
  UILanguage lang = UILanguageSimplifiedChinese;
  if ([language isEqualToString:@"zh-Hant"]) {
    lang = UILanguageTraditionalChinese;
  } else if ([language isEqualToString:@"en"]) {
    lang = UILanguageEnglish;
  } else if ([language isEqualToString:@"ja"]) {
    lang = UILanguageJapanese;
  } else if ([language isEqualToString:@"ko"]) {
    lang = UILanguageKorean;
  }
  
  [self->_i18n setLanguage:lang];
}

- (NSString *)currentLanguage {
  return _currentLanguage;
}

#pragma mark - Public Info

+ (NSArray<NSString *> *)usageInstructionsForLanguage:(NSString *)language {
  NSDictionary *instructions = @{
    @"zh-Hans": @[
      @"格式: uconv数值单位",
      @"例如: uconv5kg, uconv2.6mp1, uconv100rmb",
      @"支持: 压力、长度、面积、体积、质量、温度、数量级、货币"
    ],
    @"en": @[
      @"Format: uconv<number><unit>",
      @"Examples: uconv5kg, uconv2.6mp1, uconv100rmb",
      @"Supports: Pressure, Length, Area, Volume, Mass, Temperature, Magnitude, Currency"
    ]
  };
  
  return instructions[language] ?: instructions[@"zh-Hans"] ?: @[];
}

- (NSDictionary<NSString *, NSArray<NSString *> *> *)supportedUnitsMap {
  NSMutableDictionary *map = [NSMutableDictionary dictionary];
  
  UnitCategory categories[] = {
    UnitCategoryPressure, UnitCategoryLength, UnitCategoryArea,
    UnitCategoryVolume, UnitCategoryMass, UnitCategoryTemperature,
    UnitCategoryMagnitude, UnitCategoryCurrency
  };
  
  for (NSUInteger i = 0; i < sizeof(categories) / sizeof(categories[0]); i++) {
    UnitCategory category = categories[i];
    NSArray<UnitInfo *> *units = [self->_parser unitsInCategory:category];
    NSMutableArray *symbols = [NSMutableArray array];
    
    for (UnitInfo *info in units) {
      [symbols addObject:info.displaySymbol];
    }
    
    map[[self categoryDisplayName:category]] = [symbols copy];
  }
  
  return [map copy];
}

@end
