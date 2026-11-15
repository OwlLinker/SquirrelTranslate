// unit_conversion_preferences.m
// 单位转换配置持久化实现

#import "unit_conversion_preferences.h"
#import <Foundation/Foundation.h>

// 配置键常量
static NSString * const kPreferenceDomain = @"com.squirrel.unit.conversion";
static NSString * const kFloorHeightKey = @"floorHeight";
static NSString * const kFireCategoryKey = @"fireCategory";
static NSString * const kFirePressurePrefix = @"firePressure";
static NSString * const kPreferredUnitPrefix = @"preferredUnit";
static NSString * const kConversionHistoryKey = @"conversionHistory";

// 默认值
static const double kDefaultFloorHeight = 3.0;
static const double kFloorHeightMin = 2.0;
static const double kFloorHeightMax = 12.0;
static const double kDefaultFirePressure1 = 0.15;  // MPa
static const double kDefaultFirePressure2 = 0.07;  // MPa
static const double kDefaultFirePressure3 = 0.01;  // MPa
static const NSInteger kMaxConversionHistoryCount = 10;

#pragma mark - UnitConversionPreferences Implementation

@interface UnitConversionPreferences ()
@property (nonatomic, strong) NSMutableDictionary *cache;
@property (nonatomic, strong) NSMutableArray<NSString *> *conversionHistory;
@end

@implementation UnitConversionPreferences

#pragma mark - Singleton

+ (instancetype)sharedPreferences {
  static UnitConversionPreferences *sharedInstance = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    sharedInstance = [[UnitConversionPreferences alloc] init];
    [sharedInstance loadFromDefaults];
  });
  return sharedInstance;
}

- (instancetype)init {
  self = [super init];
  if (self) {
    _cache = [NSMutableDictionary dictionary];
    _conversionHistory = [NSMutableArray array];
  }
  return self;
}

#pragma mark - Load/Save Methods

- (void)loadFromDefaults {
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  NSString *suite = kPreferenceDomain;
  
  // 加载层高设置
  NSNumber *floorHeight = [defaults objectForKey:[NSString stringWithFormat:@"%@.%@", suite, kFloorHeightKey]];
  if (floorHeight) {
    self.cache[kFloorHeightKey] = floorHeight;
  } else {
    self.cache[kFloorHeightKey] = @(kDefaultFloorHeight);
  }
  
  // 加载消防类别设置
  NSNumber *fireCategory = [defaults objectForKey:[NSString stringWithFormat:@"%@.%@", suite, kFireCategoryKey]];
  if (fireCategory) {
    self.cache[kFireCategoryKey] = fireCategory;
  } else {
    self.cache[kFireCategoryKey] = @(FirePressureCategoryOther);
  }
  
  // 加载消防压力设置
  for (NSInteger category = 1; category <= 3; category++) {
    NSString *key = [NSString stringWithFormat:@"%@.%@%ld", suite, kFirePressurePrefix, (long)category];
    NSNumber *pressure = [defaults objectForKey:key];
    
    double defaultValue = [self defaultFirePressureForCategory:category];
    if (pressure) {
      self.cache[[NSString stringWithFormat:@"%@%ld", kFirePressurePrefix, (long)category]] = pressure;
    } else {
      self.cache[[NSString stringWithFormat:@"%@%ld", kFirePressurePrefix, (long)category]] = @(defaultValue);
    }
  }
  
  // 加载转换历史
  NSArray *history = [defaults objectForKey:[NSString stringWithFormat:@"%@.%@", suite, kConversionHistoryKey]];
  if (history) {
    [self.conversionHistory addObjectsFromArray:history];
  }
}

- (void)synchronize {
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  NSString *suite = kPreferenceDomain;
  
  // 保存层高设置
  [defaults setObject:self.cache[kFloorHeightKey] 
               forKey:[NSString stringWithFormat:@"%@.%@", suite, kFloorHeightKey]];
  
  // 保存消防类别设置
  [defaults setObject:self.cache[kFireCategoryKey] 
               forKey:[NSString stringWithFormat:@"%@.%@", suite, kFireCategoryKey]];
  
  // 保存消防压力设置
  for (NSInteger category = 1; category <= 3; category++) {
    NSString *cacheKey = [NSString stringWithFormat:@"%@%ld", kFirePressurePrefix, (long)category];
    NSString *defaultsKey = [NSString stringWithFormat:@"%@.%@%ld", suite, kFirePressurePrefix, (long)category];
    [defaults setObject:self.cache[cacheKey] forKey:defaultsKey];
  }
  
  // 保存转换历史
  [defaults setObject:[self.conversionHistory copy]
               forKey:[NSString stringWithFormat:@"%@.%@", suite, kConversionHistoryKey]];
  
  // 同步到磁盘
  [defaults synchronize];
}

#pragma mark - Floor Height Settings

- (double)floorHeightInMeters {
  NSNumber *height = self.cache[kFloorHeightKey];
  return height ? [height doubleValue] : kDefaultFloorHeight;
}

- (void)setFloorHeight:(double)height {
  if ([UnitConversionPreferences isValidFloorHeight:height]) {
    self.cache[kFloorHeightKey] = @(height);
  }
}

#pragma mark - Fire Pressure Settings

- (FirePressureCategory)firePressureCategory {
  NSNumber *category = self.cache[kFireCategoryKey];
  return category ? (FirePressureCategory)[category integerValue] : FirePressureCategoryOther;
}

- (void)setFirePressureCategory:(FirePressureCategory)category {
  self.cache[kFireCategoryKey] = @(category);
}

- (double)fireStaticPressureMPaForCategory:(FirePressureCategory)category {
  NSString *key = [NSString stringWithFormat:@"%@%ld", kFirePressurePrefix, (long)category];
  NSNumber *pressure = self.cache[key];
  
  if (!pressure) {
    double defaultValue = [self defaultFirePressureForCategory:category];
    pressure = @(defaultValue);
    self.cache[key] = pressure;
  }
  
  return [pressure doubleValue];
}

- (void)setFireStaticPressure:(double)pressureMpa forCategory:(FirePressureCategory)category {
  if ([UnitConversionPreferences isValidFirePressure:pressureMpa]) {
    NSString *key = [NSString stringWithFormat:@"%@%ld", kFirePressurePrefix, (long)category];
    self.cache[key] = @(pressureMpa);
  }
}

- (double)defaultFirePressureForCategory:(NSInteger)category {
  switch (category) {
    case FirePressureCategoryClass1:
      return kDefaultFirePressure1;  // 0.15 MPa
    case FirePressureCategoryClass2:
      return kDefaultFirePressure2;  // 0.07 MPa
    case FirePressureCategoryOther:
    default:
      return kDefaultFirePressure3;  // 0.01 MPa
  }
}

+ (NSString *)chineseNameForFireCategory:(FirePressureCategory)category {
  switch (category) {
    case FirePressureCategoryClass1:
      return @"一类高层公共建筑";
    case FirePressureCategoryClass2:
      return @"二类高层公共建筑及多层公共建筑";
    case FirePressureCategoryOther:
    default:
      return @"其他建筑";
  }
}

#pragma mark - Preferred Units

- (nullable NSString *)preferredUnitForCategory:(NSString *)category {
  if (!category || category.length == 0) {
    return nil;
  }
  
  NSString *key = [NSString stringWithFormat:@"%@.%@", kPreferredUnitPrefix, category];
  return self.cache[key];
}

- (void)setPreferredUnit:(NSString *)unitKey forCategory:(NSString *)category {
  if (!category || category.length == 0 || !unitKey || unitKey.length == 0) {
    return;
  }
  
  NSString *key = [NSString stringWithFormat:@"%@.%@", kPreferredUnitPrefix, category];
  self.cache[key] = unitKey;
}

#pragma mark - Conversion History

- (NSArray<NSString *> *)recentConversionPairs {
  return [self.conversionHistory copy];
}

- (void)recordConversion:(NSString *)fromUnit toUnit:(NSString *)toUnit {
  if (!fromUnit || !toUnit || fromUnit.length == 0 || toUnit.length == 0) {
    return;
  }
  
  NSString *pair = [NSString stringWithFormat:@"%@->%@", fromUnit, toUnit];
  
  // 移除相同的对（如果已存在）
  [self.conversionHistory removeObject:pair];
  
  // 添加到开头
  [self.conversionHistory insertObject:pair atIndex:0];
  
  // 限制历史记录数量
  if (self.conversionHistory.count > kMaxConversionHistoryCount) {
    [self.conversionHistory removeLastObject];
  }
}

- (void)clearConversionHistory {
  [self.conversionHistory removeAllObjects];
}

#pragma mark - Reset and Utilities

- (void)resetToDefaults {
  [self.cache removeAllObjects];
  [self.conversionHistory removeAllObjects];
  
  // 重新加载默认值
  self.cache[kFloorHeightKey] = @(kDefaultFloorHeight);
  self.cache[kFireCategoryKey] = @(FirePressureCategoryOther);
  
  for (NSInteger category = 1; category <= 3; category++) {
    NSString *key = [NSString stringWithFormat:@"%@%ld", kFirePressurePrefix, (long)category];
    double defaultValue = [self defaultFirePressureForCategory:category];
    self.cache[key] = @(defaultValue);
  }
  
  [self synchronize];
}

+ (BOOL)isValidFloorHeight:(double)height {
  return height >= kFloorHeightMin && height <= kFloorHeightMax;
}

+ (BOOL)isValidFirePressure:(double)pressure {
  // 消防压力应为正数，一般在 0.01-0.2 MPa 范围内
  return pressure > 0 && pressure <= 0.5;
}

- (NSDictionary<NSNumber *, NSString *> *)allFireCategorySettings {
  NSMutableDictionary *settings = [NSMutableDictionary dictionary];
  
  for (NSInteger category = 1; category <= 3; category++) {
    NSNumber *categoryNum = @(category);
    NSString *name = [UnitConversionPreferences chineseNameForFireCategory:category];
    settings[categoryNum] = name;
  }
  
  return [settings copy];
}

#pragma mark - Debug

- (NSString *)description {
  NSMutableString *desc = [NSMutableString stringWithFormat:
                           @"<UnitConversionPreferences>\n"
                           @"  Floor Height: %.1f m\n"
                           @"  Fire Category: %@\n"
                           @"  Fire Pressures:\n",
                           [self floorHeightInMeters],
                           [UnitConversionPreferences chineseNameForFireCategory:[self firePressureCategory]]];
  
  for (NSInteger category = 1; category <= 3; category++) {
    double pressure = [self fireStaticPressureMPaForCategory:category];
    [desc appendFormat:@"    Category %ld: %.2f MPa\n", (long)category, pressure];
  }
  
  [desc appendFormat:@"  Recent Conversions: %ld\n", (long)self.conversionHistory.count];
  for (NSString *pair in self.conversionHistory) {
    [desc appendFormat:@"    - %@\n", pair];
  }
  
  return desc;
}

@end
