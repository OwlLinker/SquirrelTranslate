// unit_conversion_formatter_test.m
// 结果格式化系统测试

#import <Foundation/Foundation.h>
#import "unit_conversion_formatter.h"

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

BOOL TestResultRowCreation(void) {
  TEST_CASE("Result Row Creation");
  
  ConversionResultRow *row = [[ConversionResultRow alloc] initWithFromValue:100
                                                                  fromUnit:@"pa"
                                                                    toValue:0.1
                                                                    toUnit:@"kpa"
                                                          isBidirectional:NO];
  
  TEST_ASSERT(row != nil, "Should create result row");
  TEST_ASSERT(row.fromValue.length > 0, "From value should be formatted");
  TEST_ASSERT(row.toValue.length > 0, "To value should be formatted");
  TEST_ASSERT(!row.isBidirectional, "Should be unidirectional");
  
  TEST_DONE;
}

BOOL TestResultRowDisplay(void) {
  TEST_CASE("Result Row Display");
  
  ConversionResultRow *row = [[ConversionResultRow alloc] initWithFromValue:100
                                                                  fromUnit:@"pa"
                                                                    toValue:0.1
                                                                    toUnit:@"kpa"
                                                          isBidirectional:NO];
  
  NSString *display = [row displayText];
  printf("  Display text: %s\n", display.UTF8String);
  TEST_ASSERT([display containsString:@"100"], "Display should contain from value");
  TEST_ASSERT([display containsString:@"0.1"], "Display should contain to value");
  
  NSString *valueText = [row valueText];
  printf("  Value text: %s\n", valueText.UTF8String);
  TEST_ASSERT([valueText containsString:@"="], "Value text should contain equals sign");
  
  TEST_DONE;
}

BOOL TestResultRowWithInfo(void) {
  TEST_CASE("Result Row With Info");
  
  ConversionResultRow *row = [[ConversionResultRow alloc] initWithFromValue:98066.5
                                                                  fromUnit:@"pa"
                                                                    toValue:10.0
                                                                    toUnit:@"m"
                                                                      info:@"约10层(按3m层高)"
                                                            isBidirectional:NO];
  
  TEST_ASSERT(row.info.length > 0, "Should have info");
  NSString *display = [row displayText];
  printf("  Display with info: %s\n", display.UTF8String);
  TEST_ASSERT([display containsString:@"约10层"], "Display should contain info");
  
  TEST_DONE;
}

BOOL TestFormatterInitialization(void) {
  TEST_CASE("Formatter Initialization");
  
  UnitConversionFormatter *formatter = [[UnitConversionFormatter alloc] init];
  
  TEST_ASSERT(formatter != nil, "Should create formatter");
  TEST_ASSERT([formatter currentDisplayFormat] == ConversionDisplayFormatWithSymbol, 
             "Default format should be WithSymbol");
  TEST_ASSERT([formatter minimumFractionDigits] == 0, "Default min fraction digits should be 0");
  
  TEST_DONE;
}

BOOL TestDisplayFormatSetting(void) {
  TEST_CASE("Display Format Setting");
  
  UnitConversionFormatter *formatter = [[UnitConversionFormatter alloc] init];
  
  [formatter setDisplayFormat:ConversionDisplayFormatSimple];
  TEST_ASSERT([formatter currentDisplayFormat] == ConversionDisplayFormatSimple, 
             "Should set format to Simple");
  
  [formatter setDisplayFormat:ConversionDisplayFormatCompact];
  TEST_ASSERT([formatter currentDisplayFormat] == ConversionDisplayFormatCompact, 
             "Should set format to Compact");
  
  TEST_DONE;
}

BOOL TestFractionDigitsSetting(void) {
  TEST_CASE("Fraction Digits Setting");
  
  UnitConversionFormatter *formatter = [[UnitConversionFormatter alloc] init];
  
  [formatter setMinimumFractionDigits:2 maximumFractionDigits:4];
  TEST_ASSERT([formatter minimumFractionDigits] == 2, "Should set minimum to 2");
  TEST_ASSERT([formatter maximumFractionDigits] == 4, "Should set maximum to 4");
  
  TEST_DONE;
}

BOOL TestBasicFormatting(void) {
  TEST_CASE("Basic Formatting");
  
  UnitConversionFormatter *formatter = [[UnitConversionFormatter alloc] init];
  
  ConversionResultRow *row = [formatter formatResult:100 
                                            fromUnit:@"pa" 
                                              toValue:0.1 
                                              toUnit:@"kpa"
                                                info:nil];
  
  TEST_ASSERT(row != nil, "Should format result");
  TEST_ASSERT(row.fromValue.length > 0, "Should have from value");
  TEST_ASSERT(row.toValue.length > 0, "Should have to value");
  
  TEST_DONE;
}

BOOL TestPressureFormatting(void) {
  TEST_CASE("Pressure Formatting");
  
  UnitConversionFormatter *formatter = [[UnitConversionFormatter alloc] init];
  
  NSArray *results = [formatter formatPressureResults:98066.5
                                             fromUnit:@"pa"
                                               toUnit:@"kpa"
                                          floorHeight:3.0];
  
  printf("  Pressure results count: %ld\n", (long)results.count);
  TEST_ASSERT(results.count > 0, "Should have at least one result");
  
  for (ConversionResultRow *row in results) {
    printf("  - %s\n", [row displayText].UTF8String);
  }
  
  TEST_DONE;
}

BOOL TestAreaFormatting(void) {
  TEST_CASE("Area Formatting");
  
  UnitConversionFormatter *formatter = [[UnitConversionFormatter alloc] init];
  
  NSArray *results = [formatter formatAreaResults:100
                                        fromUnit:@"m2"
                                          toUnit:@"km2"];
  
  printf("  Area results count: %ld\n", (long)results.count);
  TEST_ASSERT(results.count > 0, "Should have at least one result");
  
  for (ConversionResultRow *row in results) {
    printf("  - %s\n", [row displayText].UTF8String);
  }
  
  TEST_DONE;
}

BOOL TestVolumeFormatting(void) {
  TEST_CASE("Volume Formatting");
  
  UnitConversionFormatter *formatter = [[UnitConversionFormatter alloc] init];
  
  NSArray *results = [formatter formatVolumeResults:1000
                                          fromUnit:@"m3"
                                            toUnit:@"l"];
  
  printf("  Volume results count: %ld\n", (long)results.count);
  TEST_ASSERT(results.count > 0, "Should have at least one result");
  
  for (ConversionResultRow *row in results) {
    printf("  - %s\n", [row displayText].UTF8String);
  }
  
  TEST_DONE;
}

BOOL TestQuickConversions(void) {
  TEST_CASE("Quick Conversions");
  
  UnitConversionFormatter *formatter = [[UnitConversionFormatter alloc] init];
  
  NSArray *conversions = @[
    @{@"toUnit": @"kpa", @"priority": @100},
    @{@"toUnit": @"bar", @"priority": @90},
    @{@"toUnit": @"atm", @"priority": @80},
  ];
  
  NSArray *results = [formatter formatQuickConversions:100
                                             fromUnit:@"pa"
                                        conversions:conversions
                                         maxResults:2];
  
  printf("  Quick conversion results: %ld\n", (long)results.count);
  TEST_ASSERT(results.count == 2, "Should return 2 results (limited to maxResults)");
  
  for (ConversionResultRow *row in results) {
    printf("  - %s\n", [row displayText].UTF8String);
  }
  
  TEST_DONE;
}

int main(int argc, const char * argv[]) {
  @autoreleasepool {
    NSArray<TestBlock> *tests = @[
      ^{ return TestResultRowCreation(); },
      ^{ return TestResultRowDisplay(); },
      ^{ return TestResultRowWithInfo(); },
      ^{ return TestFormatterInitialization(); },
      ^{ return TestDisplayFormatSetting(); },
      ^{ return TestFractionDigitsSetting(); },
      ^{ return TestBasicFormatting(); },
      ^{ return TestPressureFormatting(); },
      ^{ return TestAreaFormatting(); },
      ^{ return TestVolumeFormatting(); },
      ^{ return TestQuickConversions(); },
    ];
    
    printf("\n========================================\n");
    printf("Unit Conversion Formatter Tests\n");
    printf("========================================\n");
    
    NSInteger passCount = 0;
    for (TestBlock test in tests) {
      if (test()) {
        passCount++;
      }
    }
    
    printf("\n========================================\n");
    printf("Results: %ld/%ld tests passed\n", (long)passCount, (long)tests.count);
    printf("========================================\n\n");
    
    return (passCount == tests.count) ? 0 : 1;
  }
}
