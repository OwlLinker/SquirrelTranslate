// unit_conversion_i18n.m
// 单位转换国际化系统实现

#import "unit_conversion_i18n.h"
#import <Foundation/Foundation.h>

static NSString * const kI18nDomain = @"com.squirrel.unit.conversion.i18n";
static NSString * const kLanguageKey = @"language";

#pragma mark - Localization Data Structure

typedef NSDictionary<NSString *, NSString *> LocalizedStrings;

#pragma mark - UnitConversionI18n Implementation

@interface UnitConversionI18n ()
@property (nonatomic, assign) UILanguage currentLanguage;
@property (nonatomic, strong) NSNumberFormatter *numberFormatter;
@property (nonatomic, strong) NSDictionary<NSNumber *, LocalizedStrings *> *stringTable;
@property (nonatomic, strong) NSDictionary<NSNumber *, NSDictionary<NSString *, NSString *> *> *unitNameTable;
@property (nonatomic, strong) NSDictionary<NSNumber *, NSDictionary<NSString *, NSString *> *> *unitSymbolTable;
@end

@implementation UnitConversionI18n

#pragma mark - Singleton

+ (instancetype)sharedI18n {
  static UnitConversionI18n *sharedInstance = nil;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    sharedInstance = [[UnitConversionI18n alloc] init];
    [sharedInstance loadSettings];
    [sharedInstance initializeStringTables];
  });
  return sharedInstance;
}

- (instancetype)init {
  self = [super init];
  if (self) {
    _currentLanguage = UILanguageSimplifiedChinese; // 默认
    _numberFormatter = [[NSNumberFormatter alloc] init];
    [self initializeStringTables];
  }
  return self;
}

#pragma mark - Settings Management

- (void)loadSettings {
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  NSString *key = [NSString stringWithFormat:@"%@.%@", kI18nDomain, kLanguageKey];
  NSNumber *languageNum = [defaults objectForKey:key];
  
  if (languageNum) {
    self.currentLanguage = (UILanguage)[languageNum integerValue];
  } else {
    self.currentLanguage = UILanguageSimplifiedChinese;
  }
  
  [self updateNumberFormatter];
}

- (void)setLanguage:(UILanguage)language {
  self.currentLanguage = language;
  [self updateNumberFormatter];
  [self synchronize];
}

- (void)synchronize {
  NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
  NSString *key = [NSString stringWithFormat:@"%@.%@", kI18nDomain, kLanguageKey];
  [defaults setObject:@(self.currentLanguage) forKey:key];
  [defaults synchronize];
}

- (void)resetToDefaults {
  self.currentLanguage = UILanguageSimplifiedChinese;
  [self updateNumberFormatter];
  [self synchronize];
}

#pragma mark - Language Metadata

+ (NSString *)chineseNameForLanguage:(UILanguage)language {
  switch (language) {
    case UILanguageSimplifiedChinese:
      return @"简体中文";
    case UILanguageTraditionalChinese:
      return @"繁體中文";
    case UILanguageEnglish:
      return @"English";
    case UILanguageJapanese:
      return @"日本語";
    case UILanguageKorean:
      return @"한국어";
    default:
      return @"未知语言";
  }
}

+ (NSString *)localizedNameForLanguage:(UILanguage)language {
  switch (language) {
    case UILanguageSimplifiedChinese:
      return @"简体中文";
    case UILanguageTraditionalChinese:
      return @"繁體中文";
    case UILanguageEnglish:
      return @"English";
    case UILanguageJapanese:
      return @"日本語";
    case UILanguageKorean:
      return @"한국어";
    default:
      return @"Unknown";
  }
}

+ (NSString *)languageCodeForLanguage:(UILanguage)language {
  switch (language) {
    case UILanguageSimplifiedChinese:
      return @"zh-Hans";
    case UILanguageTraditionalChinese:
      return @"zh-Hant";
    case UILanguageEnglish:
      return @"en";
    case UILanguageJapanese:
      return @"ja";
    case UILanguageKorean:
      return @"ko";
    default:
      return @"en";
  }
}

#pragma mark - String Localization

- (void)initializeStringTables {
  // 简体中文字符串表
  LocalizedStrings *zhSimple = @{
    @"convert": @"转换",
    @"convertTo": @"转换为",
    @"floors": @"层",
    @"floorHeight": @"层高",
    @"firePressure": @"消防压力",
    @"staticPressure": @"静压",
    @"approximately": @"约",
    @"meter": @"米",
    @"help": @"帮助",
    @"settings": @"设置",
    @"error": @"错误",
  };
  
  // 繁體中文字符串表
  LocalizedStrings *zhTrad = @{
    @"convert": @"轉換",
    @"convertTo": @"轉換為",
    @"floors": @"層",
    @"floorHeight": @"層高",
    @"firePressure": @"消防壓力",
    @"staticPressure": @"靜壓",
    @"approximately": @"約",
    @"meter": @"米",
    @"help": @"幫助",
    @"settings": @"設置",
    @"error": @"錯誤",
  };
  
  // 英文字符串表
  LocalizedStrings *enUS = @{
    @"convert": @"Convert",
    @"convertTo": @"Convert to",
    @"floors": @"floors",
    @"floorHeight": @"Floor Height",
    @"firePressure": @"Fire Pressure",
    @"staticPressure": @"Static Pressure",
    @"approximately": @"Approximately",
    @"meter": @"meter",
    @"help": @"Help",
    @"settings": @"Settings",
    @"error": @"Error",
  };
  
  // 日文字符串表
  LocalizedStrings *jaJP = @{
    @"convert": @"変換",
    @"convertTo": @"に変換",
    @"floors": @"階",
    @"floorHeight": @"階高",
    @"firePressure": @"消防圧力",
    @"staticPressure": @"静圧",
    @"approximately": @"約",
    @"meter": @"メートル",
    @"help": @"ヘルプ",
    @"settings": @"設定",
    @"error": @"エラー",
  };
  
  // 韓文字符串表
  LocalizedStrings *koKR = @{
    @"convert": @"변환",
    @"convertTo": @"로 변환",
    @"floors": @"층",
    @"floorHeight": @"층 높이",
    @"firePressure": @"소방 압력",
    @"staticPressure": @"정적 압력",
    @"approximately": @"약",
    @"meter": @"미터",
    @"help": @"도움말",
    @"settings": @"설정",
    @"error": @"오류",
  };
  
  self.stringTable = @{
    @(UILanguageSimplifiedChinese): zhSimple,
    @(UILanguageTraditionalChinese): zhTrad,
    @(UILanguageEnglish): enUS,
    @(UILanguageJapanese): jaJP,
    @(UILanguageKorean): koKR,
  };
}

- (NSString *)localizedStringForKey:(NSString *)key {
  if (!key || key.length == 0) {
    return key;
  }
  
  LocalizedStrings *currentTable = self.stringTable[@(self.currentLanguage)];
  NSString *result = currentTable[key];
  
  // 如果找不到，返回英文版本作为后备
  if (!result) {
    LocalizedStrings *englishTable = self.stringTable[@(UILanguageEnglish)];
    result = englishTable[key];
  }
  
  return result ?: key;
}

#pragma mark - Unit Localization

- (NSString *)localizedUnitName:(NSString *)unitKey {
  if (!unitKey || unitKey.length == 0) {
    return unitKey;
  }
  
  // 根据语言返回本地化的单位名称
  switch (self.currentLanguage) {
    case UILanguageSimplifiedChinese:
      return [self unitNameForKeySimplifiedChinese:unitKey];
    case UILanguageTraditionalChinese:
      return [self unitNameForKeyTraditionalChinese:unitKey];
    case UILanguageEnglish:
      return [self unitNameForKeyEnglish:unitKey];
    case UILanguageJapanese:
      return [self unitNameForKeyJapanese:unitKey];
    case UILanguageKorean:
      return [self unitNameForKeyKorean:unitKey];
    default:
      return unitKey;
  }
}

- (NSString *)localizedUnitSymbol:(NSString *)unitKey {
  if (!unitKey || unitKey.length == 0) {
    return unitKey;
  }
  
  // 单位符号一般不需要本地化，但某些情况下可能需要
  // 例如中文显示"帕"而不是"Pa"
  switch (self.currentLanguage) {
    case UILanguageSimplifiedChinese:
    case UILanguageTraditionalChinese:
      // 对某些单位返回中文符号
      if ([unitKey isEqualToString:@"pa"]) return @"帕";
      if ([unitKey isEqualToString:@"kpa"]) return @"千帕";
      if ([unitKey isEqualToString:@"mpa"]) return @"兆帕";
      break;
    default:
      break;
  }
  
  // 默认返回标准符号
  return [self standardSymbolForUnit:unitKey];
}

- (NSString *)localizedCategoryName:(NSString *)category {
  if (!category || category.length == 0) {
    return category;
  }
  
  switch (self.currentLanguage) {
    case UILanguageSimplifiedChinese:
      if ([category isEqualToString:@"pressure"]) return @"压力";
      if ([category isEqualToString:@"area"]) return @"面积";
      if ([category isEqualToString:@"volume"]) return @"体积";
      if ([category isEqualToString:@"mass"]) return @"质量";
      break;
      
    case UILanguageTraditionalChinese:
      if ([category isEqualToString:@"pressure"]) return @"壓力";
      if ([category isEqualToString:@"area"]) return @"面積";
      if ([category isEqualToString:@"volume"]) return @"體積";
      if ([category isEqualToString:@"mass"]) return @"質量";
      break;
      
    case UILanguageEnglish:
      if ([category isEqualToString:@"pressure"]) return @"Pressure";
      if ([category isEqualToString:@"area"]) return @"Area";
      if ([category isEqualToString:@"volume"]) return @"Volume";
      if ([category isEqualToString:@"mass"]) return @"Mass";
      break;
      
    case UILanguageJapanese:
      if ([category isEqualToString:@"pressure"]) return @"圧力";
      if ([category isEqualToString:@"area"]) return @"面積";
      if ([category isEqualToString:@"volume"]) return @"体積";
      if ([category isEqualToString:@"mass"]) return @"質量";
      break;
      
    case UILanguageKorean:
      if ([category isEqualToString:@"pressure"]) return @"압력";
      if ([category isEqualToString:@"area"]) return @"면적";
      if ([category isEqualToString:@"volume"]) return @"부피";
      if ([category isEqualToString:@"mass"]) return @"질량";
      break;
      
    default:
      break;
  }
  
  return category;
}

#pragma mark - Helper Methods for Unit Names

- (NSString *)unitNameForKeySimplifiedChinese:(NSString *)key {
  NSDictionary *names = @{
    @"pa": @"帕", @"kpa": @"千帕", @"mpa": @"兆帕",
    @"m": @"米", @"km": @"公里", @"cm": @"厘米",
    @"m2": @"平方米", @"km2": @"平方公里",
    @"m3": @"立方米", @"l": @"升", @"ml": @"毫升",
    @"kg": @"公斤", @"g": @"克", @"mg": @"毫克",
  };
  return names[key] ?: key;
}

- (NSString *)unitNameForKeyTraditionalChinese:(NSString *)key {
  NSDictionary *names = @{
    @"pa": @"帕", @"kpa": @"千帕", @"mpa": @"兆帕",
    @"m": @"米", @"km": @"公里", @"cm": @"厘米",
    @"m2": @"平方米", @"km2": @"平方公里",
    @"m3": @"立方米", @"l": @"升", @"ml": @"毫升",
    @"kg": @"公斤", @"g": @"克", @"mg": @"毫克",
  };
  return names[key] ?: key;
}

- (NSString *)unitNameForKeyEnglish:(NSString *)key {
  NSDictionary *names = @{
    @"pa": @"Pascal", @"kpa": @"Kilopascal", @"mpa": @"Megapascal",
    @"m": @"Meter", @"km": @"Kilometer", @"cm": @"Centimeter",
    @"m2": @"Square Meter", @"km2": @"Square Kilometer",
    @"m3": @"Cubic Meter", @"l": @"Liter", @"ml": @"Milliliter",
    @"kg": @"Kilogram", @"g": @"Gram", @"mg": @"Milligram",
  };
  return names[key] ?: key;
}

- (NSString *)unitNameForKeyJapanese:(NSString *)key {
  NSDictionary *names = @{
    @"pa": @"パスカル", @"kpa": @"キロパスカル", @"mpa": @"メガパスカル",
    @"m": @"メートル", @"km": @"キロメートル", @"cm": @"センチメートル",
    @"m2": @"平方メートル", @"km2": @"平方キロメートル",
    @"m3": @"立方メートル", @"l": @"リットル", @"ml": @"ミリリットル",
    @"kg": @"キログラム", @"g": @"グラム", @"mg": @"ミリグラム",
  };
  return names[key] ?: key;
}

- (NSString *)unitNameForKeyKorean:(NSString *)key {
  NSDictionary *names = @{
    @"pa": @"파스칼", @"kpa": @"킬로파스칼", @"mpa": @"메가파스칼",
    @"m": @"미터", @"km": @"킬로미터", @"cm": @"센티미터",
    @"m2": @"제곱미터", @"km2": @"제곱킬로미터",
    @"m3": @"세제곱미터", @"l": @"리터", @"ml": @"밀리리터",
    @"kg": @"킬로그램", @"g": @"그램", @"mg": @"밀리그램",
  };
  return names[key] ?: key;
}

- (NSString *)standardSymbolForUnit:(NSString *)key {
  NSDictionary *symbols = @{
    @"pa": @"Pa", @"kpa": @"kPa", @"mpa": @"MPa",
    @"m": @"m", @"km": @"km", @"cm": @"cm",
    @"m2": @"m²", @"km2": @"km²",
    @"m3": @"m³", @"l": @"L", @"ml": @"mL",
    @"kg": @"kg", @"g": @"g", @"mg": @"mg",
  };
  return symbols[key] ?: key;
}

#pragma mark - Number Formatting

- (void)updateNumberFormatter {
  // 根据语言设置数字格式器的区域
  NSLocale *locale = nil;
  
  switch (self.currentLanguage) {
    case UILanguageSimplifiedChinese:
      locale = [[NSLocale alloc] initWithLocaleIdentifier:@"zh_CN"];
      break;
    case UILanguageTraditionalChinese:
      locale = [[NSLocale alloc] initWithLocaleIdentifier:@"zh_TW"];
      break;
    case UILanguageEnglish:
      locale = [[NSLocale alloc] initWithLocaleIdentifier:@"en_US"];
      break;
    case UILanguageJapanese:
      locale = [[NSLocale alloc] initWithLocaleIdentifier:@"ja_JP"];
      break;
    case UILanguageKorean:
      locale = [[NSLocale alloc] initWithLocaleIdentifier:@"ko_KR"];
      break;
  }
  
  if (locale) {
    self.numberFormatter.locale = locale;
  }
}

- (NSNumberFormatter *)numberFormatter {
  return _numberFormatter;
}

- (NSString *)formatNumber:(NSNumber *)number
        minimumFractionDigits:(NSInteger)minDigits
        maximumFractionDigits:(NSInteger)maxDigits {
  if (!number) {
    return @"";
  }
  
  self.numberFormatter.minimumFractionDigits = minDigits;
  self.numberFormatter.maximumFractionDigits = maxDigits;
  
  return [self.numberFormatter stringFromNumber:number];
}

- (NSString *)formatDouble:(double)value precision:(NSInteger)precision {
  NSNumber *num = @(value);
  return [self formatNumber:num minimumFractionDigits:precision maximumFractionDigits:precision];
}

#pragma mark - Common UI Strings

- (NSString *)textConvert {
  return [self localizedStringForKey:@"convert"];
}

- (NSString *)textConvertTo {
  return [self localizedStringForKey:@"convertTo"];
}

- (NSString *)textFloors {
  return [self localizedStringForKey:@"floors"];
}

- (NSString *)textFloorHeight {
  return [self localizedStringForKey:@"floorHeight"];
}

- (NSString *)textFirePressure {
  return [self localizedStringForKey:@"firePressure"];
}

- (NSString *)textStaticPressure {
  return [self localizedStringForKey:@"staticPressure"];
}

- (NSString *)textApproximately {
  return [self localizedStringForKey:@"approximately"];
}

- (NSString *)textMeter {
  return [self localizedStringForKey:@"meter"];
}

- (NSString *)textHelp {
  return [self localizedStringForKey:@"help"];
}

- (NSString *)textSettings {
  return [self localizedStringForKey:@"settings"];
}

- (NSString *)textError {
  return [self localizedStringForKey:@"error"];
}

@end
