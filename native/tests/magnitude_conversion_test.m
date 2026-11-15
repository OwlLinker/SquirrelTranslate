// magnitude_conversion_test.m
// 数量级转换测试

#import <Foundation/Foundation.h>
#import "../src/magnitude_conversion.h"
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

// 测试数量级解析
static void TestMagnitudeParsing(void) {
  printf("Testing magnitude parsing...\n");
  
  // 千 (K)
  double k = ParseMagnitudeInput(@"5K", NULL);
  ASSERT_EQUAL(k, 5000.0);
  
  // 百万 (M)
  double m = ParseMagnitudeInput(@"2.7M", NULL);
  ASSERT_EQUAL(m, 2700000.0);
  
  // 一亿 (亿)
  double yi = ParseMagnitudeInput(@"3.3亿", NULL);
  ASSERT_EQUAL(yi, 330000000.0);
  
  // 十亿 (B)
  double b = ParseMagnitudeInput(@"2.7B", NULL);
  ASSERT_EQUAL(b, 2700000000.0);
  
  // 万亿 (T)
  double t = ParseMagnitudeInput(@"1T", NULL);
  ASSERT_EQUAL(t, 1e12);
  
  printf("✓ Magnitude parsing tests passed\n");
}

// 测试大小写处理
static void TestCaseHandling(void) {
  printf("Testing case handling...\n");
  
  // 大写 K
  double k_upper = ParseMagnitudeInput(@"5K", NULL);
  // 小写 k
  double k_lower = ParseMagnitudeInput(@"5k", NULL);
  ASSERT_EQUAL(k_upper, k_lower);
  ASSERT_EQUAL(k_upper, 5000.0);
  
  // 大写 M
  double m_upper = ParseMagnitudeInput(@"2.7M", NULL);
  // 小写 m
  double m_lower = ParseMagnitudeInput(@"2.7m", NULL);
  ASSERT_EQUAL(m_upper, m_lower);
  
  printf("✓ Case handling tests passed\n");
}

// 测试中文表示
static void TestChineseRepresentation(void) {
  printf("Testing Chinese representation...\n");
  
  // 2.7B = 27亿
  NSString *yi27 = GetChineseHundredMillionRepresentation(2.7);
  assert([yi27 isEqualToString:@"27亿"]);
  
  // 1B = 10亿
  NSString *yi10 = GetChineseHundredMillionRepresentation(1.0);
  assert([yi10 isEqualToString:@"10亿"]);
  
  // 3.3B = 33亿
  NSString *yi33 = GetChineseHundredMillionRepresentation(3.3);
  assert([yi33 isEqualToString:@"33亿"]);
  
  // 浮点数：0.5B = 5亿
  NSString *yi5 = GetChineseHundredMillionRepresentation(0.5);
  assert([yi5 isEqualToString:@"5亿"]);
  
  printf("✓ Chinese representation tests passed\n");
}

// 测试格式化
static void TestFormatting(void) {
  printf("Testing formatting...\n");
  
  // K → 数值
  NSString *k = FormatMagnitude(5000.0, @"K");
  assert([k isEqualToString:@"5"]);
  
  // M → 数值
  NSString *m = FormatMagnitude(1000000.0, @"M");
  assert([m isEqualToString:@"1"]);
  
  // B → 数值
  NSString *b = FormatMagnitude(1e9, @"B");
  assert([b isEqualToString:@"1"]);
  
  printf("✓ Formatting tests passed\n");
}

// 测试错误处理
static void TestErrors(void) {
  printf("Testing error handling...\n");
  
  // 无效单位
  assert(isnan(ParseMagnitudeInput(@"5X", NULL)));
  
  // 无单位
  assert(isnan(ParseMagnitudeInput(@"5", NULL)));
  
  // 无效数值
  assert(isnan(ParseMagnitudeInput(@"abcK", NULL)));
  
  // 无效目标单位
  assert(FormatMagnitude(1000.0, @"InvalidUnit") == nil);
  
  // 中文表示 - 无效输入
  assert(GetChineseHundredMillionRepresentation(-1.0) == nil);
  assert(GetChineseHundredMillionRepresentation(NAN) == nil);
  
  printf("✓ Error handling tests passed\n");
}

int main(void) {
  @autoreleasepool {
    printf("Starting magnitude conversion tests...\n\n");
    
    TestMagnitudeParsing();
    TestCaseHandling();
    TestChineseRepresentation();
    TestFormatting();
    TestErrors();
    
    printf("\n✅ All magnitude tests passed!\n");
  }
  return 0;
}
