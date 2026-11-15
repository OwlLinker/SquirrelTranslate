// unit_conversion_preferences_test.m
// 单位转换配置持久化测试

#import <Foundation/Foundation.h>
#import "unit_conversion_preferences.h"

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

BOOL TestFloorHeightPreferences(void) {
  TEST_CASE("Floor Height Preferences");
  
  UnitConversionPreferences *prefs = [[UnitConversionPreferences alloc] init];
  [prefs resetToDefaults];
  
  // 测试默认值
  double defaultHeight = [prefs floorHeightInMeters];
  TEST_ASSERT(defaultHeight == 3.0, "Default floor height should be 3.0m");
  
  // 测试设置有效值
  [prefs setFloorHeight:5.0];
  TEST_ASSERT([prefs floorHeightInMeters] == 5.0, "Should set floor height to 5.0m");
  
  // 测试设置边界值
  [prefs setFloorHeight:2.0];
  TEST_ASSERT([prefs floorHeightInMeters] == 2.0, "Should set floor height to 2.0m (min)");
  
  [prefs setFloorHeight:12.0];
  TEST_ASSERT([prefs floorHeightInMeters] == 12.0, "Should set floor height to 12.0m (max)");
  
  // 测试无效值不被接受
  [prefs setFloorHeight:1.0];  // 太小
  TEST_ASSERT([prefs floorHeightInMeters] == 12.0, "Should reject invalid floor height below 2.0m");
  
  [prefs setFloorHeight:13.0];  // 太大
  TEST_ASSERT([prefs floorHeightInMeters] == 12.0, "Should reject invalid floor height above 12.0m");
  
  TEST_DONE;
}

BOOL TestFirePressurePreferences(void) {
  TEST_CASE("Fire Pressure Preferences");
  
  UnitConversionPreferences *prefs = [[UnitConversionPreferences alloc] init];
  [prefs resetToDefaults];
  
  // 测试默认消防类别
  FirePressureCategory defaultCategory = [prefs firePressureCategory];
  TEST_ASSERT(defaultCategory == FirePressureCategoryOther, "Default fire category should be Other");
  
  // 测试设置消防类别
  [prefs setFirePressureCategory:FirePressureCategoryClass1];
  TEST_ASSERT([prefs firePressureCategory] == FirePressureCategoryClass1, "Should set fire category to Class1");
  
  // 测试消防压力默认值
  double pressure1 = [prefs fireStaticPressureMPaForCategory:FirePressureCategoryClass1];
  TEST_ASSERT(pressure1 == 0.15, "Class 1 default pressure should be 0.15 MPa");
  
  double pressure2 = [prefs fireStaticPressureMPaForCategory:FirePressureCategoryClass2];
  TEST_ASSERT(pressure2 == 0.07, "Class 2 default pressure should be 0.07 MPa");
  
  double pressure3 = [prefs fireStaticPressureMPaForCategory:FirePressureCategoryOther];
  TEST_ASSERT(pressure3 == 0.01, "Other category default pressure should be 0.01 MPa");
  
  // 测试设置消防压力
  [prefs setFireStaticPressure:0.12 forCategory:FirePressureCategoryClass1];
  TEST_ASSERT([prefs fireStaticPressureMPaForCategory:FirePressureCategoryClass1] == 0.12,
             "Should set fire pressure for Class 1");
  
  // 测试无效的消防压力
  [prefs setFireStaticPressure:-0.01 forCategory:FirePressureCategoryClass1];
  TEST_ASSERT([prefs fireStaticPressureMPaForCategory:FirePressureCategoryClass1] == 0.12,
             "Should reject negative fire pressure");
  
  TEST_DONE;
}

BOOL TestPreferredUnits(void) {
  TEST_CASE("Preferred Units");
  
  UnitConversionPreferences *prefs = [[UnitConversionPreferences alloc] init];
  
  // 测试获取未设置的首选单位
  NSString *preferred = [prefs preferredUnitForCategory:@"pressure"];
  TEST_ASSERT(preferred == nil, "Should return nil for unset preferred unit");
  
  // 测试设置首选单位
  [prefs setPreferredUnit:@"kpa" forCategory:@"pressure"];
  NSString *retrieved = [prefs preferredUnitForCategory:@"pressure"];
  TEST_ASSERT([retrieved isEqualToString:@"kpa"], "Should retrieve set preferred unit");
  
  // 测试多个类别的首选单位
  [prefs setPreferredUnit:@"m2" forCategory:@"area"];
  NSString *areaUnit = [prefs preferredUnitForCategory:@"area"];
  TEST_ASSERT([areaUnit isEqualToString:@"m2"], "Should retrieve preferred unit for different category");
  
  // 验证不同类别之间独立
  NSString *pressureCheck = [prefs preferredUnitForCategory:@"pressure"];
  TEST_ASSERT([pressureCheck isEqualToString:@"kpa"], "Pressure unit should remain unchanged");
  
  TEST_DONE;
}

BOOL TestConversionHistory(void) {
  TEST_CASE("Conversion History");
  
  UnitConversionPreferences *prefs = [[UnitConversionPreferences alloc] init];
  [prefs clearConversionHistory];
  
  // 测试初始为空
  NSArray<NSString *> *history = [prefs recentConversionPairs];
  TEST_ASSERT(history.count == 0, "History should be empty initially");
  
  // 测试记录转换
  [prefs recordConversion:@"pa" toUnit:@"kpa"];
  history = [prefs recentConversionPairs];
  TEST_ASSERT(history.count == 1, "Should record one conversion");
  TEST_ASSERT([history[0] isEqualToString:@"pa->kpa"], "Should store correct conversion pair");
  
  // 测试新的转换出现在前面
  [prefs recordConversion:@"m2" toUnit:@"km2"];
  history = [prefs recentConversionPairs];
  TEST_ASSERT(history.count == 2, "Should have two conversions");
  TEST_ASSERT([history[0] isEqualToString:@"m2->km2"], "Latest conversion should be first");
  TEST_ASSERT([history[1] isEqualToString:@"pa->kpa"], "Previous conversion should be second");
  
  // 测试重复的转换移到前面而不增加计数
  [prefs recordConversion:@"pa" toUnit:@"kpa"];
  history = [prefs recentConversionPairs];
  TEST_ASSERT(history.count == 2, "Should not duplicate conversion pair");
  TEST_ASSERT([history[0] isEqualToString:@"pa->kpa"], "Duplicate should move to front");
  
  // 测试历史记录限制（最多 10 条）
  for (int i = 0; i < 15; i++) {
    [prefs recordConversion:[NSString stringWithFormat:@"unit%d", i] 
                     toUnit:[NSString stringWithFormat:@"unit%d", i+1]];
  }
  history = [prefs recentConversionPairs];
  TEST_ASSERT(history.count == 10, "Should limit history to 10 items");
  
  TEST_DONE;
}

BOOL TestValidationMethods(void) {
  TEST_CASE("Validation Methods");
  
  // 测试层高验证
  TEST_ASSERT([UnitConversionPreferences isValidFloorHeight:3.0], "3.0m should be valid");
  TEST_ASSERT([UnitConversionPreferences isValidFloorHeight:2.0], "2.0m should be valid (min)");
  TEST_ASSERT([UnitConversionPreferences isValidFloorHeight:12.0], "12.0m should be valid (max)");
  TEST_ASSERT(![UnitConversionPreferences isValidFloorHeight:1.0], "1.0m should be invalid (too low)");
  TEST_ASSERT(![UnitConversionPreferences isValidFloorHeight:13.0], "13.0m should be invalid (too high)");
  
  // 测试消防压力验证
  TEST_ASSERT([UnitConversionPreferences isValidFirePressure:0.01], "0.01 MPa should be valid");
  TEST_ASSERT([UnitConversionPreferences isValidFirePressure:0.15], "0.15 MPa should be valid");
  TEST_ASSERT(![UnitConversionPreferences isValidFirePressure:-0.01], "-0.01 MPa should be invalid");
  TEST_ASSERT(![UnitConversionPreferences isValidFirePressure:0.0], "0.0 MPa should be invalid");
  TEST_ASSERT(![UnitConversionPreferences isValidFirePressure:1.0], "1.0 MPa should be invalid (too high)");
  
  TEST_DONE;
}

BOOL TestFireCategoryNames(void) {
  TEST_CASE("Fire Category Names");
  
  NSString *name1 = [UnitConversionPreferences chineseNameForFireCategory:FirePressureCategoryClass1];
  TEST_ASSERT([name1 isEqualToString:@"一类高层公共建筑"], "Class 1 name should be correct");
  
  NSString *name2 = [UnitConversionPreferences chineseNameForFireCategory:FirePressureCategoryClass2];
  TEST_ASSERT([name2 isEqualToString:@"二类高层公共建筑及多层公共建筑"], "Class 2 name should be correct");
  
  NSString *name3 = [UnitConversionPreferences chineseNameForFireCategory:FirePressureCategoryOther];
  TEST_ASSERT([name3 isEqualToString:@"其他建筑"], "Other category name should be correct");
  
  TEST_DONE;
}

BOOL TestResetToDefaults(void) {
  TEST_CASE("Reset to Defaults");
  
  UnitConversionPreferences *prefs = [[UnitConversionPreferences alloc] init];
  
  // 修改一些值
  [prefs setFloorHeight:5.0];
  [prefs setFirePressureCategory:FirePressureCategoryClass1];
  [prefs recordConversion:@"pa" toUnit:@"kpa"];
  
  // 重置
  [prefs resetToDefaults];
  
  // 验证重置
  TEST_ASSERT([prefs floorHeightInMeters] == 3.0, "Floor height should be reset to default");
  TEST_ASSERT([prefs firePressureCategory] == FirePressureCategoryOther, "Fire category should be reset");
  TEST_ASSERT([prefs recentConversionPairs].count == 0, "History should be cleared");
  
  TEST_DONE;
}

BOOL TestAllCategorySettings(void) {
  TEST_CASE("All Category Settings");
  
  UnitConversionPreferences *prefs = [[UnitConversionPreferences alloc] init];
  
  NSDictionary *settings = [prefs allFireCategorySettings];
  TEST_ASSERT(settings.count == 3, "Should have 3 fire categories");
  
  // 验证所有类别都存在
  TEST_ASSERT(settings[@(FirePressureCategoryClass1)] != nil, "Class 1 should be in settings");
  TEST_ASSERT(settings[@(FirePressureCategoryClass2)] != nil, "Class 2 should be in settings");
  TEST_ASSERT(settings[@(FirePressureCategoryOther)] != nil, "Other should be in settings");
  
  TEST_DONE;
}

#pragma mark - Main Test Runner

int main(int argc, const char * argv[]) {
  @autoreleasepool {
    NSArray<TestBlock> *tests = @[
      ^{ return TestFloorHeightPreferences(); },
      ^{ return TestFirePressurePreferences(); },
      ^{ return TestPreferredUnits(); },
      ^{ return TestConversionHistory(); },
      ^{ return TestValidationMethods(); },
      ^{ return TestFireCategoryNames(); },
      ^{ return TestResetToDefaults(); },
      ^{ return TestAllCategorySettings(); },
    ];
    
    printf("\n========================================\n");
    printf("Unit Conversion Preferences Tests\n");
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
