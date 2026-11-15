// unit_conversion_i18n_test.m
// 国际化系统测试

#import <Foundation/Foundation.h>
#import "unit_conversion_i18n.h"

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

BOOL TestLanguageMetadata(void) {
  TEST_CASE("Language Metadata");
  
  NSString *zhName = [UnitConversionI18n chineseNameForLanguage:UILanguageSimplifiedChinese];
  TEST_ASSERT([zhName isEqualToString:@"简体中文"], "Chinese name for simplified should be correct");
  
  NSString *enName = [UnitConversionI18n localizedNameForLanguage:UILanguageEnglish];
  TEST_ASSERT([enName isEqualToString:@"English"], "Localized name for English should be correct");
  
  NSString *langCode = [UnitConversionI18n languageCodeForLanguage:UILanguageJapanese];
  TEST_ASSERT([langCode isEqualToString:@"ja"], "Language code for Japanese should be 'ja'");
  
  TEST_DONE;
}

BOOL TestLanguageSwitching(void) {
  TEST_CASE("Language Switching");
  
  UnitConversionI18n *i18n = [[UnitConversionI18n alloc] init];
  
  // 测试默认语言
  UILanguage defaultLang = [i18n currentLanguage];
  TEST_ASSERT(defaultLang == UILanguageSimplifiedChinese, "Default language should be Simplified Chinese");
  
  // 测试切换语言
  [i18n setLanguage:UILanguageEnglish];
  UILanguage currentLang = [i18n currentLanguage];
  TEST_ASSERT(currentLang == UILanguageEnglish, "Should switch to English");
  
  // 测试切换回中文
  [i18n setLanguage:UILanguageSimplifiedChinese];
  currentLang = [i18n currentLanguage];
  TEST_ASSERT(currentLang == UILanguageSimplifiedChinese, "Should switch back to Simplified Chinese");
  
  TEST_DONE;
}

BOOL TestStringLocalization(void) {
  TEST_CASE("String Localization");
  
  UnitConversionI18n *i18n = [[UnitConversionI18n alloc] init];
  
  // 测试中文字符串
  [i18n setLanguage:UILanguageSimplifiedChinese];
  NSString *convertZh = [i18n textConvert];
  TEST_ASSERT([convertZh isEqualToString:@"转换"], "Chinese convert text should be '转换'");
  
  // 测试英文字符串
  [i18n setLanguage:UILanguageEnglish];
  NSString *convertEn = [i18n textConvert];
  TEST_ASSERT([convertEn isEqualToString:@"Convert"], "English convert text should be 'Convert'");
  
  // 测试日文字符串
  [i18n setLanguage:UILanguageJapanese];
  NSString *convertJa = [i18n textConvert];
  TEST_ASSERT([convertJa isEqualToString:@"変換"], "Japanese convert text should be '変換'");
  
  TEST_DONE;
}

BOOL TestUnitLocalization(void) {
  TEST_CASE("Unit Localization");
  
  UnitConversionI18n *i18n = [[UnitConversionI18n alloc] init];
  
  // 测试中文单位名称
  [i18n setLanguage:UILanguageSimplifiedChinese];
  NSString *paZh = [i18n localizedUnitName:@"pa"];
  TEST_ASSERT([paZh isEqualToString:@"帕"], "Chinese unit name for pa should be '帕'");
  
  // 测试英文单位名称
  [i18n setLanguage:UILanguageEnglish];
  NSString *paEn = [i18n localizedUnitName:@"pa"];
  TEST_ASSERT([paEn isEqualToString:@"Pascal"], "English unit name for pa should be 'Pascal'");
  
  TEST_DONE;
}

BOOL TestCategoryLocalization(void) {
  TEST_CASE("Category Localization");
  
  UnitConversionI18n *i18n = [[UnitConversionI18n alloc] init];
  
  // 测试中文类别
  [i18n setLanguage:UILanguageSimplifiedChinese];
  NSString *pressureZh = [i18n localizedCategoryName:@"pressure"];
  TEST_ASSERT([pressureZh isEqualToString:@"压力"], "Chinese category for pressure should be '压力'");
  
  // 测试英文类别
  [i18n setLanguage:UILanguageEnglish];
  NSString *pressureEn = [i18n localizedCategoryName:@"pressure"];
  TEST_ASSERT([pressureEn isEqualToString:@"Pressure"], "English category for pressure should be 'Pressure'");
  
  TEST_DONE;
}

BOOL TestNumberFormatting(void) {
  TEST_CASE("Number Formatting");
  
  UnitConversionI18n *i18n = [[UnitConversionI18n alloc] init];
  
  // 测试中文数字格式（使用逗号作为千位分隔符）
  [i18n setLanguage:UILanguageSimplifiedChinese];
  NSString *numZh = [i18n formatDouble:1234.567 precision:2];
  printf("  Chinese formatted number: %s\n", numZh.UTF8String);
  TEST_ASSERT(numZh.length > 0, "Should format number in Chinese locale");
  
  // 测试英文数字格式
  [i18n setLanguage:UILanguageEnglish];
  NSString *numEn = [i18n formatDouble:1234.567 precision:2];
  printf("  English formatted number: %s\n", numEn.UTF8String);
  TEST_ASSERT(numEn.length > 0, "Should format number in English locale");
  
  TEST_DONE;
}

BOOL TestMultipleLanguages(void) {
  TEST_CASE("Multiple Languages");
  
  UnitConversionI18n *i18n = [[UnitConversionI18n alloc] init];
  
  UILanguage languages[] = {
    UILanguageSimplifiedChinese,
    UILanguageTraditionalChinese,
    UILanguageEnglish,
    UILanguageJapanese,
    UILanguageKorean
  };
  
  for (int i = 0; i < 5; i++) {
    [i18n setLanguage:languages[i]];
    NSString *convertText = [i18n textConvert];
    TEST_ASSERT(convertText.length > 0, "Should have text for each language");
    printf("  %s: %s\n", [UnitConversionI18n chineseNameForLanguage:languages[i]].UTF8String, convertText.UTF8String);
  }
  
  TEST_DONE;
}

int main(int argc, const char * argv[]) {
  @autoreleasepool {
    NSArray<TestBlock> *tests = @[
      ^{ return TestLanguageMetadata(); },
      ^{ return TestLanguageSwitching(); },
      ^{ return TestStringLocalization(); },
      ^{ return TestUnitLocalization(); },
      ^{ return TestCategoryLocalization(); },
      ^{ return TestNumberFormatting(); },
      ^{ return TestMultipleLanguages(); },
    ];
    
    printf("\n========================================\n");
    printf("Unit Conversion I18n Tests\n");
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
