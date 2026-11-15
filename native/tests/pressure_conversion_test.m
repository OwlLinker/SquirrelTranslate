// pressure_conversion_test.m
// 压力单位转换测试用例

#import <Foundation/Foundation.h>
#import "../src/pressure_conversion.h"
#include <assert.h>
#include <math.h>

// 测试精度：相对误差不超过 1e-6，绝对误差不超过 1e-9
#define ASSERT_PRESSURE_EQUAL(actual, expected) \
  do { \
    double _actual = (actual); \
    double _expected = (expected); \
    double _tolerance = fmax(1e-9, fabs(_expected) * 1e-6); \
    assert(isfinite(_actual) && isfinite(_expected)); \
    assert(fabs(_actual - _expected) <= _tolerance); \
  } while (0)

// 测试基本压力单位转换
static void TestPressureUnitConversion(void) {
  printf("Testing basic pressure unit conversions...\n");
  
  // 1000 Pa 的转换
  NSString *outUnit = nil;
  double pascals = ParsePressureInput(@"1000pa", &outUnit);
  assert([outUnit isEqualToString:@"Pa"]);
  ASSERT_PRESSURE_EQUAL(pascals, 1000.0);
  
  // kPa 转换
  NSString *kpaUnit = nil;
  double kpaPascals = ParsePressureInput(@"1kpa", &kpaUnit);
  assert([kpaUnit isEqualToString:@"kPa"]);
  ASSERT_PRESSURE_EQUAL(kpaPascals, 1000.0);
  
  // MPa 转换
  NSString *mpaUnit = nil;
  double mpaPascals = ParsePressureInput(@"1mpa", &mpaUnit);
  assert([mpaUnit isEqualToString:@"MPa"]);
  ASSERT_PRESSURE_EQUAL(mpaPascals, 1000000.0);
  
  // kgf/cm² 转换
  NSString *kgfUnit = nil;
  double kgfPascals = ParsePressureInput(@"1kgf/cm²", &kgfUnit);
  assert([kgfUnit isEqualToString:@"kgf/cm²"]);
  ASSERT_PRESSURE_EQUAL(kgfPascals, 98066.5);
  
  // mmHg 转换
  NSString *mmhgUnit = nil;
  double mmhgPascals = ParsePressureInput(@"760mmhg", &mmhgUnit);
  assert([mmhgUnit isEqualToString:@"mmHg"]);
  ASSERT_PRESSURE_EQUAL(mmhgPascals, 760 * 133.3224);
  
  // mH₂O 转换
  NSString *mh2oUnit = nil;
  double mh2oPascals = ParsePressureInput(@"1mh2o", &mh2oUnit);
  assert([mh2oUnit isEqualToString:@"mH₂O"]);
  ASSERT_PRESSURE_EQUAL(mh2oPascals, 9806.65);
  
  printf("✓ Basic pressure unit conversion tests passed\n");
}

// 测试大小写不敏感
static void TestCaseInsensitivity(void) {
  printf("Testing case insensitivity...\n");
  
  double lower = ParsePressureInput(@"100pa", NULL);
  double upper = ParsePressureInput(@"100PA", NULL);
  double mixed = ParsePressureInput(@"100Pa", NULL);
  
  ASSERT_PRESSURE_EQUAL(lower, upper);
  ASSERT_PRESSURE_EQUAL(upper, mixed);
  ASSERT_PRESSURE_EQUAL(lower, 100.0);
  
  // 特殊：MPa 和 mPa 区分大小写
  double mpa = ParsePressureInput(@"2.6mpa", NULL);
  double mpa_upper = ParsePressureInput(@"2.6MP", NULL);
  double mpa_mp = ParsePressureInput(@"2.6mp", NULL);
  
  ASSERT_PRESSURE_EQUAL(mpa, 2600000.0);
  ASSERT_PRESSURE_EQUAL(mpa_upper, 2600000.0);
  ASSERT_PRESSURE_EQUAL(mpa_mp, 2600000.0);
  
  printf("✓ Case insensitivity tests passed\n");
}

// 测试单位别名
static void TestUnitAliases(void) {
  printf("Testing unit aliases...\n");
  
  // kgf/cm² 的各种写法
  double std = ParsePressureInput(@"1kgf/cm²", NULL);
  double alt1 = ParsePressureInput(@"1kgf/cm2", NULL);
  double alt2 = ParsePressureInput(@"1kg/cm²", NULL);
  double alt3 = ParsePressureInput(@"1kg/cm2", NULL);
  double alt4 = ParsePressureInput(@"1公斤压力", NULL);
  
  ASSERT_PRESSURE_EQUAL(std, alt1);
  ASSERT_PRESSURE_EQUAL(std, alt2);
  ASSERT_PRESSURE_EQUAL(std, alt3);
  ASSERT_PRESSURE_EQUAL(std, alt4);
  ASSERT_PRESSURE_EQUAL(std, 98066.5);
  
  // mH₂O 的各种写法
  double water1 = ParsePressureInput(@"1mh2o", NULL);
  double water2 = ParsePressureInput(@"1mH2O", NULL);
  double water3 = ParsePressureInput(@"1米水柱", NULL);
  
  ASSERT_PRESSURE_EQUAL(water1, water2);
  ASSERT_PRESSURE_EQUAL(water1, water3);
  ASSERT_PRESSURE_EQUAL(water1, 9806.65);
  
  printf("✓ Unit alias tests passed\n");
}

// 测试层数估算
static void TestFloorEstimation(void) {
  printf("Testing floor estimation...\n");
  
  // 默认层高 3.0m，100kPa (= 100000 Pa)
  // 层数 = 100000 / (3.0 * 9806.65) ≈ 3.39 层
  double floors = EstimateFloors(100000.0, 3.0);
  ASSERT_PRESSURE_EQUAL(floors, 100000.0 / (3.0 * 9806.65));
  assert(floors > 3.0 && floors < 3.5);
  
  // 10 kPa 应该约等于 0.34 层
  double smallFloors = EstimateFloors(10000.0, 3.0);
  ASSERT_PRESSURE_EQUAL(smallFloors, 10000.0 / (3.0 * 9806.65));
  assert(smallFloors > 0.3 && smallFloors < 0.4);
  
  // 负数或非法值应该返回 NAN
  assert(isnan(EstimateFloors(-100.0, 3.0)));
  assert(isnan(EstimateFloors(100.0, -3.0)));
  assert(isnan(EstimateFloors(100.0, 0.0)));
  
  printf("✓ Floor estimation tests passed\n");
}

// 测试消防压力
static void TestFirePressure(void) {
  printf("Testing fire pressure estimation...\n");
  
  // 消防静压参考值验证
  assert(FireStaticPressureReferenceMPa(FirePressureCategoryClass1) == 0.10);
  assert(FireStaticPressureReferenceMPa(FirePressureCategoryClass2) == 0.07);
  assert(FireStaticPressureReferenceMPa(FirePressureCategoryOther) == 0.01);
  
  // 消防类别名称验证
  assert([FireCategoryChineseName(FirePressureCategoryClass1) isEqualToString:@"一类高层"]);
  assert([FireCategoryChineseName(FirePressureCategoryClass2) isEqualToString:@"二类高层"]);
  assert([FireCategoryChineseName(FirePressureCategoryOther) isEqualToString:@"其它建筑"]);
  
  // 消防层数估算：2.6 MPa 第一类（加 0.10 MPa 静压）
  // 总压力 = (2.6 + 0.10) * 1000000 = 2700000 Pa
  // 层数 = 2700000 / (3.0 * 9806.65) ≈ 91.7 层
  double fireFloors = EstimateFireFloors(2600000.0, 3.0, FirePressureCategoryClass1);
  assert(fireFloors > 91.0 && fireFloors < 92.0);
  
  printf("✓ Fire pressure tests passed\n");
}

// 测试格式化输出
static void TestFormatting(void) {
  printf("Testing pressure formatting...\n");
  
  // 1000 Pa 格式化为各种单位
  NSString *pa = FormatPressure(1000.0, @"Pa");
  assert([pa isEqualToString:@"1000"]);
  
  NSString *kpa = FormatPressure(1000.0, @"kPa");
  assert([kpa isEqualToString:@"1"]);
  
  NSString *mpa = FormatPressure(1000000.0, @"MPa");
  assert([mpa isEqualToString:@"1"]);
  
  // 非法单位应返回 nil
  assert(FormatPressure(1000.0, @"InvalidUnit") == nil);
  
  // NAN 输入应返回 nil
  assert(FormatPressure(NAN, @"Pa") == nil);
  
  printf("✓ Formatting tests passed\n");
}

// 测试错误输入处理
static void TestErrorHandling(void) {
  printf("Testing error handling...\n");
  
  // 无效单位
  double result = ParsePressureInput(@"100xyz", NULL);
  assert(isnan(result));
  
  // 无单位
  result = ParsePressureInput(@"100", NULL);
  assert(isnan(result));
  
  // 无效数值
  result = ParsePressureInput(@"abcpa", NULL);
  assert(isnan(result));
  
  // 空输入
  result = ParsePressureInput(@"", NULL);
  assert(isnan(result));
  
  result = ParsePressureInput(nil, NULL);
  assert(isnan(result));
  
  printf("✓ Error handling tests passed\n");
}

// 主测试函数
int main(void) {
  @autoreleasepool {
    printf("Starting pressure conversion tests...\n\n");
    
    TestPressureUnitConversion();
    TestCaseInsensitivity();
    TestUnitAliases();
    TestFloorEstimation();
    TestFirePressure();
    TestFormatting();
    TestErrorHandling();
    
    printf("\n✅ All pressure conversion tests passed!\n");
  }
  return 0;
}
