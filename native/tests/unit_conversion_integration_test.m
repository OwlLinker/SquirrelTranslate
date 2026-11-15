// unit_conversion_integration_test.m
// 单位转换系统集成测试
// 测试 P0/P1/P2 各模块之间的协作

#import <Foundation/Foundation.h>
#import "unit_parser.h"
#import "unit_conversion_definitions.h"
#import "unit_conversion_preferences.h"
#import "unit_conversion_priorities.h"
#import "unit_conversion_i18n.h"
#import "unit_conversion_formatter.h"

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

#pragma mark - Integration Tests

BOOL TestUnitParserWithDefinitions(void) {
  TEST_CASE("UnitParser with Definitions");
  
  UnitParser *parser = [[UnitParser alloc] init];
  RegisterAllUnitDefinitions(parser);
  
  // 验证所有单位都已注册
  TEST_ASSERT([parser unitInfoForKey:@"pa"] != nil, "Pa should be registered");
  TEST_ASSERT([parser unitInfoForKey:@"m2"] != nil, "m² should be registered");
  TEST_ASSERT([parser unitInfoForKey:@"kg"] != nil, "kg should be registered");
  
  // 验证别名工作
  ParsedUnit *result = [parser parseUnit:@"千帕"];
  TEST_ASSERT(result.isValid, "Chinese alias should work");
  TEST_ASSERT([result.normalizedUnit isEqualToString:@"kpa"], "Should resolve to kpa");
  
  TEST_DONE;
}

BOOL TestPrioritiesWithParser(void) {
  TEST_CASE("Priorities with UnitParser");
  
  UnitParser *parser = [[UnitParser alloc] init];
  RegisterAllUnitDefinitions(parser);
  
  UnitConversionPriorityManager *priorities = [[UnitConversionPriorityManager alloc] init];
  [priorities resetToDefaults];
  
  // 获取压力类别的优先级
  NSArray<UnitConversionPriority *> *pressurePriorities = [priorities prioritiesForCategory:@"pressure"];
  TEST_ASSERT(pressurePriorities.count > 0, "Should have pressure priorities");
  
  // 验证排序
  UnitConversionPriority *first = pressurePriorities[0];
  TEST_ASSERT(first.priority == 100, "Highest priority should be 100");
  
  // 验证所有单位都已注册
  for (UnitConversionPriority *p in pressurePriorities) {
    UnitInfo *fromUnit = [parser unitInfoForKey:p.fromUnit];
    UnitInfo *toUnit = [parser unitInfoForKey:p.toUnit];
    TEST_ASSERT(fromUnit != nil && toUnit != nil, "Both units should exist in parser");
  }
  
  TEST_DONE;
}

BOOL TestPreferencesWithI18n(void) {
  TEST_CASE("Preferences with I18n");
  
  UnitConversionPreferences *prefs = [[UnitConversionPreferences alloc] init];
  UnitConversionI18n *i18n = [[UnitConversionI18n alloc] init];
  
  // 测试不同语言下的偏好设置
  [i18n setLanguage:UILanguageSimplifiedChinese];
  [prefs setPreferredUnit:@"kpa" forCategory:@"pressure"];
  NSString *prefUnit = [prefs preferredUnitForCategory:@"pressure"];
  TEST_ASSERT([prefUnit isEqualToString:@"kpa"], "Should store preferred unit");
  
  // 切换语言后偏好仍然保存
  [i18n setLanguage:UILanguageEnglish];
  NSString *prefUnitEn = [prefs preferredUnitForCategory:@"pressure"];
  TEST_ASSERT([prefUnitEn isEqualToString:@"kpa"], "Preference should persist across language change");
  
  TEST_DONE;
}

BOOL TestFormatterWithI18n(void) {
  TEST_CASE("Formatter with I18n");
  
  UnitConversionFormatter *formatter = [[UnitConversionFormatter alloc] init];
  UnitConversionI18n *i18n = [[UnitConversionI18n alloc] init];
  
  // 测试中文格式化
  [i18n setLanguage:UILanguageSimplifiedChinese];
  ConversionResultRow *rowZh = [formatter formatResult:100 
                                            fromUnit:@"pa" 
                                              toValue:0.1 
                                              toUnit:@"kpa"
                                                info:nil];
  NSString *displayZh = [rowZh displayText];
  printf("  Chinese: %s\n", displayZh.UTF8String);
  TEST_ASSERT([displayZh containsString:@"帕"] || [displayZh containsString:@"Pa"], 
             "Display should show Chinese or English unit");
  
  // 测试英文格式化
  [i18n setLanguage:UILanguageEnglish];
  ConversionResultRow *rowEn = [formatter formatResult:100 
                                            fromUnit:@"pa" 
                                              toValue:0.1 
                                              toUnit:@"kpa"
                                                info:nil];
  NSString *displayEn = [rowEn displayText];
  printf("  English: %s\n", displayEn.UTF8String);
  TEST_ASSERT([displayEn containsString:@"Pa"] || [displayEn containsString:@"100"], 
             "Display should contain value or unit");
  
  TEST_DONE;
}

BOOL TestCompleteWorkflow(void) {
  TEST_CASE("Complete Workflow");
  
  // 1. 初始化所有系统
  UnitParser *parser = [[UnitParser alloc] init];
  RegisterAllUnitDefinitions(parser);
  
  UnitConversionPreferences *prefs = [[UnitConversionPreferences alloc] init];
  UnitConversionPriorityManager *priorities = [[UnitConversionPriorityManager alloc] init];
  [priorities resetToDefaults];
  
  UnitConversionI18n *i18n = [[UnitConversionI18n alloc] init];
  [i18n setLanguage:UILanguageSimplifiedChinese];
  
  UnitConversionFormatter *formatter = [[UnitConversionFormatter alloc] init];
  
  // 2. 用户输入处理
  NSString *userInput = @"KPA";  // 大小写混合
  ParsedUnit *parsed = [parser parseUnit:userInput];
  TEST_ASSERT(parsed.isValid, "Should parse user input");
  
  // 3. 检查配置
  double floorHeight = [prefs floorHeightInMeters];
  TEST_ASSERT(floorHeight >= 2.0 && floorHeight <= 12.0, "Floor height should be valid");
  
  // 4. 获取优先级和排序
  NSArray<UnitConversionPriority *> *conversions = [priorities prioritiesForCategory:@"pressure"];
  TEST_ASSERT(conversions.count > 0, "Should have pressure conversions");
  
  // 5. 格式化结果
  NSArray<ConversionResultRow *> *results = [formatter formatPressureResults:98066.5
                                                                   fromUnit:@"pa"
                                                                     toUnit:@"kpa"
                                                                floorHeight:floorHeight];
  TEST_ASSERT(results.count > 0, "Should format results");
  
  // 6. 本地化显示
  NSString *localizedText = [i18n localizedUnitName:parsed.unitInfo.standardKey];
  printf("  Workflow result: %s\n", localizedText.UTF8String);
  TEST_ASSERT(localizedText.length > 0, "Should return localized text");
  
  TEST_DONE;
}

BOOL TestErrorHandling(void) {
  TEST_CASE("Error Handling");
  
  UnitParser *parser = [[UnitParser alloc] init];
  RegisterAllUnitDefinitions(parser);
  
  // 测试无效输入
  ParsedUnit *invalidResult = [parser parseUnit:@"invalid_unit"];
  TEST_ASSERT(!invalidResult.isValid, "Should handle invalid unit");
  TEST_ASSERT(invalidResult.reason.length > 0, "Should provide error reason");
  
  // 测试空输入
  ParsedUnit *emptyResult = [parser parseUnit:@""];
  TEST_ASSERT(!emptyResult.isValid, "Should handle empty input");
  
  // 测试无效的配置值
  UnitConversionPreferences *prefs = [[UnitConversionPreferences alloc] init];
  [prefs setFloorHeight:1.0];  // 低于最小值
  double height = [prefs floorHeightInMeters];
  TEST_ASSERT(height != 1.0, "Should reject invalid floor height");
  
  TEST_DONE;
}

BOOL TestPerformance(void) {
  TEST_CASE("Performance");
  
  UnitParser *parser = [[UnitParser alloc] init];
  RegisterAllUnitDefinitions(parser);
  
  // 测试单位解析性能
  CFTimeInterval start = CFAbsoluteTimeGetCurrent();
  for (int i = 0; i < 1000; i++) {
    [parser parseUnit:@"kpa"];
  }
  CFTimeInterval elapsed = CFAbsoluteTimeGetCurrent() - start;
  double avgTime = (elapsed * 1000000) / 1000;  // 微秒
  
  printf("  Average parse time: %.2f µs\n", avgTime);
  TEST_ASSERT(elapsed < 0.1, "1000 parses should complete in < 100ms");
  
  // 测试优先级查询性能
  UnitConversionPriorityManager *priorities = [[UnitConversionPriorityManager alloc] init];
  [priorities resetToDefaults];
  
  start = CFAbsoluteTimeGetCurrent();
  for (int i = 0; i < 1000; i++) {
    [priorities priorityFromUnit:@"pa" toUnit:@"kpa"];
  }
  elapsed = CFAbsoluteTimeGetCurrent() - start;
  printf("  Average priority lookup time: %.2f µs\n", (elapsed * 1000000) / 1000);
  TEST_ASSERT(elapsed < 0.05, "1000 priority lookups should complete in < 50ms");
  
  TEST_DONE;
}

BOOL TestConcurrency(void) {
  TEST_CASE("Concurrency");
  
  UnitParser *parser = [[UnitParser alloc] init];
  RegisterAllUnitDefinitions(parser);
  
  dispatch_group_t group = dispatch_group_create();
  __block NSInteger successCount = 0;
  __block NSInteger failureCount = 0;
  NSLock *lock = [[NSLock alloc] init];
  
  // 从多个线程并发解析单位
  for (int i = 0; i < 10; i++) {
    dispatch_group_async(group, dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
      for (int j = 0; j < 100; j++) {
        ParsedUnit *result = [parser parseUnit:@"kpa"];
        [lock lock];
        if (result.isValid) {
          successCount++;
        } else {
          failureCount++;
        }
        [lock unlock];
      }
    });
  }
  
  dispatch_group_wait(group, DISPATCH_TIME_FOREVER);
  
  printf("  Concurrent parses: %ld success, %ld failure\n", (long)successCount, (long)failureCount);
  TEST_ASSERT(successCount == 1000 && failureCount == 0, "All concurrent operations should succeed");
  
  TEST_DONE;
}

BOOL TestLanguagePersistence(void) {
  TEST_CASE("Language Persistence");
  
  UnitConversionI18n *i18n = [UnitConversionI18n sharedI18n];
  [i18n setLanguage:UILanguageJapanese];
  [i18n synchronize];
  
  // 检查当前语言
  UILanguage currentLanguage = [i18n currentLanguage];
  printf("  Current language: %ld\n", (long)currentLanguage);
  TEST_ASSERT(currentLanguage == UILanguageJapanese, "Language should be set to Japanese");
  
  // 重置
  [i18n resetToDefaults];
  [i18n synchronize];
  
  TEST_DONE;
}

BOOL TestMemoryEfficiency(void) {
  TEST_CASE("Memory Efficiency");
  
  // 测试单元定义的内存效率
  UnitParser *parser = [[UnitParser alloc] init];
  RegisterAllUnitDefinitions(parser);
  
  NSInteger unitCount = [parser totalUnitCount];
  printf("  Registered units: %ld\n", (long)unitCount);
  TEST_ASSERT(unitCount == 53, "Should have 53 units registered");
  
  // 测试优先级管理的内存
  UnitConversionPriorityManager *priorities = [[UnitConversionPriorityManager alloc] init];
  [priorities resetToDefaults];
  
  NSArray *allPriorities = [priorities allPriorities];
  printf("  Total priority entries: %ld\n", (long)allPriorities.count);
  TEST_ASSERT(allPriorities.count > 0, "Should have priority entries");
  
  TEST_DONE;
}

#pragma mark - Main Test Runner

int main(int argc, const char * argv[]) {
  @autoreleasepool {
    NSArray<TestBlock> *tests = @[
      ^{ return TestUnitParserWithDefinitions(); },
      ^{ return TestPrioritiesWithParser(); },
      ^{ return TestPreferencesWithI18n(); },
      ^{ return TestFormatterWithI18n(); },
      ^{ return TestCompleteWorkflow(); },
      ^{ return TestErrorHandling(); },
      ^{ return TestPerformance(); },
      ^{ return TestConcurrency(); },
      ^{ return TestLanguagePersistence(); },
      ^{ return TestMemoryEfficiency(); },
    ];
    
    printf("\n========================================\n");
    printf("Unit Conversion Integration Tests\n");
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
