// unit_parser.h
// 统一的单位识别解析框架
// 支持：压力、面积、体积、数量级、货币等
// 功能：单位识别、别名解析、输入规范化

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 单位类别枚举
typedef NS_ENUM(NSInteger, UnitCategory) {
  UnitCategoryUnknown = 0,     // 未知
  UnitCategoryPressure = 1,    // 压力
  UnitCategoryLength = 2,      // 长度
  UnitCategoryArea = 3,        // 面积
  UnitCategoryVolume = 4,      // 体积
  UnitCategoryMass = 5,        // 质量
  UnitCategoryTemperature = 6, // 温度
  UnitCategoryMagnitude = 7,   // 数量级 (K/M/B/T)
  UnitCategoryCurrency = 8,    // 货币
};

/// 单位定义信息
@interface UnitInfo : NSObject
@property (nonatomic, copy, readonly) NSString *standardKey;     // 标准单位键（小写）
@property (nonatomic, copy, readonly) NSString *displaySymbol;   // 显示符号
@property (nonatomic, copy, readonly) NSString *chineseName;     // 中文名称
@property (nonatomic, assign, readonly) UnitCategory category;   // 单位类别
@property (nonatomic, assign, readonly) double baseFactorOrValue; // 转换因子
@property (nonatomic, copy, readonly, nullable) NSString *description; // 单位描述

- (instancetype)initWithKey:(NSString *)key
                    symbol:(NSString *)symbol
              chineseName:(NSString *)name
                 category:(UnitCategory)category
              baseFactor:(double)factor;

@end

/// 解析结果
@interface ParsedUnit : NSObject
@property (nonatomic, assign) BOOL isValid;           // 是否有效
@property (nonatomic, copy, readonly) NSString *originalInput;   // 原始输入
@property (nonatomic, copy, readonly) NSString *normalizedUnit;  // 规范化后的单位
@property (nonatomic, strong, readonly) UnitInfo *unitInfo;      // 单位信息
@property (nonatomic, copy, readonly, nullable) NSString *reason; // 失败原因

- (instancetype)initWithOriginal:(NSString *)original
                      normalized:(NSString *)normalized
                        unitInfo:(UnitInfo *)info;

- (instancetype)initFailureWithOriginal:(NSString *)original
                                reason:(NSString *)reason;

@end

/// 单位识别和解析主类
@interface UnitParser : NSObject

/// 获取全局单位解析器实例
+ (instancetype)sharedParser;

/// 注册单位定义
/// @param unitInfo 单位信息
/// @param aliases 别名数组（可选）
- (void)registerUnit:(UnitInfo *)unitInfo withAliases:(nullable NSArray<NSString *> *)aliases;

/// 解析单位输入
/// @param input 输入字符串
/// @return 解析结果
- (ParsedUnit *)parseUnit:(NSString *)input;

/// 获取指定类别的所有单位
/// @param category 单位类别
/// @return 单位信息数组
- (NSArray<UnitInfo *> *)unitsInCategory:(UnitCategory)category;

/// 检查单位是否属于某个类别
/// @param unitKey 单位键
/// @param category 类别
/// @return 是否属于
- (BOOL)unit:(NSString *)unitKey belongsToCategory:(UnitCategory)category;

/// 获取单位的所有别名（包括标准名）
/// @param unitKey 单位键
/// @return 别名数组
- (NSArray<NSString *> *)aliasesForUnit:(NSString *)unitKey;

/// 查找单位信息
/// @param key 单位键或别名
/// @return 单位信息（nil 表示未找到）
- (nullable UnitInfo *)unitInfoForKey:(NSString *)key;

/// 规范化输入字符串
/// 去除空格、大小写转换等
/// @param input 原始输入
/// @return 规范化后的字符串
- (NSString *)normalizeInput:(NSString *)input;

/// 获取类别的中文名称
/// @param category 单位类别
/// @return 中文名称
+ (NSString *)chineseNameForCategory:(UnitCategory)category;

/// 获取已注册的单位总数
- (NSInteger)totalUnitCount;

@end

NS_ASSUME_NONNULL_END
