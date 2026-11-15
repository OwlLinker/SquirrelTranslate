// pressure_conversion.h
// 优化的压力单位转换实现
// 完整支持：Pa, kPa, MPa, bar, atm, psi, mmHg, mH₂O
// 支持消防压力分类和层数估算

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// 消防压力类别
typedef NS_ENUM(NSInteger, FirePressureCategory) {
  FirePressureCategoryOther = 3,      // 其他建筑（默认）
  FirePressureCategoryClass1 = 1,     // 一类高层公共建筑
  FirePressureCategoryClass2 = 2,     // 二类高层公共建筑及多层公共建筑
};

// 压力单位定义
typedef struct {
  NSString *key;              // 输入识别用：小写单位名
  NSString *symbol;           // 符号：显示用
  NSString *chineseName;      // 中文名称
  double pascalFactor;        // 转换到帕的倍数
  BOOL needsFullFormat;       // 是否需要完整格式（如 kgf/cm²）
} PressureUnitDef;

// 压力单位总数
#define PRESSURE_UNIT_COUNT 9

// 所有支持的压力单位定义
extern const PressureUnitDef kPressureUnits[PRESSURE_UNIT_COUNT];

// 层数估算（根据压力和层高）
// 基础公式：层数 = 压力(Pa) / (层高m × 9806.65)
double EstimateFloors(double pressurePa, double floorHeightMeters);

// 消防层数估算（包含静压）
double EstimateFireFloors(double pressurePa, 
                          double floorHeightMeters,
                          FirePressureCategory category);

// 获取消防压力类别的静压参考值（单位：MPa）
double FireStaticPressureReferenceMPa(FirePressureCategory category);

// 获取消防类别的中文名称
NSString *FireCategoryChineseName(FirePressureCategory category);

// 解析压力输入，返回帕为单位的值
// 返回 NAN 表示单位不识别
double ParsePressureInput(NSString *input, NSString * _Nullable * _Nullable outUnit);

// 格式化压力值为指定单位的字符串
NSString *FormatPressure(double pascals, NSString *targetUnit);

NS_ASSUME_NONNULL_END
