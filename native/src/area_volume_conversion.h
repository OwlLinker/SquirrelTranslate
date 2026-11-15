// area_volume_conversion.h
// 面积和体积单位转换，包含几何尺寸计算

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// 计算正方形的边长（从面积）
// 返回边长（米），或 NAN 表示错误
double SquareSideLengthFromArea(double squareMeters);

// 计算立方体的边长（从体积）
// 返回边长（米），或 NAN 表示错误
double CubeSideLengthFromVolume(double cubicMeters);

// 解析面积输入，返回平方米为单位的值
// 返回 NAN 表示单位不识别
double ParseAreaInput(NSString *input, NSString * _Nullable * _Nullable outUnit);

// 解析体积输入，返回立方米为单位的值
// 返回 NAN 表示单位不识别
double ParseVolumeInput(NSString *input, NSString * _Nullable * _Nullable outUnit);

// 格式化面积值为指定单位的字符串
NSString * _Nullable FormatArea(double squareMeters, NSString *targetUnit);

// 格式化体积值为指定单位的字符串
NSString * _Nullable FormatVolume(double cubicMeters, NSString *targetUnit);

NS_ASSUME_NONNULL_END
