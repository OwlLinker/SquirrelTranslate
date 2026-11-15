// unit_parser_test.m
// UnitParser 框架测试

#import <Foundation/Foundation.h>
#import "unit_parser.h"
#import "unit_conversion_definitions.h"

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

BOOL TestUnitParserRegistration(void) {
  TEST_CASE("UnitParser Registration");
  
  UnitParser *parser = [[UnitParser alloc] init];
  
  // 测试注册压力单位
  UnitInfo *paUnit = [[UnitInfo alloc] initWithKey:@"pa" 
                                            symbol:@"Pa" 
                                      chineseName:@"帕" 
                                         category:UnitCategoryPressure 
                                      baseFactor:1.0];
  [parser registerUnit:paUnit withAliases:@[@"Pa", @"PA"]];
  
  TEST_ASSERT(parser.totalUnitCount == 1, "Should register 1 unit");
  
  UnitInfo *retrieved = [parser unitInfoForKey:@"pa"];
  TEST_ASSERT(retrieved != nil, "Should retrieve registered unit");
  TEST_ASSERT([retrieved.standardKey isEqualToString:@"pa"], "Unit key should be 'pa'");
  TEST_ASSERT([retrieved.displaySymbol isEqualToString:@"Pa"], "Unit symbol should be 'Pa'");
  
  TEST_DONE;
}

BOOL TestUnitParserAliases(void) {
  TEST_CASE("UnitParser Aliases");
  
  UnitParser *parser = [[UnitParser alloc] init];
  
  UnitInfo *kpaUnit = [[UnitInfo alloc] initWithKey:@"kpa" 
                                             symbol:@"kPa" 
                                       chineseName:@"千帕" 
                                          category:UnitCategoryPressure 
                                       baseFactor:1000.0];
  [parser registerUnit:kpaUnit withAliases:@[@"kPa", @"KPA", @"kp", @"KP"]];
  
  // 测试各种别名
  TEST_ASSERT([parser unitInfoForKey:@"kpa"] != nil, "Should find by standard key");
  TEST_ASSERT([parser unitInfoForKey:@"kPa"] != nil, "Should find by alias kPa");
  TEST_ASSERT([parser unitInfoForKey:@"KPA"] != nil, "Should find by alias KPA");
  TEST_ASSERT([parser unitInfoForKey:@"kp"] != nil, "Should find by alias kp");
  TEST_ASSERT([parser unitInfoForKey:@"KP"] != nil, "Should find by alias KP");
  
  // 验证都指向同一个单位
  UnitInfo *info1 = [parser unitInfoForKey:@"kpa"];
  UnitInfo *info2 = [parser unitInfoForKey:@"KPA"];
  TEST_ASSERT([info1.standardKey isEqualToString:info2.standardKey], "All aliases should resolve to same key");
  
  TEST_DONE;
}

BOOL TestUnitParserNormalization(void) {
  TEST_CASE("UnitParser Input Normalization");
  
  UnitParser *parser = [UnitParser sharedParser];
  
  // 测试空格移除
  NSString *n1 = [parser normalizeInput:@"  kPa  "];
  TEST_ASSERT([n1 isEqualToString:@"kpa"], "Should trim and lowercase");
  
  // 测试特殊字符标准化
  NSString *n2 = [parser normalizeInput:@"m²"];
  TEST_ASSERT([n2 isEqualToString:@"m2"], "Should convert ² to 2");
  
  NSString *n3 = [parser normalizeInput:@"kgf/cm²"];
  TEST_ASSERT([n3 isEqualToString:@"kgf/cm2"], "Should normalize kgf/cm²");
  
  NSString *n4 = [parser normalizeInput:@"m H 2 O"];
  TEST_ASSERT([n4 isEqualToString:@"mh2o"], "Should remove spaces");
  
  TEST_DONE;
}

BOOL TestUnitParserParsing(void) {
  TEST_CASE("UnitParser Unit Parsing");
  
  UnitParser *parser = [[UnitParser alloc] init];
  
  // 注册测试单位
  UnitInfo *paUnit = [[UnitInfo alloc] initWithKey:@"pa" 
                                            symbol:@"Pa" 
                                      chineseName:@"帕" 
                                         category:UnitCategoryPressure 
                                      baseFactor:1.0];
  [parser registerUnit:paUnit withAliases:@[@"Pa", @"PA", @"帕"]];
  
  // 测试解析成功
  ParsedUnit *result1 = [parser parseUnit:@"Pa"];
  TEST_ASSERT(result1.isValid, "Should parse 'Pa'");
  TEST_ASSERT([result1.normalizedUnit isEqualToString:@"pa"], "Should normalize to 'pa'");
  TEST_ASSERT([result1.unitInfo.chineseName isEqualToString:@"帕"], "Should have correct Chinese name");
  
  // 测试大小写不敏感
  ParsedUnit *result2 = [parser parseUnit:@"PA"];
  TEST_ASSERT(result2.isValid, "Should parse 'PA'");
  
  // 测试中文别名
  ParsedUnit *result3 = [parser parseUnit:@"帕"];
  TEST_ASSERT(result3.isValid, "Should parse Chinese alias '帕'");
  
  // 测试失败情况
  ParsedUnit *result4 = [parser parseUnit:@"unknown"];
  TEST_ASSERT(!result4.isValid, "Should fail for unknown unit");
  TEST_ASSERT(result4.reason != nil, "Should provide reason for failure");
  
  TEST_DONE;
}

BOOL TestAllUnitDefinitions(void) {
  TEST_CASE("All Unit Definitions Registration");
  
  UnitParser *parser = [[UnitParser alloc] init];
  
  // 注册所有单位
  RegisterAllUnitDefinitions(parser);
  
  // 验证压力单位都已注册
  TEST_ASSERT([parser unitInfoForKey:@"pa"] != nil, "Pa should be registered");
  TEST_ASSERT([parser unitInfoForKey:@"kpa"] != nil, "kPa should be registered");
  TEST_ASSERT([parser unitInfoForKey:@"mpa"] != nil, "MPa should be registered");
  TEST_ASSERT([parser unitInfoForKey:@"mh2o"] != nil, "mH2O should be registered");
  TEST_ASSERT([parser unitInfoForKey:@"mmhg"] != nil, "mmHg should be registered");
  
  // 验证面积单位
  TEST_ASSERT([parser unitInfoForKey:@"m2"] != nil, "m² should be registered");
  TEST_ASSERT([parser unitInfoForKey:@"km2"] != nil, "km² should be registered");
  
  // 验证体积单位
  TEST_ASSERT([parser unitInfoForKey:@"m3"] != nil, "m³ should be registered");
  TEST_ASSERT([parser unitInfoForKey:@"l"] != nil, "L should be registered");
  
  // 验证质量单位
  TEST_ASSERT([parser unitInfoForKey:@"kg"] != nil, "kg should be registered");
  TEST_ASSERT([parser unitInfoForKey:@"g"] != nil, "g should be registered");
  
  printf("Total units registered: %ld\n", (long)parser.totalUnitCount);
  
  TEST_DONE;
}

BOOL TestUnitCategoryQueries(void) {
  TEST_CASE("Unit Category Queries");
  
  UnitParser *parser = [[UnitParser alloc] init];
  RegisterAllUnitDefinitions(parser);
  
  // 查询压力单位
  NSArray<UnitInfo *> *pressureUnits = [parser unitsInCategory:UnitCategoryPressure];
  TEST_ASSERT(pressureUnits.count > 0, "Should find pressure units");
  printf("Pressure units found: %ld\n", (long)pressureUnits.count);
  
  // 验证单位属于正确的类别
  for (UnitInfo *unit in pressureUnits) {
    TEST_ASSERT([parser unit:unit.standardKey belongsToCategory:UnitCategoryPressure], 
               "Unit should belong to pressure category");
  }
  
  // 查询面积单位
  NSArray<UnitInfo *> *areaUnits = [parser unitsInCategory:UnitCategoryArea];
  TEST_ASSERT(areaUnits.count > 0, "Should find area units");
  printf("Area units found: %ld\n", (long)areaUnits.count);
  
  // 查询不存在的单位不应属于某个类别
  BOOL belongsToPressure = [parser unit:@"kg" belongsToCategory:UnitCategoryPressure];
  TEST_ASSERT(!belongsToPressure, "kg should not belong to pressure category");
  
  TEST_DONE;
}

BOOL TestUnitAliasRetrieval(void) {
  TEST_CASE("Unit Alias Retrieval");
  
  UnitParser *parser = [[UnitParser alloc] init];
  RegisterAllUnitDefinitions(parser);
  
  // 获取 kPa 的所有别名
  NSArray<NSString *> *kpaAliases = [parser aliasesForUnit:@"kpa"];
  TEST_ASSERT(kpaAliases.count > 0, "Should find aliases for kPa");
  printf("kPa aliases: ");
  for (NSString *alias in kpaAliases) {
    printf("%s, ", alias.UTF8String);
  }
  printf("\n");
  
  // 验证标准键在别名中
  TEST_ASSERT([kpaAliases containsObject:@"kpa"], "Should include standard key in aliases");
  
  TEST_DONE;
}

BOOL TestCategoryNames(void) {
  TEST_CASE("Category Chinese Names");
  
  // 测试各类别的中文名称
  TEST_ASSERT([[UnitParser chineseNameForCategory:UnitCategoryPressure] isEqualToString:@"压力"], 
             "Pressure category should be '压力'");
  TEST_ASSERT([[UnitParser chineseNameForCategory:UnitCategoryArea] isEqualToString:@"面积"], 
             "Area category should be '面积'");
  TEST_ASSERT([[UnitParser chineseNameForCategory:UnitCategoryVolume] isEqualToString:@"体积"], 
             "Volume category should be '体积'");
  TEST_ASSERT([[UnitParser chineseNameForCategory:UnitCategoryMass] isEqualToString:@"质量"], 
             "Mass category should be '质量'");
  
  TEST_DONE;
}

#pragma mark - Main Test Runner

int main(int argc, const char * argv[]) {
  @autoreleasepool {
    NSArray<TestBlock> *tests = @[
      ^{ return TestUnitParserRegistration(); },
      ^{ return TestUnitParserAliases(); },
      ^{ return TestUnitParserNormalization(); },
      ^{ return TestUnitParserParsing(); },
      ^{ return TestAllUnitDefinitions(); },
      ^{ return TestUnitCategoryQueries(); },
      ^{ return TestUnitAliasRetrieval(); },
      ^{ return TestCategoryNames(); },
    ];
    
    printf("\n========================================\n");
    printf("UnitParser Framework Tests\n");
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
