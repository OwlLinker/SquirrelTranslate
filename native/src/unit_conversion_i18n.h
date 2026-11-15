// unit_conversion_i18n.h
// 单位转换国际化系统
// 支持多语言显示和本地化格式

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 界面语言枚举
typedef NS_ENUM(NSInteger, UILanguage) {
  UILanguageSimplifiedChinese = 0,  // 简体中文 (zh-Hans) - 默认
  UILanguageTraditionalChinese = 1, // 繁体中文 (zh-Hant)
  UILanguageEnglish = 2,            // English (en)
  UILanguageJapanese = 3,           // 日本語 (ja)
  UILanguageKorean = 4,             // 한국어 (ko)
};

/// 单位转换国际化管理器
@interface UnitConversionI18n : NSObject

/// 获取全局国际化实例
+ (instancetype)sharedI18n;

/// 获取当前界面语言
- (UILanguage)currentLanguage;

/// 设置界面语言
/// @param language 语言类型
- (void)setLanguage:(UILanguage)language;

/// 获取指定语言的中文名称
/// @param language 语言类型
/// @return 中文名称
+ (NSString *)chineseNameForLanguage:(UILanguage)language;

/// 获取指定语言的本地化名称
/// @param language 语言类型
/// @return 本地化名称
+ (NSString *)localizedNameForLanguage:(UILanguage)language;

/// 获取指定语言的代码
/// @param language 语言类型
/// @return 语言代码 (zh-Hans, en, ja, ko 等)
+ (NSString *)languageCodeForLanguage:(UILanguage)language;

#pragma mark - Localized Strings

/// 获取指定键的本地化字符串
/// @param key 字符串键
/// @return 本地化字符串
- (NSString *)localizedStringForKey:(NSString *)key;

/// 获取单位的本地化名称
/// @param unitKey 单位键
/// @return 本地化单位名称
- (NSString *)localizedUnitName:(NSString *)unitKey;

/// 获取单位的本地化符号
/// @param unitKey 单位键
/// @return 本地化单位符号
- (NSString *)localizedUnitSymbol:(NSString *)unitKey;

/// 获取类别的本地化名称
/// @param category 类别名称
/// @return 本地化类别名称
- (NSString *)localizedCategoryName:(NSString *)category;

#pragma mark - Number Formatting

/// 获取本地化的数字格式化工具
/// @return NSNumberFormatter 实例
- (NSNumberFormatter *)numberFormatter;

/// 格式化数字为本地化字符串
/// @param number 数字
/// @param minimumFractionDigits 最少小数位数
/// @param maximumFractionDigits 最多小数位数
/// @return 格式化后的字符串
- (NSString *)formatNumber:(NSNumber *)number
        minimumFractionDigits:(NSInteger)minDigits
        maximumFractionDigits:(NSInteger)maxDigits;

/// 格式化浮点数
/// @param value 浮点值
/// @param precision 小数位数
/// @return 格式化后的字符串
- (NSString *)formatDouble:(double)value precision:(NSInteger)precision;

#pragma mark - Common UI Strings

/// 获取"转换"的本地化文本
- (NSString *)textConvert;

/// 获取"转换为"的本地化文本
- (NSString *)textConvertTo;

/// 获取"层"的本地化文本
- (NSString *)textFloors;

/// 获取"层高"的本地化文本
- (NSString *)textFloorHeight;

/// 获取"消防"的本地化文本
- (NSString *)textFirePressure;

/// 获取"静压"的本地化文本
- (NSString *)textStaticPressure;

/// 获取"约"的本地化文本（表示估算）
- (NSString *)textApproximately;

/// 获取"米"的本地化文本
- (NSString *)textMeter;

/// 获取"帮助"的本地化文本
- (NSString *)textHelp;

/// 获取"设置"的本地化文本
- (NSString *)textSettings;

/// 获取"错误"的本地化文本
- (NSString *)textError;

#pragma mark - Persistence

/// 同步设置到存储
- (void)synchronize;

/// 重置为默认语言
- (void)resetToDefaults;

@end

NS_ASSUME_NONNULL_END
