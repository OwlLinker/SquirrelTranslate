// unit_parser.m
// 统一的单位识别解析框架实现

#import "unit_parser.h"
#import <Foundation/Foundation.h>

#pragma mark - UnitInfo Implementation

@implementation UnitInfo

- (instancetype)initWithKey:(NSString *)key
                    symbol:(NSString *)symbol
              chineseName:(NSString *)name
                 category:(UnitCategory)category
              baseFactor:(double)factor {
  self = [super init];
  if (self) {
    _standardKey = [key lowercaseString];
    _displaySymbol = symbol;
    _chineseName = name;
    _category = category;
    _baseFactorOrValue = factor;
  }
  return self;
}

- (NSString *)description {
  return [NSString stringWithFormat:@"<UnitInfo: %@ (%@) - %@>",
          self.displaySymbol, self.chineseName, self.standardKey];
}

@end

#pragma mark - ParsedUnit Implementation

@implementation ParsedUnit

- (instancetype)initWithOriginal:(NSString *)original
                      normalized:(NSString *)normalized
                        unitInfo:(UnitInfo *)info {
  self = [super init];
  if (self) {
    _isValid = YES;
    _originalInput = original;
    _normalizedUnit = normalized;
    _unitInfo = info;
    _reason = nil;
  }
  return self;
}

- (instancetype)initFailureWithOriginal:(NSString *)original
                                reason:(NSString *)reason {
  self = [super init];
  if (self) {
    _isValid = NO;
    _originalInput = original;
    _normalizedUnit = nil;
    _unitInfo = nil;
    _reason = reason;
  }
  return self;
}

- (NSString *)description {
  if (self.isValid) {
    return [NSString stringWithFormat:@"<ParsedUnit: %@ -> %@>",
            self.originalInput, self.normalizedUnit];
  } else {
    return [NSString stringWithFormat:@"<ParsedUnit INVALID: %@ (%@)>",
            self.originalInput, self.reason];
  }
}

@end

#pragma mark - UnitParser Implementation

@interface UnitParser ()
@property (nonatomic, strong) NSMutableDictionary<NSString *, UnitInfo *> *unitRegistry;  // key -> UnitInfo
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSString *> *aliasMap;      // alias -> key
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, NSMutableArray<NSString *> *> *categoryMap; // category -> [keys]
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSMutableSet<NSString *> *> *reverseAliasMap; // key -> {aliases}
@end

@implementation UnitParser

#pragma mark - Singleton

+ (instancetype)sharedParser {
  static UnitParser *sharedInstance = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    sharedInstance = [[UnitParser alloc] init];
  });
  return sharedInstance;
}

- (instancetype)init {
  self = [super init];
  if (self) {
    _unitRegistry = [NSMutableDictionary dictionary];
    _aliasMap = [NSMutableDictionary dictionary];
    _categoryMap = [NSMutableDictionary dictionary];
    _reverseAliasMap = [NSMutableDictionary dictionary];
  }
  return self;
}

#pragma mark - Unit Registration

- (void)registerUnit:(UnitInfo *)unitInfo withAliases:(nullable NSArray<NSString *> *)aliases {
  if (!unitInfo || !unitInfo.standardKey) {
    return;
  }
  
  NSString *key = unitInfo.standardKey;
  
  // 注册单位信息
  self.unitRegistry[key] = unitInfo;
  
  // 注册主键别名（映射到自己）
  self.aliasMap[key] = key;
  
  // 初始化反向别名集合
  NSMutableSet<NSString *> *unitAliases = [NSMutableSet setWithObject:key];
  
  // 注册其他别名
  if (aliases && aliases.count > 0) {
    for (NSString *alias in aliases) {
      NSString *normalizedAlias = [alias lowercaseString];
      if (normalizedAlias.length > 0) {
        self.aliasMap[normalizedAlias] = key;
        [unitAliases addObject:normalizedAlias];
      }
    }
  }
  
  self.reverseAliasMap[key] = unitAliases;
  
  // 注册类别映射
  NSNumber *categoryNum = @(unitInfo.category);
  NSMutableArray<NSString *> *unitsInCategory = self.categoryMap[categoryNum];
  if (!unitsInCategory) {
    unitsInCategory = [NSMutableArray array];
    self.categoryMap[categoryNum] = unitsInCategory;
  }
  [unitsInCategory addObject:key];
}

#pragma mark - Unit Parsing

- (ParsedUnit *)parseUnit:(NSString *)input {
  if (!input || input.length == 0) {
    return [[ParsedUnit alloc] initFailureWithOriginal:input reason:@"Empty input"];
  }
  
  // 规范化输入
  NSString *normalized = [self normalizeInput:input];
  
  // 查找单位
  NSString *unitKey = self.aliasMap[normalized];
  if (!unitKey) {
    return [[ParsedUnit alloc] initFailureWithOriginal:input reason:@"Unit not recognized"];
  }
  
  // 获取单位信息
  UnitInfo *unitInfo = self.unitRegistry[unitKey];
  if (!unitInfo) {
    return [[ParsedUnit alloc] initFailureWithOriginal:input reason:@"Unit info not found"];
  }
  
  return [[ParsedUnit alloc] initWithOriginal:input normalized:unitKey unitInfo:unitInfo];
}

#pragma mark - Category Management

- (NSArray<UnitInfo *> *)unitsInCategory:(UnitCategory)category {
  NSNumber *categoryNum = @(category);
  NSMutableArray<NSString *> *keys = self.categoryMap[categoryNum];
  
  if (!keys || keys.count == 0) {
    return @[];
  }
  
  NSMutableArray<UnitInfo *> *units = [NSMutableArray array];
  for (NSString *key in keys) {
    UnitInfo *info = self.unitRegistry[key];
    if (info) {
      [units addObject:info];
    }
  }
  
  return [units copy];
}

- (BOOL)unit:(NSString *)unitKey belongsToCategory:(UnitCategory)category {
  if (!unitKey || unitKey.length == 0) {
    return NO;
  }
  
  NSString *normalizedKey = [unitKey lowercaseString];
  NSString *resolvedKey = self.aliasMap[normalizedKey];
  
  if (!resolvedKey) {
    return NO;
  }
  
  UnitInfo *info = self.unitRegistry[resolvedKey];
  return info && info.category == category;
}

#pragma mark - Alias Management

- (NSArray<NSString *> *)aliasesForUnit:(NSString *)unitKey {
  if (!unitKey || unitKey.length == 0) {
    return @[];
  }
  
  NSString *normalizedKey = [unitKey lowercaseString];
  NSString *resolvedKey = self.aliasMap[normalizedKey];
  
  if (!resolvedKey) {
    return @[];
  }
  
  NSSet<NSString *> *aliases = self.reverseAliasMap[resolvedKey];
  return aliases ? [[aliases allObjects] sortedArrayUsingSelector:@selector(caseInsensitiveCompare:)] : @[];
}

#pragma mark - Unit Lookup

- (nullable UnitInfo *)unitInfoForKey:(NSString *)key {
  if (!key || key.length == 0) {
    return nil;
  }
  
  NSString *normalizedKey = [key lowercaseString];
  NSString *resolvedKey = self.aliasMap[normalizedKey];
  
  if (!resolvedKey) {
    return nil;
  }
  
  return self.unitRegistry[resolvedKey];
}

#pragma mark - Input Normalization

- (NSString *)normalizeInput:(NSString *)input {
  if (!input) {
    return @"";
  }
  
  // 1. 移除首尾空格
  NSString *trimmed = [input stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
  
  // 2. 转小写
  NSString *lowercased = [trimmed lowercaseString];
  
  // 3. 移除内部空格（用于识别如 "kgf / cm2" 的输入）
  NSString *noSpaces = [lowercased stringByReplacingOccurrencesOfString:@" " withString:@""];
  
  // 4. 标准化特殊字符
  // ² -> 2, ³ -> 3, × -> x, ÷ -> /
  NSString *standardized = noSpaces;
  standardized = [standardized stringByReplacingOccurrencesOfString:@"²" withString:@"2"];
  standardized = [standardized stringByReplacingOccurrencesOfString:@"³" withString:@"3"];
  standardized = [standardized stringByReplacingOccurrencesOfString:@"×" withString:@"x"];
  standardized = [standardized stringByReplacingOccurrencesOfString:@"÷" withString:@"/"];
  standardized = [standardized stringByReplacingOccurrencesOfString:@"·" withString:@"."];
  
  // 5. 处理 H2O -> h2o
  standardized = [standardized stringByReplacingOccurrencesOfString:@"h2o" withString:@"h2o"];
  standardized = [standardized stringByReplacingOccurrencesOfString:@"h₂o" withString:@"h2o"];
  
  return standardized;
}

#pragma mark - Category Names

+ (NSString *)chineseNameForCategory:(UnitCategory)category {
  switch (category) {
    case UnitCategoryUnknown:
      return @"未知";
    case UnitCategoryPressure:
      return @"压力";
    case UnitCategoryLength:
      return @"长度";
    case UnitCategoryArea:
      return @"面积";
    case UnitCategoryVolume:
      return @"体积";
    case UnitCategoryMass:
      return @"质量";
    case UnitCategoryTemperature:
      return @"温度";
    case UnitCategoryMagnitude:
      return @"数量级";
    case UnitCategoryCurrency:
      return @"货币";
    default:
      return @"其他";
  }
}

#pragma mark - Utility Methods

- (NSInteger)totalUnitCount {
  return self.unitRegistry.count;
}

- (void)printRegistryInfo {
  NSLog(@"UnitParser Registry Info:");
  NSLog(@"  Total units: %ld", (long)self.unitRegistry.count);
  NSLog(@"  Total aliases: %ld", (long)self.aliasMap.count);
  
  for (NSNumber *categoryNum in self.categoryMap) {
    UnitCategory category = (UnitCategory)[categoryNum integerValue];
    NSArray *units = self.categoryMap[categoryNum];
    NSLog(@"  Category %ld (%@): %ld units",
          (long)category, [UnitParser chineseNameForCategory:category], (long)units.count);
  }
}

@end
