// area_volume_conversion_test.m
// 面积和体积单位转换测试

#import <Foundation/Foundation.h>
#import "../src/area_volume_conversion.h"
#include <assert.h>
#include <math.h>

#define ASSERT_EQUAL(actual, expected) \
  do { \
    double _actual = (actual); \
    double _expected = (expected); \
    double _tolerance = fmax(1e-9, fabs(_expected) * 1e-6); \
    assert(isfinite(_actual) && isfinite(_expected)); \
    assert(fabs(_actual - _expected) <= _tolerance); \
  } while (0)

// 测试几何计算
static void TestGeometry(void) {
  printf("Testing geometry calculations...\n");
  
  // 面积 → 边长
  double side100 = SquareSideLengthFromArea(100.0);
  ASSERT_EQUAL(side100, 10.0);
  
  double side50 = SquareSideLengthFromArea(50.0);
  ASSERT_EQUAL(side50, sqrt(50.0));
  
  // 体积 → 边长
  double edge1 = CubeSideLengthFromVolume(1.0);
  ASSERT_EQUAL(edge1, 1.0);
  
  double edge8 = CubeSideLengthFromVolume(8.0);
  ASSERT_EQUAL(edge8, 2.0);
  
  double edge50 = CubeSideLengthFromVolume(50.0);
  ASSERT_EQUAL(edge50, cbrt(50.0));
  
  // 错误情况
  assert(isnan(SquareSideLengthFromArea(-1.0)));
  assert(isnan(CubeSideLengthFromVolume(-1.0)));
  
  printf("✓ Geometry tests passed\n");
}

// 测试面积单位识别
static void TestAreaParsing(void) {
  printf("Testing area parsing...\n");
  
  // m² 各种写法
  double m2_1 = ParseAreaInput(@"100m2", NULL);
  double m2_2 = ParseAreaInput(@"100m²", NULL);
  ASSERT_EQUAL(m2_1, 100.0);
  ASSERT_EQUAL(m2_2, 100.0);
  
  // km²
  double km2 = ParseAreaInput(@"1km2", NULL);
  ASSERT_EQUAL(km2, 1000000.0);
  
  // cm²
  double cm2 = ParseAreaInput(@"10000cm2", NULL);
  ASSERT_EQUAL(cm2, 1.0);
  
  printf("✓ Area parsing tests passed\n");
}

// 测试体积单位识别
static void TestVolumeParsing(void) {
  printf("Testing volume parsing...\n");
  
  // m³ 各种写法
  double m3_1 = ParseVolumeInput(@"50m3", NULL);
  double m3_2 = ParseVolumeInput(@"50m³", NULL);
  ASSERT_EQUAL(m3_1, 50.0);
  ASSERT_EQUAL(m3_2, 50.0);
  
  // 升
  double liter = ParseVolumeInput(@"1000L", NULL);
  ASSERT_EQUAL(liter, 1.0);
  
  // 毫升
  double ml = ParseVolumeInput(@"1000000mL", NULL);
  ASSERT_EQUAL(ml, 1.0);
  
  printf("✓ Volume parsing tests passed\n");
}

// 测试格式化
static void TestFormatting(void) {
  printf("Testing formatting...\n");
  
  // 面积
  NSString *m2 = FormatArea(100.0, @"m²");
  assert([m2 isEqualToString:@"100"]);
  
  NSString *cm2 = FormatArea(1.0, @"cm²");
  assert([cm2 isEqualToString:@"10000"]);
  
  // 体积
  NSString *m3 = FormatVolume(1.0, @"m³");
  assert([m3 isEqualToString:@"1"]);
  
  NSString *liter = FormatVolume(1.0, @"L");
  assert([liter isEqualToString:@"1000"]);
  
  printf("✓ Formatting tests passed\n");
}

// 测试错误处理
static void TestErrors(void) {
  printf("Testing error handling...\n");
  
  assert(isnan(ParseAreaInput(@"100xyz", NULL)));
  assert(isnan(ParseVolumeInput(@"100xyz", NULL)));
  assert(isnan(ParseAreaInput(@"100", NULL)));
  assert(isnan(ParseVolumeInput(@"100", NULL)));
  
  assert(FormatArea(100.0, @"InvalidUnit") == nil);
  assert(FormatVolume(1.0, @"InvalidUnit") == nil);
  
  printf("✓ Error handling tests passed\n");
}

int main(void) {
  @autoreleasepool {
    printf("Starting area and volume tests...\n\n");
    
    TestGeometry();
    TestAreaParsing();
    TestVolumeParsing();
    TestFormatting();
    TestErrors();
    
    printf("\n✅ All tests passed!\n");
  }
  return 0;
}
