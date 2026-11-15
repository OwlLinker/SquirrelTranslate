// unit_conversion_priorities.h
// 单位转换优先级管理
// 为快速列表提供优先级排序

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 转换对的优先级定义
@interface UnitConversionPriority : NSObject <NSCopying>

@property (nonatomic, copy, readonly) NSString *fromUnit;    // 源单位
@property (nonatomic, copy, readonly) NSString *toUnit;      // 目标单位
@property (nonatomic, assign, readonly) NSInteger priority;  // 优先级（越大越优先）
@property (nonatomic, copy, readonly) NSString *category;    // 转换类别
@property (nonatomic, copy, readonly, nullable) NSString *description; // 描述

- (instancetype)initWithFrom:(NSString *)fromUnit
                           to:(NSString *)toUnit
                     priority:(NSInteger)priority
                     category:(NSString *)category;

@end

/// 单位转换优先级管理器
@interface UnitConversionPriorityManager : NSObject

/// 获取全局优先级管理器实例
+ (instancetype)sharedManager;

/// 注册转换对的优先级
/// @param priority 转换优先级对象
- (void)registerPriority:(UnitConversionPriority *)priority;

/// 获取转换对的优先级
/// @param fromUnit 源单位
/// @param toUnit 目标单位
/// @return 优先级值（默认 0）
- (NSInteger)priorityFromUnit:(NSString *)fromUnit toUnit:(NSString *)toUnit;

/// 获取指定类别的所有注册转换对
/// @param category 转换类别
/// @return 按优先级排序的转换对数组
- (NSArray<UnitConversionPriority *> *)prioritiesForCategory:(NSString *)category;

/// 获取指定类别中优先级最高的 N 个转换对
/// @param category 转换类别
/// @param count 数量限制
/// @return 优先级最高的转换对数组
- (NSArray<UnitConversionPriority *> *)topPrioritiesForCategory:(NSString *)category limit:(NSInteger)count;

/// 获取所有类别
/// @return 类别名称数组
- (NSArray<NSString *> *)allCategories;

/// 获取指定类别的转换对数量
/// @param category 转换类别
/// @return 转换对数量
- (NSInteger)countForCategory:(NSString *)category;

/// 更新转换对的优先级（基于使用频率）
/// @param fromUnit 源单位
/// @param toUnit 目标单位
/// @param increment 增量
- (void)boostPriority:(NSString *)fromUnit toUnit:(NSString *)toUnit byIncrement:(NSInteger)increment;

/// 重置所有优先级到默认值
- (void)resetToDefaults;

/// 获取所有已注册的转换对
/// @return 转换对数组
- (NSArray<UnitConversionPriority *> *)allPriorities;

@end

NS_ASSUME_NONNULL_END
