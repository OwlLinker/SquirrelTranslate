// unit_conversion_priorities.m
// 单位转换优先级管理实现

#import "unit_conversion_priorities.h"
#import <Foundation/Foundation.h>

#pragma mark - UnitConversionPriority Implementation

@implementation UnitConversionPriority

- (instancetype)initWithFrom:(NSString *)fromUnit
                           to:(NSString *)toUnit
                     priority:(NSInteger)priority
                     category:(NSString *)category {
  self = [super init];
  if (self) {
    _fromUnit = [fromUnit lowercaseString];
    _toUnit = [toUnit lowercaseString];
    _priority = priority;
    _category = category;
  }
  return self;
}

- (NSString *)description {
  return [NSString stringWithFormat:@"<Priority: %@ → %@ (%ld, %@)>",
          self.fromUnit, self.toUnit, (long)self.priority, self.category];
}

- (id)copyWithZone:(NSZone *)zone {
  return [[UnitConversionPriority allocWithZone:zone] initWithFrom:self.fromUnit
                                                                 to:self.toUnit
                                                           priority:self.priority
                                                           category:self.category];
}

- (BOOL)isEqual:(id)object {
  if (![object isKindOfClass:[UnitConversionPriority class]]) {
    return NO;
  }
  UnitConversionPriority *other = (UnitConversionPriority *)object;
  return [self.fromUnit isEqualToString:other.fromUnit] &&
         [self.toUnit isEqualToString:other.toUnit];
}

- (NSUInteger)hash {
  return [self.fromUnit hash] ^ [self.toUnit hash];
}

@end

#pragma mark - UnitConversionPriorityManager Implementation

@interface UnitConversionPriorityManager ()
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSMutableArray<UnitConversionPriority *> *> *categoryMap;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSMutableDictionary<NSString *, NSMutableDictionary *> *> *priorityLookup;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSNumber *> *dynamicPriorities; // 动态优先级调整
@end

@implementation UnitConversionPriorityManager

#pragma mark - Singleton

+ (instancetype)sharedManager {
  static UnitConversionPriorityManager *sharedInstance = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    sharedInstance = [[UnitConversionPriorityManager alloc] init];
    [sharedInstance registerDefaultPriorities];
  });
  return sharedInstance;
}

- (instancetype)init {
  self = [super init];
  if (self) {
    _categoryMap = [NSMutableDictionary dictionary];
    _priorityLookup = [NSMutableDictionary dictionary];
    _dynamicPriorities = [NSMutableDictionary dictionary];
  }
  return self;
}

#pragma mark - Priority Registration

- (void)registerPriority:(UnitConversionPriority *)priority {
  if (!priority || !priority.category) {
    return;
  }
  
  // 获取或创建该类别的优先级数组
  NSMutableArray<UnitConversionPriority *> *categoryPriorities = self.categoryMap[priority.category];
  if (!categoryPriorities) {
    categoryPriorities = [NSMutableArray array];
    self.categoryMap[priority.category] = categoryPriorities;
  }
  
  // 检查是否已存在相同的转换对
  NSUInteger index = [categoryPriorities indexOfObject:priority];
  if (index != NSNotFound) {
    [categoryPriorities replaceObjectAtIndex:index withObject:priority];
  } else {
    [categoryPriorities addObject:priority];
  }
  
  // 更新快速查询表
  [self updateLookupTable:priority];
}

- (void)updateLookupTable:(UnitConversionPriority *)priority {
  NSString *fromKey = priority.fromUnit;
  NSString *toKey = priority.toUnit;
  
  if (!self.priorityLookup[fromKey]) {
    self.priorityLookup[fromKey] = [NSMutableDictionary dictionary];
  }
  
  NSMutableDictionary *toUnitMap = self.priorityLookup[fromKey];
  toUnitMap[toKey] = priority;
}

#pragma mark - Priority Queries

- (NSInteger)priorityFromUnit:(NSString *)fromUnit toUnit:(NSString *)toUnit {
  if (!fromUnit || !toUnit) {
    return 0;
  }
  
  NSString *fromKey = [fromUnit lowercaseString];
  NSString *toKey = [toUnit lowercaseString];
  
  NSDictionary *toUnitMap = self.priorityLookup[fromKey];
  UnitConversionPriority *priority = toUnitMap[toKey];
  if (!priority) {
    return 0;
  }
  
  // 加上动态调整
  NSString *pairKey = [NSString stringWithFormat:@"%@->%@", fromKey, toKey];
  NSNumber *dynamicBoost = self.dynamicPriorities[pairKey];
  
  return priority.priority + (dynamicBoost ? [dynamicBoost integerValue] : 0);
}

- (NSArray<UnitConversionPriority *> *)prioritiesForCategory:(NSString *)category {
  NSMutableArray<UnitConversionPriority *> *priorities = self.categoryMap[category];
  if (!priorities) {
    return @[];
  }
  
  // 按优先级排序（优先级高的在前）
  return [priorities sortedArrayUsingComparator:^NSComparisonResult(UnitConversionPriority *p1, UnitConversionPriority *p2) {
    // 加上动态调整
    NSString *pair1 = [NSString stringWithFormat:@"%@->%@", p1.fromUnit, p1.toUnit];
    NSString *pair2 = [NSString stringWithFormat:@"%@->%@", p2.fromUnit, p2.toUnit];
    
    NSNumber *boost1 = self.dynamicPriorities[pair1];
    NSNumber *boost2 = self.dynamicPriorities[pair2];
    
    NSInteger adjustedPriority1 = p1.priority + (boost1 ? [boost1 integerValue] : 0);
    NSInteger adjustedPriority2 = p2.priority + (boost2 ? [boost2 integerValue] : 0);
    
    // 高优先级在前
    if (adjustedPriority1 > adjustedPriority2) {
      return NSOrderedAscending;
    } else if (adjustedPriority1 < adjustedPriority2) {
      return NSOrderedDescending;
    }
    return NSOrderedSame;
  }];
}

- (NSArray<UnitConversionPriority *> *)topPrioritiesForCategory:(NSString *)category limit:(NSInteger)count {
  NSArray<UnitConversionPriority *> *sorted = [self prioritiesForCategory:category];
  
  if (sorted.count <= count) {
    return sorted;
  }
  
  return [sorted subarrayWithRange:NSMakeRange(0, count)];
}

#pragma mark - Category Management

- (NSArray<NSString *> *)allCategories {
  return [[self.categoryMap allKeys] sortedArrayUsingSelector:@selector(caseInsensitiveCompare:)];
}

- (NSInteger)countForCategory:(NSString *)category {
  NSArray<UnitConversionPriority *> *priorities = self.categoryMap[category];
  return priorities ? priorities.count : 0;
}

#pragma mark - Dynamic Priority Management

- (void)boostPriority:(NSString *)fromUnit toUnit:(NSString *)toUnit byIncrement:(NSInteger)increment {
  if (!fromUnit || !toUnit || increment <= 0) {
    return;
  }
  
  NSString *fromKey = [fromUnit lowercaseString];
  NSString *toKey = [toUnit lowercaseString];
  NSString *pairKey = [NSString stringWithFormat:@"%@->%@", fromKey, toKey];
  
  NSNumber *currentBoost = self.dynamicPriorities[pairKey];
  NSInteger newBoost = (currentBoost ? [currentBoost integerValue] : 0) + increment;
  self.dynamicPriorities[pairKey] = @(newBoost);
}

#pragma mark - Reset

- (void)resetToDefaults {
  [self.categoryMap removeAllObjects];
  [self.priorityLookup removeAllObjects];
  [self.dynamicPriorities removeAllObjects];
  [self registerDefaultPriorities];
}

#pragma mark - Default Priorities

- (void)registerDefaultPriorities {
  // 压力单位转换优先级
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"pa" 
                                                                  to:@"kpa" 
                                                            priority:100 
                                                            category:@"pressure"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"kpa" 
                                                                  to:@"mpa" 
                                                            priority:95 
                                                            category:@"pressure"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"pa" 
                                                                  to:@"mmhg" 
                                                            priority:90 
                                                            category:@"pressure"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"kpa" 
                                                                  to:@"kgf/cm2" 
                                                            priority:85 
                                                            category:@"pressure"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"pa" 
                                                                  to:@"mh2o" 
                                                            priority:80 
                                                            category:@"pressure"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"mpa" 
                                                                  to:@"pa" 
                                                            priority:75 
                                                            category:@"pressure"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"mmhg" 
                                                                  to:@"kpa" 
                                                            priority:70 
                                                            category:@"pressure"]];
  
  // 面积单位转换优先级
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"m2" 
                                                                  to:@"km2" 
                                                            priority:100 
                                                            category:@"area"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"m2" 
                                                                  to:@"cm2" 
                                                            priority:95 
                                                            category:@"area"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"km2" 
                                                                  to:@"m2" 
                                                            priority:90 
                                                            category:@"area"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"m2" 
                                                                  to:@"hectare" 
                                                            priority:85 
                                                            category:@"area"]];
  
  // 体积单位转换优先级
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"m3" 
                                                                  to:@"l" 
                                                            priority:100 
                                                            category:@"volume"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"l" 
                                                                  to:@"ml" 
                                                            priority:95 
                                                            category:@"volume"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"m3" 
                                                                  to:@"cm3" 
                                                            priority:90 
                                                            category:@"volume"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"km3" 
                                                                  to:@"m3" 
                                                            priority:85 
                                                            category:@"volume"]];
  
  // 质量单位转换优先级
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"kg" 
                                                                  to:@"g" 
                                                            priority:100 
                                                            category:@"mass"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"kg" 
                                                                  to:@"t" 
                                                            priority:95 
                                                            category:@"mass"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"g" 
                                                                  to:@"mg" 
                                                            priority:90 
                                                            category:@"mass"]];
  [self registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"kg" 
                                                                  to:@"lb" 
                                                            priority:85 
                                                            category:@"mass"]];
}

#pragma mark - Query All

- (NSArray<UnitConversionPriority *> *)allPriorities {
  NSMutableArray<UnitConversionPriority *> *all = [NSMutableArray array];
  for (NSArray<UnitConversionPriority *> *categoryPriorities in [self.categoryMap allValues]) {
    [all addObjectsFromArray:categoryPriorities];
  }
  return [all copy];
}

#pragma mark - Debug

- (NSString *)description {
  NSMutableString *desc = [NSMutableString stringWithFormat:@"<UnitConversionPriorityManager>\n"];
  
  for (NSString *category in [self allCategories]) {
    NSArray<UnitConversionPriority *> *priorities = [self prioritiesForCategory:category];
    [desc appendFormat:@"  %@: %ld conversions\n", category, (long)priorities.count];
    for (UnitConversionPriority *p in [priorities subarrayWithRange:NSMakeRange(0, MIN(5, priorities.count))]) {
      NSInteger adjustedPriority = [self priorityFromUnit:p.fromUnit toUnit:p.toUnit];
      [desc appendFormat:@"    %@ → %@ (priority: %ld)\n", p.fromUnit, p.toUnit, (long)adjustedPriority];
    }
  }
  
  return desc;
}

@end
