// unit_conversion_vnd_test.m
// 越南盾(VND)货币转换测试

#import <Foundation/Foundation.h>

// Mock includes for compilation
#import "unit_conversion_definitions.h"
#import "unit_parser.h"

@interface UnitConversionVNDTests : NSObject
@property (nonatomic, strong) UnitParser *parser;
- (void)runAllTests;
@end

@implementation UnitConversionVNDTests

- (instancetype)init {
  self = [super init];
  if (self) {
    _parser = [UnitParser sharedParser];
  }
  return self;
}

- (void)runAllTests {
  [self testVNDConstantExists];
  [self testVNDUnitRegistration];
  [self testVNDParsing];
  [self testVNDAliases];
  [self testVNDCategory];
  [self testVNDInCurrencyList];
  [self testVNDWithOtherCurrencies];
  [self testVNDQueryFormat];
  [self testVNDSymbol];
  [self testVNDChineseName];
}

#pragma mark - VND Currency Tests

- (void)testVNDConstantExists {
  // 测试 VND 常量是否定义
  assert(kCurrencyUnitVND != nil);
  assert([kCurrencyUnitVND isEqualToString:@"vnd"]);
  NSLog(@"✅ VND Constant: PASS");
}

- (void)testVNDUnitRegistration {
  // 测试 VND 单位是否已注册
  UnitInfo *vndInfo = [self.parser unitInfoForKey:@"vnd"];
  assert(vndInfo != nil);
  assert([vndInfo.standardKey isEqualToString:@"vnd"]);
  assert([vndInfo.displaySymbol isEqualToString:@"₫"]);
  assert([vndInfo.chineseName isEqualToString:@"越南盾"]);
  NSLog(@"✅ VND Registration: PASS");
}

- (void)testVNDParsing {
  // 测试 VND 单位解析
  ParsedUnit *result = [self.parser parseUnit:@"vnd"];
  assert(result.isValid);
  assert([result.normalizedUnit isEqualToString:@"vnd"]);
  
  UnitInfo *info = result.unitInfo;
  assert(info.category == UnitCategoryCurrency);
  NSLog(@"✅ VND Parsing: PASS");
}

- (void)testVNDAliases {
  // 测试 VND 别名解析
  NSArray<NSString *> *aliases = @[@"VND", @"越南盾", @"越南", @"vn", @"VN", @"₫"];
  
  for (NSString *alias in aliases) {
    ParsedUnit *result = [self.parser parseUnit:alias];
    assert(result.isValid);
    assert([result.normalizedUnit isEqualToString:@"vnd"]);
  }
  NSLog(@"✅ VND Aliases (%lu): PASS", (unsigned long)aliases.count);
}

- (void)testVNDCategory {
  // 测试 VND 是否归为货币类别
  BOOL belongsToCurrency = [self.parser unit:@"vnd" belongsToCategory:UnitCategoryCurrency];
  assert(belongsToCurrency);
  NSLog(@"✅ VND Category: PASS");
}

- (void)testVNDInCurrencyList {
  // 测试 VND 是否在货币单位列表中
  NSArray<UnitInfo *> *currencies = [self.parser unitsInCategory:UnitCategoryCurrency];
  
  BOOL vndFound = NO;
  for (UnitInfo *currency in currencies) {
    if ([currency.standardKey isEqualToString:@"vnd"]) {
      vndFound = YES;
      assert([currency.displaySymbol isEqualToString:@"₫"]);
      break;
    }
  }
  
  assert(vndFound);
  NSLog(@"✅ VND In Currency List: PASS");
}

- (void)testVNDWithOtherCurrencies {
  // 测试 VND 与其他货币的并存
  NSArray<NSString *> *currencies = @[@"rmb", @"usd", @"eur", @"jpy", @"gbp", @"hkd", @"vnd"];
  
  for (NSString *currency in currencies) {
    ParsedUnit *result = [self.parser parseUnit:currency];
    assert(result.isValid);
    assert(result.unitInfo.category == UnitCategoryCurrency);
  }
  NSLog(@"✅ VND With Other Currencies (%lu): PASS", (unsigned long)currencies.count);
}

- (void)testVNDQueryFormat {
  // 测试 VND 查询格式 uconv<number>vnd
  NSString *input = @"1000vnd";
  
  NSMutableString *valueStr = [NSMutableString string];
  NSMutableString *unitStr = [NSMutableString string];
  
  BOOL inDecimal = NO;
  for (NSUInteger i = 0; i < input.length; i++) {
    unichar ch = [input characterAtIndex:i];
    if ((ch >= '0' && ch <= '9') || (ch == '.' && !inDecimal)) {
      if (ch == '.') inDecimal = YES;
      [valueStr appendFormat:@"%c", ch];
    } else {
      [unitStr appendString:[input substringFromIndex:i]];
      break;
    }
  }
  
  assert([valueStr isEqualToString:@"1000"]);
  assert([unitStr isEqualToString:@"vnd"]);
  
  ParsedUnit *parsed = [self.parser parseUnit:unitStr];
  assert(parsed.isValid);
  NSLog(@"✅ VND Query Format: PASS");
}

- (void)testVNDSymbol {
  // 测试 VND 符号显示
  UnitInfo *vndInfo = [self.parser unitInfoForKey:@"vnd"];
  
  assert([vndInfo.displaySymbol containsString:@"₫"] || 
         [vndInfo.displaySymbol isEqualToString:@"₫"]);
  NSLog(@"✅ VND Symbol (%@): PASS", vndInfo.displaySymbol);
}

- (void)testVNDChineseName {
  // 测试 VND 中文名称
  UnitInfo *vndInfo = [self.parser unitInfoForKey:@"vnd"];
  
  assert([vndInfo.chineseName containsString:@"越"] || 
         [vndInfo.chineseName containsString:@"南"] ||
         [vndInfo.chineseName containsString:@"盾"]);
  NSLog(@"✅ VND Chinese Name (%@): PASS", vndInfo.chineseName);
}


@end
