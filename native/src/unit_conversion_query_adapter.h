// unit_conversion_query_adapter.h
// U模式单位换算查询适配器
// 将新的模块化单位转换系统集成到查询系统
// 作用：
// 1. 识别查询输入中的单位转换命令 (uconv)
// 2. 分类和路由到对应的转换模块
// 3. 格式化结果满足查询面板显示

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 查询适配结果
@interface UnitConversionQueryResult : NSObject

@property (nonatomic, assign, readonly) BOOL isValid;             // 是否是有效的单位转换查询
@property (nonatomic, copy, readonly, nullable) NSString *title;  // 结果标题
@property (nonatomic, copy, readonly) NSArray<NSArray *> *rows;   // 结果行数组，格式 @[@[显示文本, 详情文本], ...]
@property (nonatomic, assign, readonly) NSInteger rowCount;       // 结果行数

- (instancetype)initInvalid;

- (instancetype)initWithTitle:(nullable NSString *)title
                        rows:(NSArray<NSArray *> *)rows;

/// 将行数组转换为查询面板格式
+ (NSArray<NSArray *> *)queryRowsFromTitle:(nullable NSString *)title
                                  details:(NSArray<NSArray *> *)details;

@end

/// U模式单位转换查询适配器
@interface UnitConversionQueryAdapter : NSObject

/// 获取全局适配器实例
+ (instancetype)sharedAdapter;

/// 检测并处理单位转换查询
/// 输入格式支持：
///   - uconv5kg        (5 kg转换)
///   - uconv2.6mp1     (2.6 MPa + 消防类别 1)
///   - uconv100rmb     (100 RMB转换)
///   - uconv5 / uconv5mi  (支持多输入)
///
/// @param input 原始查询输入
/// @return 查询结果，如果不是有效的单位转换输入则 isValid=NO
- (UnitConversionQueryResult *)processQuery:(NSString *)input;

/// 获取单位转换的使用说明
/// @param language 语言代码 (zh-Hans, zh-Hant, en, ja, ko)
/// @return 说明文本数组
+ (NSArray<NSString *> *)usageInstructionsForLanguage:(NSString *)language;

/// 获取支持的所有单位列表
/// 格式: @{category: @[units]}
- (NSDictionary<NSString *, NSArray<NSString *> *> *)supportedUnitsMap;

#pragma mark - Configuration

/// 设置配置的层高（米）
/// @param height 层高，默认 3.0
- (void)setConfiguredFloorHeight:(double)height;

/// 获取配置的层高
- (double)configuredFloorHeight;

/// 设置配置的消防压力类别
/// @param category 类别 1/2/3，默认 1
- (void)setConfiguredFireCategory:(NSInteger)category;

/// 获取配置的消防压力类别
- (NSInteger)configuredFireCategory;

/// 设置支持的语言
/// @param language 语言代码
- (void)setLanguage:(NSString *)language;

/// 获取当前语言
- (NSString *)currentLanguage;

#pragma mark - Internal (for testing)

/// 尝试从输入中提取数值和单位
/// 返回 @{@"value": @(num), @"unit": unitKey} 或 nil
- (nullable NSDictionary *)parseValueAndUnit:(NSString *)input;

/// 根据源单位获取推荐的目标转换单位
/// @param sourceUnit 源单位
/// @return 目标单位数组
- (NSArray<NSString *> *)recommendedTargetUnitsForSource:(NSString *)sourceUnit;

@end

NS_ASSUME_NONNULL_END
