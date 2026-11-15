// unit_conversion_priorities_test.m
// 单位转换优先级管理测试

#import <Foundation/Foundation.h>
#import "unit_conversion_priorities.h"

#pragma mark - Test Framework

#define TEST_ASSERT(condition, format, ...) \
  if (!(condition)) { \
    printf("❌ FAILED: " format "\n", ##__VA_ARGS__); \
    return NO; \
  }

#define TEST_CASE(name) \
  printf("\n🧪 Testing: %s\n", name); \
  BOOL test_result = YES

#define TEST_DONE \
  if (test_result) { \
    printf("✅ PASSED\n"); \
  } \
  return test_result

typedef BOOL (^TestBlock)(void);

#pragma mark - Tests

BOOL TestPriorityRegistration(void) {
  TEST_CASE("Priority Registration");
  
  UnitConversionPriorityManager *manager = [[UnitConversionPriorityManager alloc] init];
  
  UnitConversionPriority *priority = [[UnitConversionPriority alloc] initWithFrom:@"pa" 
                                                                               to:@"kpa" 
                                                                         priority:100 
                                                                         category:@"pressure"];
  [manager registerPriority:priority];
  
  // 验证注册
  NSArray<UnitConversionPriority *> *pressurePriorities = [manager prioritiesForCategory:@"pressure"];
  TEST_ASSERT(pressurePriorities.count > 0, "Should find registered priority");
  
  TEST_DONE;
}

BOOL TestPriorityLookup(void) {
  TEST_CASE("Priority Lookup");
  
  UnitConversionPriorityManager *manager = [[UnitConversionPriorityManager alloc] init];
  
  UnitConversionPriority *priority = [[UnitConversionPriority alloc] initWithFrom:@"pa" 
                                                                               to:@"kpa" 
                                                                         priority:100 
                                                                         category:@"pressure"];
  [manager registerPriority:priority];
  
  // 查询优先级
  NSInteger p1 = [manager priorityFromUnit:@"pa" toUnit:@"kpa"];
  TEST_ASSERT(p1 == 100, "Should find correct priority");
  
  NSInteger p2 = [manager priorityFromUnit:@"pa" toUnit:@"unknown"];
  TEST_ASSERT(p2 == 0, "Should return 0 for unknown conversion");
  
  TEST_DONE;
}

BOOL TestDefaultPriorities(void) {
  TEST_CASE("Default Priorities");
  
  UnitConversionPriorityManager *manager = [UnitConversionPriorityManager sharedManager];
  
  // 验证压力类别
  NSArray<NSString *> *categories = [manager allCategories];
  TEST_ASSERT([categories containsObject:@"pressure"], "Should have pressure category");
  TEST_ASSERT([categories containsObject:@"area"], "Should have area category");
  TEST_ASSERT([categories containsObject:@"volume"], "Should have volume category");
  
  // 验证压力转换
  NSInteger priorityPA_kPA = [manager priorityFromUnit:@"pa" toUnit:@"kpa"];
  TEST_ASSERT(priorityPA_kPA == 100, "pa->kpa should have highest priority");
  
  NSInteger priorityKPA_MPA = [manager priorityFromUnit:@"kpa" toUnit:@"mpa"];
  TEST_ASSERT(priorityKPA_MPA == 95, "kpa->mpa should have priority 95");
  
  TEST_DONE;
}

BOOL TestPrioritySorting(void) {
  TEST_CASE("Priority Sorting");
  
  UnitConversionPriorityManager *manager = [[UnitConversionPriorityManager alloc] init];
  
  // 注册多个优先级
  [manager registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"a" to:@"b" priority:50 category:@"test"]];
  [manager registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"c" to:@"d" priority:100 category:@"test"]];
  [manager registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"e" to:@"f" priority:75 category:@"test"]];
  
  NSArray<UnitConversionPriority *> *sorted = [manager prioritiesForCategory:@"test"];
  
  // 验证排序
  TEST_ASSERT(sorted.count == 3, "Should have 3 priorities");
  TEST_ASSERT([sorted[0].fromUnit isEqualToString:@"c"], "Highest priority (100) should be first");
  TEST_ASSERT([sorted[1].fromUnit isEqualToString:@"e"], "Medium priority (75) should be second");
  TEST_ASSERT([sorted[2].fromUnit isEqualToString:@"a"], "Lowest priority (50) should be last");
  
  TEST_DONE;
}

BOOL TestTopPriorities(void) {
  TEST_CASE("Top Priorities");
  
  UnitConversionPriorityManager *manager = [[UnitConversionPriorityManager alloc] init];
  
  // 注册 5 个优先级
  for (int i = 0; i < 5; i++) {
    NSString *from = [NSString stringWithFormat:@"from%d", i];
    NSString *to = [NSString stringWithFormat:@"to%d", i];
    NSInteger priority = 100 - (i * 10);
    [manager registerPriority:[[UnitConversionPriority alloc] initWithFrom:from to:to priority:priority category:@"test"]];
  }
  
  // 获取前 3 个
  NSArray<UnitConversionPriority *> *top = [manager topPrioritiesForCategory:@"test" limit:3];
  TEST_ASSERT(top.count == 3, "Should return exactly 3 top priorities");
  TEST_ASSERT(top[0].priority == 100, "First should have priority 100");
  TEST_ASSERT(top[1].priority == 90, "Second should have priority 90");
  TEST_ASSERT(top[2].priority == 80, "Third should have priority 80");
  
  TEST_DONE;
}

BOOL TestDynamicPriorityBoost(void) {
  TEST_CASE("Dynamic Priority Boost");
  
  UnitConversionPriorityManager *manager = [[UnitConversionPriorityManager alloc] init];
  
  [manager registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"a" to:@"b" priority:50 category:@"test"]];
  [manager registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"c" to:@"d" priority:100 category:@"test"]];
  
  // 初始优先级
  NSInteger p1 = [manager priorityFromUnit:@"a" toUnit:@"b"];
  TEST_ASSERT(p1 == 50, "Initial priority should be 50");
  
  // 增加优先级
  [manager boostPriority:@"a" toUnit:@"b" byIncrement:30];
  NSInteger p2 = [manager priorityFromUnit:@"a" toUnit:@"b"];
  TEST_ASSERT(p2 == 80, "Boosted priority should be 80 (50+30)");
  
  // 再次增加
  [manager boostPriority:@"a" toUnit:@"b" byIncrement:20];
  NSInteger p3 = [manager priorityFromUnit:@"a" toUnit:@"b"];
  TEST_ASSERT(p3 == 100, "Further boosted priority should be 100 (50+30+20)");
  
  // 验证排序
  NSArray<UnitConversionPriority *> *sorted = [manager prioritiesForCategory:@"test"];
  TEST_ASSERT([sorted[0].fromUnit isEqualToString:@"a"], "Boosted priority should be first now");
  TEST_ASSERT([sorted[1].fromUnit isEqualToString:@"c"], "Previously first should be second");
  
  TEST_DONE;
}

BOOL TestCategoryManagement(void) {
  TEST_CASE("Category Management");
  
  UnitConversionPriorityManager *manager = [[UnitConversionPriorityManager alloc] init];
  
  [manager registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"a" to:@"b" priority:50 category:@"cat1"]];
  [manager registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"c" to:@"d" priority:100 category:@"cat2"]];
  [manager registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"e" to:@"f" priority:75 category:@"cat1"]];
  
  // 获取所有类别
  NSArray<NSString *> *categories = [manager allCategories];
  TEST_ASSERT(categories.count == 2, "Should have 2 categories");
  TEST_ASSERT([categories containsObject:@"cat1"], "Should contain cat1");
  TEST_ASSERT([categories containsObject:@"cat2"], "Should contain cat2");
  
  // 统计每个类别的数量
  NSInteger count1 = [manager countForCategory:@"cat1"];
  NSInteger count2 = [manager countForCategory:@"cat2"];
  TEST_ASSERT(count1 == 2, "cat1 should have 2 conversions");
  TEST_ASSERT(count2 == 1, "cat2 should have 1 conversion");
  
  TEST_DONE;
}

BOOL TestResetToDefaults(void) {
  TEST_CASE("Reset to Defaults");
  
  UnitConversionPriorityManager *manager = [[UnitConversionPriorityManager alloc] init];
  
  // 添加自定义优先级并提升
  [manager registerPriority:[[UnitConversionPriority alloc] initWithFrom:@"custom" to:@"unit" priority:1000 category:@"custom"]];
  [manager boostPriority:@"custom" toUnit:@"unit" byIncrement:500];
  
  // 重置
  [manager resetToDefaults];
  
  // 验证重置
  NSInteger customPriority = [manager priorityFromUnit:@"custom" toUnit:@"unit"];
  TEST_ASSERT(customPriority == 0, "Custom priority should be removed after reset");
  
  NSInteger pressurePriority = [manager priorityFromUnit:@"pa" toUnit:@"kpa"];
  TEST_ASSERT(pressurePriority > 0, "Default priorities should be restored");
  
  TEST_DONE;
}

BOOL TestPriorityEquality(void) {
  TEST_CASE("Priority Equality");
  
  UnitConversionPriority *p1 = [[UnitConversionPriority alloc] initWithFrom:@"a" to:@"b" priority:50 category:@"test"];
  UnitConversionPriority *p2 = [[UnitConversionPriority alloc] initWithFrom:@"a" to:@"b" priority:100 category:@"other"];
  UnitConversionPriority *p3 = [[UnitConversionPriority alloc] initWithFrom:@"a" to:@"c" priority:50 category:@"test"];
  
  // 相同的转换对应该相等（优先级和类别不影响相等性）
  TEST_ASSERT([p1 isEqual:p2], "Same conversion pair should be equal");
  
  // 不同的转换对应该不相等
  TEST_ASSERT(![p1 isEqual:p3], "Different conversion pairs should not be equal");
  
  TEST_DONE;
}

BOOL TestPriorityCopy(void) {
  TEST_CASE("Priority Copy");
  
  UnitConversionPriority *original = [[UnitConversionPriority alloc] initWithFrom:@"pa" to:@"kpa" priority:100 category:@"pressure"];
  UnitConversionPriority *copy = [original copy];
  
  TEST_ASSERT([copy.fromUnit isEqualToString:original.fromUnit], "Copied from unit should match");
  TEST_ASSERT([copy.toUnit isEqualToString:original.toUnit], "Copied to unit should match");
  TEST_ASSERT(copy.priority == original.priority, "Copied priority should match");
  TEST_ASSERT([copy.category isEqualToString:original.category], "Copied category should match");
  
  TEST_DONE;
}

BOOL TestAllPriorities(void) {
  TEST_CASE("All Priorities");
  
  UnitConversionPriorityManager *manager = [[UnitConversionPriorityManager alloc] init];
  [manager resetToDefaults];
  
  NSArray<UnitConversionPriority *> *all = [manager allPriorities];
  TEST_ASSERT(all.count > 0, "Should have some default priorities");
  
  // 验证所有优先级都有有效的属性
  for (UnitConversionPriority *p in all) {
    TEST_ASSERT(p.fromUnit.length > 0, "From unit should not be empty");
    TEST_ASSERT(p.toUnit.length > 0, "To unit should not be empty");
    TEST_ASSERT(p.category.length > 0, "Category should not be empty");
  }
  
  TEST_DONE;
}

#pragma mark - Main Test Runner

int main(int argc, const char * argv[]) {
  @autoreleasepool {
    NSArray<TestBlock> *tests = @[
      ^{ return TestPriorityRegistration(); },
      ^{ return TestPriorityLookup(); },
      ^{ return TestDefaultPriorities(); },
      ^{ return TestPrioritySorting(); },
      ^{ return TestTopPriorities(); },
      ^{ return TestDynamicPriorityBoost(); },
      ^{ return TestCategoryManagement(); },
      ^{ return TestResetToDefaults(); },
      ^{ return TestPriorityEquality(); },
      ^{ return TestPriorityCopy(); },
      ^{ return TestAllPriorities(); },
    ];
    
    printf("\n========================================\n");
    printf("Unit Conversion Priorities Tests\n");
    printf("========================================\n");
    
    NSInteger passCount = 0;
    NSInteger totalCount = tests.count;
    
    for (TestBlock test in tests) {
      if (test()) {
        passCount++;
      }
    }
    
    printf("\n========================================\n");
    printf("Results: %ld/%ld tests passed\n", (long)passCount, (long)totalCount);
    printf("========================================\n\n");
    
    return (passCount == totalCount) ? 0 : 1;
  }
}
