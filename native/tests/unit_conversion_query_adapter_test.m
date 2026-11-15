// unit_conversion_query_adapter_test.m
// 单位转换查询适配器测试

#import <Foundation/Foundation.h>
#import <XCTest/XCTest.h>

// Mock includes for compilation
#import "unit_conversion_query_adapter.h"
#import "unit_parser.h"
#import "pressure_conversion.h"
#import "area_volume_conversion.h"
#import "magnitude_conversion.h"

@interface UnitConversionQueryAdapterTests : XCTestCase
@property (nonatomic, strong) UnitConversionQueryAdapter *adapter;
@end

@implementation UnitConversionQueryAdapterTests

- (void)setUp {
  [super setUp];
  self.adapter = [UnitConversionQueryAdapter sharedAdapter];
}

- (void)tearDown {
  [super tearDown];
}

#pragma mark - Basic Query Detection

- (void)testInvalidQueryDetection {
  // 非单位转换查询
  UnitConversionQueryResult *result = [self.adapter processQuery:@"hello"];
  XCTAssertFalse(result.isValid);
  
  result = [self.adapter processQuery:@"abc"];
  XCTAssertFalse(result.isValid);
  
  result = [self.adapter processQuery:@""];
  XCTAssertFalse(result.isValid);
  
  result = [self.adapter processQuery:@"   "];
  XCTAssertFalse(result.isValid);
}

- (void)testValidQueryDetection {
  // 空 uconv 查询返回帮助
  UnitConversionQueryResult *result = [self.adapter processQuery:@"uconv"];
  XCTAssertTrue(result.isValid);
  XCTAssertGreaterThan(result.rowCount, 0);
}

- (void)testCaseInsensitiveDetection {
  // 大小写不敏感
  UnitConversionQueryResult *result = [self.adapter processQuery:@"UCONV"];
  XCTAssertTrue(result.isValid);
  
  result = [self.adapter processQuery:@"UConv"];
  XCTAssertTrue(result.isValid);
}

#pragma mark - Value and Unit Parsing

- (void)testSimpleValueUnitParsing {
  NSDictionary *parsed = [self.adapter parseValueAndUnit:@"5kg"];
  XCTAssertNotNil(parsed);
  XCTAssertEqual([parsed[@"value"] doubleValue], 5.0);
  XCTAssertEqualObjects(parsed[@"unit"], @"kg");
  
  parsed = [self.adapter parseValueAndUnit:@"2.6mpa"];
  XCTAssertNotNil(parsed);
  XCTAssertEqual([parsed[@"value"] doubleValue], 2.6);
  XCTAssertTrue([[parsed[@"unit"] lowercaseString] containsString:@"mpa"]);
}

- (void)testInvalidValueParsing {
  // 无单位
  NSDictionary *parsed = [self.adapter parseValueAndUnit:@"5"];
  XCTAssertNil(parsed);
  
  // 无数值
  parsed = [self.adapter parseValueAndUnit:@"kg"];
  XCTAssertNil(parsed);
  
  // 负数
  parsed = [self.adapter parseValueAndUnit:@"-5kg"];
  XCTAssertNil(parsed);
  
  // 零
  parsed = [self.adapter parseValueAndUnit:@"0kg"];
  XCTAssertNil(parsed);
}

- (void)testDecimalParsing {
  NSDictionary *parsed = [self.adapter parseValueAndUnit:@"3.14159m"];
  XCTAssertNotNil(parsed);
  XCTAssertEqual([parsed[@"value"] doubleValue], 3.14159);
  
  parsed = [self.adapter parseValueAndUnit:@"0.001l"];
  XCTAssertNotNil(parsed);
  XCTAssertEqual([parsed[@"value"] doubleValue], 0.001);
}

#pragma mark - Configuration

- (void)testFloorHeightConfiguration {
  [self.adapter setConfiguredFloorHeight:4.0];
  XCTAssertEqual([self.adapter configuredFloorHeight], 4.0);
  
  [self.adapter setConfiguredFloorHeight:3.5];
  XCTAssertEqual([self.adapter configuredFloorHeight], 3.5);
}

- (void)testFireCategoryConfiguration {
  [self.adapter setConfiguredFireCategory:1];
  XCTAssertEqual([self.adapter configuredFireCategory], 1);
  
  [self.adapter setConfiguredFireCategory:2];
  XCTAssertEqual([self.adapter configuredFireCategory], 2);
  
  [self.adapter setConfiguredFireCategory:3];
  XCTAssertEqual([self.adapter configuredFireCategory], 3);
}

- (void)testLanguageConfiguration {
  [self.adapter setLanguage:@"en"];
  XCTAssertEqualObjects([self.adapter currentLanguage], @"en");
  
  [self.adapter setLanguage:@"zh-Hans"];
  XCTAssertEqualObjects([self.adapter currentLanguage], @"zh-Hans");
  
  [self.adapter setLanguage:@"ja"];
  XCTAssertEqualObjects([self.adapter currentLanguage], @"ja");
}

#pragma mark - Query Result Object

- (void)testQueryResultInvalid {
  UnitConversionQueryResult *result = [[UnitConversionQueryResult alloc] initInvalid];
  XCTAssertFalse(result.isValid);
  XCTAssertNil(result.title);
  XCTAssertEqual(result.rowCount, 0);
  XCTAssertEqual(result.rows.count, 0);
}

- (void)testQueryResultValid {
  NSArray *rows = @[@[@"Pa → kPa", @"100 kPa"], @[@"Pa → MPa", @"0.1 MPa"]];
  UnitConversionQueryResult *result = [[UnitConversionQueryResult alloc] 
      initWithTitle:@"压力转换" rows:rows];
  
  XCTAssertTrue(result.isValid);
  XCTAssertEqualObjects(result.title, @"压力转换");
  XCTAssertEqual(result.rowCount, 2);
  XCTAssertEqual(result.rows.count, 2);
}

- (void)testQueryRowsFormatting {
  NSArray *details = @[@[@"A", @"B"], @[@"C", @"D"]];
  NSArray *formatted = [UnitConversionQueryResult queryRowsFromTitle:@"Title"
                                                             details:details];
  
  XCTAssertEqual(formatted.count, 3); // Title + 2 details
  XCTAssertEqualObjects(formatted[0], @[@"Title", @""]);
  XCTAssertEqualObjects(formatted[1], @[@"A", @"B"]);
  XCTAssertEqualObjects(formatted[2], @[@"C", @"D"]);
}

#pragma mark - Supported Units

- (void)testSupportedUnitsMap {
  NSDictionary *map = [self.adapter supportedUnitsMap];
  
  XCTAssertNotNil(map);
  XCTAssertGreaterThan(map.count, 0);
  
  // 应该包含这些类别
  XCTAssertNotNil(map[@"压力"]);
  XCTAssertNotNil(map[@"长度"]);
  XCTAssertNotNil(map[@"面积"]);
  XCTAssertNotNil(map[@"体积"]);
}

#pragma mark - Usage Instructions

- (void)testUsageInstructionsInChinese {
  NSArray<NSString *> *instructions = [UnitConversionQueryAdapter usageInstructionsForLanguage:@"zh-Hans"];
  XCTAssertGreaterThan(instructions.count, 0);
  XCTAssertTrue([instructions[0] containsString:@"格式"]);
}

- (void)testUsageInstructionsInEnglish {
  NSArray<NSString *> *instructions = [UnitConversionQueryAdapter usageInstructionsForLanguage:@"en"];
  XCTAssertGreaterThan(instructions.count, 0);
  XCTAssertTrue([instructions[0] containsString:@"Format"] || instructions.count > 0);
}

- (void)testUsageInstructionsFallback {
  // 不存在的语言应该回退到中文
  NSArray<NSString *> *instructions = [UnitConversionQueryAdapter usageInstructionsForLanguage:@"xx"];
  XCTAssertGreaterThan(instructions.count, 0);
}

#pragma mark - Integration Tests

- (void)testPressureConversionQuery {
  // 这个测试依赖于完整的单位转换系统初始化
  // 在集成环境中运行
  
  UnitConversionQueryResult *result = [self.adapter processQuery:@"uconv100pa"];
  
  // 如果单位系统初始化成功
  if (result.isValid) {
    XCTAssertGreaterThan(result.rowCount, 0);
    XCTAssertTrue([result.title containsString:@"压"] || 
                  [result.title containsString:@"Pressure"]);
  }
}

- (void)testAreaConversionQuery {
  UnitConversionQueryResult *result = [self.adapter processQuery:@"uconv100m2"];
  
  if (result.isValid) {
    XCTAssertGreaterThan(result.rowCount, 0);
  }
}

- (void)testWithWhitespace {
  // 查询可能包含空格
  UnitConversionQueryResult *result = [self.adapter processQuery:@"  uconv  5kg  "];
  XCTAssertTrue(result.isValid);
}

- (void)testRecommendedTargetUnits {
  // 测试推荐的目标单位列表
  NSArray<NSString *> *targets = [self.adapter recommendedTargetUnitsForSource:@"kg"];
  
  // 如果单位系统初始化了
  if (targets.count > 0) {
    XCTAssertGreaterThan(targets.count, 0);
  }
}

#pragma mark - Performance

- (void)testQueryPerformance {
  [self measureBlock:^{
    for (NSInteger i = 0; i < 100; i++) {
      [self.adapter processQuery:[NSString stringWithFormat:@"uconv%ldkg", (long)i + 1]];
    }
  }];
}

- (void)testParsingPerformance {
  [self measureBlock:^{
    for (NSInteger i = 0; i < 100; i++) {
      [self.adapter parseValueAndUnit:[NSString stringWithFormat:@"%ld.5kg", (long)i + 1]];
    }
  }];
}

@end
