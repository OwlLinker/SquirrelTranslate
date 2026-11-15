// unit_conversion_formatter.h
// 单位转换结果格式化
// 统一的显示格式，支持多语言

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 转换结果显示格式
typedef NS_ENUM(NSInteger, ConversionDisplayFormat) {
  ConversionDisplayFormatSimple = 0,      // 简单格式: "100 Pa"
  ConversionDisplayFormatWithSymbol = 1,  // 带符号: "100 Pa" 或 "100 帕"
  ConversionDisplayFormatDetailed = 2,    // 详细格式: "100 Pa (帕)"
  ConversionDisplayFormatCompact = 3,     // 紧凑格式: "100Pa"
};

/// 转换结果行信息
@interface ConversionResultRow : NSObject

@property (nonatomic, copy, readonly) NSString *fromValue;      // 源值（格式化）
@property (nonatomic, copy, readonly) NSString *fromUnit;       // 源单位符号
@property (nonatomic, copy, readonly) NSString *toValue;        // 目标值（格式化）
@property (nonatomic, copy, readonly) NSString *toUnit;         // 目标单位符号
@property (nonatomic, copy, readonly, nullable) NSString *info; // 额外信息（如层数）
@property (nonatomic, assign, readonly) BOOL isBidirectional;   // 是否是双向转换

/// 获取完整的显示文本
- (NSString *)displayText;

/// 获取只有值和单位的文本
- (NSString *)valueText;

- (instancetype)initWithFromValue:(double)fromVal
                         fromUnit:(NSString *)fromUnit
                           toValue:(double)toVal
                           toUnit:(NSString *)toUnit
                  isBidirectional:(BOOL)bidirectional;

- (instancetype)initWithFromValue:(double)fromVal
                         fromUnit:(NSString *)fromUnit
                           toValue:(double)toVal
                           toUnit:(NSString *)toUnit
                             info:(nullable NSString *)info
                   isBidirectional:(BOOL)bidirectional;

@end

/// 单位转换结果格式化工具
@interface UnitConversionFormatter : NSObject

/// 获取全局格式化工具实例
+ (instancetype)sharedFormatter;

/// 设置显示格式
/// @param format 显示格式
- (void)setDisplayFormat:(ConversionDisplayFormat)format;

/// 获取当前显示格式
- (ConversionDisplayFormat)currentDisplayFormat;

#pragma mark - Conversion Result Formatting

/// 格式化单个转换结果
/// @param fromValue 源值
/// @param fromUnit 源单位键
/// @param toValue 目标值
/// @param toUnit 目标单位键
/// @return 格式化的结果行
- (ConversionResultRow *)formatResult:(double)fromValue
                              fromUnit:(NSString *)fromUnit
                                toValue:(double)toValue
                                toUnit:(NSString *)toUnit;

/// 格式化转换结果带信息
/// @param fromValue 源值
/// @param fromUnit 源单位键
/// @param toValue 目标值
/// @param toUnit 目标单位键
/// @param info 额外信息
/// @return 格式化的结果行
- (ConversionResultRow *)formatResult:(double)fromValue
                              fromUnit:(NSString *)fromUnit
                                toValue:(double)toValue
                                toUnit:(NSString *)toUnit
                                 info:(nullable NSString *)info;

#pragma mark - Pressure Specific Formatting

/// 格式化压力转换结果（包含层数）
/// @param pressurePa 压力值（帕）
/// @param fromUnit 源单位
/// @param toUnit 目标单位
/// @param floorHeight 层高（米）
/// @return 包含层数的格式化结果
- (NSArray<ConversionResultRow *> *)formatPressureResults:(double)pressurePa
                                                  fromUnit:(NSString *)fromUnit
                                                    toUnit:(NSString *)toUnit
                                               floorHeight:(double)floorHeight;

/// 格式化消防压力转换结果
/// @param pressurePa 压力值（帕）
/// @param fromUnit 源单位
/// @param toUnit 目标单位
/// @param floorHeight 层高（米）
/// @param fireCategory 消防类别
/// @param staticPressureMPa 静压值（MPa）
/// @return 包含消防信息的格式化结果
- (NSArray<ConversionResultRow *> *)formatFirePressureResults:(double)pressurePa
                                                     fromUnit:(NSString *)fromUnit
                                                       toUnit:(NSString *)toUnit
                                                  floorHeight:(double)floorHeight
                                                  fireCategory:(NSInteger)category
                                            staticPressureMPa:(double)staticPressure;

#pragma mark - Area/Volume Specific Formatting

/// 格式化面积转换结果（包含边长）
/// @param areaM2 面积值（平方米）
/// @param fromUnit 源单位
/// @param toUnit 目标单位
/// @return 包含边长的格式化结果
- (NSArray<ConversionResultRow *> *)formatAreaResults:(double)areaM2
                                              fromUnit:(NSString *)fromUnit
                                                toUnit:(NSString *)toUnit;

/// 格式化体积转换结果（包含边长）
/// @param volumeM3 体积值（立方米）
/// @param fromUnit 源单位
/// @param toUnit 目标单位
/// @return 包含边长的格式化结果
- (NSArray<ConversionResultRow *> *)formatVolumeResults:(double)volumeM3
                                                fromUnit:(NSString *)fromUnit
                                                  toUnit:(NSString *)toUnit;

#pragma mark - Quick Conversion List Formatting

/// 格式化快速转换列表（基于优先级）
/// @param value 源值
/// @param fromUnit 源单位
/// @param conversions 转换对数组 @[@{@"toUnit": ..., @"priority": ...}]
/// @param maxResults 最多返回多少条
/// @return 格式化的结果行数组
- (NSArray<ConversionResultRow *> *)formatQuickConversions:(double)value
                                                  fromUnit:(NSString *)fromUnit
                                             conversions:(NSArray *)conversions
                                              maxResults:(NSInteger)maxResults;

#pragma mark - Row Customization

/// 设置小数位数
/// @param minimumDigits 最少小数位数
/// @param maximumDigits 最多小数位数
- (void)setMinimumFractionDigits:(NSInteger)minimumDigits
              maximumFractionDigits:(NSInteger)maximumDigits;

/// 获取默认的最少小数位数
- (NSInteger)minimumFractionDigits;

/// 获取默认的最多小数位数
- (NSInteger)maximumFractionDigits;

@end

NS_ASSUME_NONNULL_END
