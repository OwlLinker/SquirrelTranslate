// magnitude_conversion.h
// 数量级单位转换 (K/M/亿/B/T)

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// 解析数量级输入
// 支持：K/k (千), M/m (百万), 亿 (一亿), B/b (十亿), T/t (万亿)
// 返回绝对值，或 NAN 表示单位不识别
double ParseMagnitudeInput(NSString *input, NSString * _Nullable * _Nullable outUnit);

// 格式化数量级值为指定单位的字符串
NSString * _Nullable FormatMagnitude(double value, NSString *targetUnit);

// 获取中文数量级表示
// 例如：2.7B → "27亿"
NSString * _Nullable GetChineseHundredMillionRepresentation(double billions);

NS_ASSUME_NONNULL_END
