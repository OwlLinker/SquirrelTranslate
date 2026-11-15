// unit_conversion_definitions.h
// 单位转换的统一定义
// 收集所有已支持的单位及别名

#import <Foundation/Foundation.h>
#import "unit_parser.h"

NS_ASSUME_NONNULL_BEGIN

/// 单位定义初始化函数
/// 调用此函数来注册所有支持的单位到 UnitParser
void RegisterAllUnitDefinitions(UnitParser *parser);

// 压力单位常量
extern NSString * const kPressureUnitPa;
extern NSString * const kPressureUnitKpa;
extern NSString * const kPressureUnitMpa;
extern NSString * const kPressureUnitBar;
extern NSString * const kPressureUnitAtm;
extern NSString * const kPressureUnitPsi;
extern NSString * const kPressureUnitMmhg;
extern NSString * const kPressureUnitMh2o;
extern NSString * const kPressureUnitKgfcm2;

// 长度单位常量
extern NSString * const kLengthUnitMeter;
extern NSString * const kLengthUnitKilometer;
extern NSString * const kLengthUnitCentimeter;
extern NSString * const kLengthUnitMillimeter;
extern NSString * const kLengthUnitMile;
extern NSString * const kLengthUnitYard;
extern NSString * const kLengthUnitFoot;
extern NSString * const kLengthUnitInch;

// 面积单位常量
extern NSString * const kAreaUnitM2;
extern NSString * const kAreaUnitKm2;
extern NSString * const kAreaUnitCm2;
extern NSString * const kAreaUnitMile2;
extern NSString * const kAreaUnitYard2;
extern NSString * const kAreaUnitFoot2;
extern NSString * const kAreaUnitAcre;
extern NSString * const kAreaUnitHectare;

// 体积单位常量
extern NSString * const kVolumeUnitM3;
extern NSString * const kVolumeUnitKm3;
extern NSString * const kVolumeUnitCm3;
extern NSString * const kVolumeUnitLiter;
extern NSString * const kVolumeUnitMilliliter;
extern NSString * const kVolumeUnitMile3;
extern NSString * const kVolumeUnitYard3;
extern NSString * const kVolumeUnitFoot3;
extern NSString * const kVolumeUnitInch3;
extern NSString * const kVolumeUnitGallon;
extern NSString * const kVolumeUnitBarrel;

// 质量单位常量
extern NSString * const kMassUnitKg;
extern NSString * const kMassUnitGram;
extern NSString * const kMassUnitMilligram;
extern NSString * const kMassUnitTon;
extern NSString * const kMassUnitPound;
extern NSString * const kMassUnitOunce;

// 温度单位常量（特殊处理，有偏移）
extern NSString * const kTemperatureUnitCelsius;
extern NSString * const kTemperatureUnitFahrenheit;
extern NSString * const kTemperatureUnitKelvin;

// 数量级常量
extern NSString * const kMagnitudeUnitThousand;  // K
extern NSString * const kMagnitudeUnitMillion;   // M
extern NSString * const kMagnitudeUnitBillion;   // B (十亿)
extern NSString * const kMagnitudeUnitTrillion;  // T (万亿)
extern NSString * const kMagnitudeUnitHundredMillion; // (亿)

// 货币单位常量
extern NSString * const kCurrencyUnitRMB;
extern NSString * const kCurrencyUnitUSD;
extern NSString * const kCurrencyUnitEUR;
extern NSString * const kCurrencyUnitJPY;
extern NSString * const kCurrencyUnitGBP;
extern NSString * const kCurrencyUnitHKD;
extern NSString * const kCurrencyUnitVND;

NS_ASSUME_NONNULL_END
