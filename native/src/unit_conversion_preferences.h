// unit_conversion_preferences.h
// 单位转换配置持久化
// 管理用户设置：层高、消防等级、首选单位等

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 消防压力类别
typedef NS_ENUM(NSInteger, FirePressureCategory) {
  FirePressureCategoryOther = 3,      // 其他建筑（默认）
  FirePressureCategoryClass1 = 1,     // 一类高层公共建筑
  FirePressureCategoryClass2 = 2,     // 二类高层公共建筑及多层公共建筑
};

/// 单位转换配置类
@interface UnitConversionPreferences : NSObject

/// 获取全局配置实例
+ (instancetype)sharedPreferences;

#pragma mark - Floor Height Settings

/// 获取层高（米）
/// @return 层高值，默认 3.0
- (double)floorHeightInMeters;

/// 设置层高（米）
/// @param height 层高值，范围 2.0-12.0
- (void)setFloorHeight:(double)height;

#pragma mark - Fire Pressure Settings

/// 获取消防压力类别
/// @return 消防类别，默认为其他建筑(3)
- (FirePressureCategory)firePressureCategory;

/// 设置消防压力类别
/// @param category 消防类别
- (void)setFirePressureCategory:(FirePressureCategory)category;

/// 获取指定类别的消防静压参考值（MPa）
/// @param category 消防类别
/// @return 参考压力值（MPa）
- (double)fireStaticPressureMPaForCategory:(FirePressureCategory)category;

/// 设置指定类别的消防静压参考值（MPa）
/// @param pressureMpa 压力值（MPa）
/// @param category 消防类别
- (void)setFireStaticPressure:(double)pressureMpa forCategory:(FirePressureCategory)category;

/// 获取消防类别的中文名称
/// @param category 消防类别
/// @return 中文名称
+ (NSString *)chineseNameForFireCategory:(FirePressureCategory)category;

#pragma mark - Preferred Units

/// 获取指定类别的首选单位
/// @param category 单位类别（如"压力"、"面积"）
/// @return 首选单位键，nil 表示未设置
- (nullable NSString *)preferredUnitForCategory:(NSString *)category;

/// 设置指定类别的首选单位
/// @param unitKey 单位键（小写）
/// @param category 单位类别
- (void)setPreferredUnit:(NSString *)unitKey forCategory:(NSString *)category;

#pragma mark - Quick Conversion History

/// 获取最近使用过的单位对（最多 10 条）
/// @return 单位对数组，格式：@[@"from_unit->to_unit", ...]
- (NSArray<NSString *> *)recentConversionPairs;

/// 记录单位转换使用
/// @param fromUnit 源单位
/// @param toUnit 目标单位
- (void)recordConversion:(NSString *)fromUnit toUnit:(NSString *)toUnit;

/// 清空转换历史
- (void)clearConversionHistory;

#pragma mark - Sync Methods

/// 同步配置到存储（通常自动调用）
- (void)synchronize;

/// 重置为默认值
- (void)resetToDefaults;

#pragma mark - Utilities

/// 验证层高值是否在有效范围内（2.0-12.0）
/// @param height 层高值
/// @return 是否有效
+ (BOOL)isValidFloorHeight:(double)height;

/// 验证消防压力值是否有效
/// @param pressure 压力值（MPa）
/// @return 是否有效
+ (BOOL)isValidFirePressure:(double)pressure;

/// 获取所有消防类别的当前设置
/// @return 字典 @{@(类别): @"名称"}
- (NSDictionary<NSNumber *, NSString *> *)allFireCategorySettings;

@end

NS_ASSUME_NONNULL_END
