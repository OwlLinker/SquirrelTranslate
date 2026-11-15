// unit_conversion_definitions.m
// 单位转换的统一定义实现

#import "unit_conversion_definitions.h"
#import "unit_parser.h"

// 前置声明
static void RegisterPressureUnits(UnitParser *parser);
static void RegisterLengthUnits(UnitParser *parser);
static void RegisterAreaUnits(UnitParser *parser);
static void RegisterVolumeUnits(UnitParser *parser);
static void RegisterMassUnits(UnitParser *parser);
static void RegisterTemperatureUnits(UnitParser *parser);
static void RegisterMagnitudeUnits(UnitParser *parser);
static void RegisterCurrencyUnits(UnitParser *parser);

// 压力单位常量定义
NSString * const kPressureUnitPa = @"pa";
NSString * const kPressureUnitKpa = @"kpa";
NSString * const kPressureUnitMpa = @"mpa";
NSString * const kPressureUnitBar = @"bar";
NSString * const kPressureUnitAtm = @"atm";
NSString * const kPressureUnitPsi = @"psi";
NSString * const kPressureUnitMmhg = @"mmhg";
NSString * const kPressureUnitMh2o = @"mh2o";
NSString * const kPressureUnitKgfcm2 = @"kgf/cm2";

// 长度单位常量定义
NSString * const kLengthUnitMeter = @"m";
NSString * const kLengthUnitKilometer = @"km";
NSString * const kLengthUnitCentimeter = @"cm";
NSString * const kLengthUnitMillimeter = @"mm";
NSString * const kLengthUnitMile = @"mi";
NSString * const kLengthUnitYard = @"yd";
NSString * const kLengthUnitFoot = @"ft";
NSString * const kLengthUnitInch = @"in";

// 面积单位常量定义
NSString * const kAreaUnitM2 = @"m2";
NSString * const kAreaUnitKm2 = @"km2";
NSString * const kAreaUnitCm2 = @"cm2";
NSString * const kAreaUnitMile2 = @"mi2";
NSString * const kAreaUnitYard2 = @"yd2";
NSString * const kAreaUnitFoot2 = @"ft2";
NSString * const kAreaUnitAcre = @"acre";
NSString * const kAreaUnitHectare = @"hectare";

// 体积单位常量定义
NSString * const kVolumeUnitM3 = @"m3";
NSString * const kVolumeUnitKm3 = @"km3";
NSString * const kVolumeUnitCm3 = @"cm3";
NSString * const kVolumeUnitLiter = @"l";
NSString * const kVolumeUnitMilliliter = @"ml";
NSString * const kVolumeUnitMile3 = @"mi3";
NSString * const kVolumeUnitYard3 = @"yd3";
NSString * const kVolumeUnitFoot3 = @"ft3";
NSString * const kVolumeUnitInch3 = @"in3";
NSString * const kVolumeUnitGallon = @"gal";
NSString * const kVolumeUnitBarrel = @"bbl";

// 质量单位常量定义
NSString * const kMassUnitKg = @"kg";
NSString * const kMassUnitGram = @"g";
NSString * const kMassUnitMilligram = @"mg";
NSString * const kMassUnitTon = @"t";
NSString * const kMassUnitPound = @"lb";
NSString * const kMassUnitOunce = @"oz";

// 温度单位常量定义
NSString * const kTemperatureUnitCelsius = @"c";
NSString * const kTemperatureUnitFahrenheit = @"f";
NSString * const kTemperatureUnitKelvin = @"k";

// 数量级常量定义
NSString * const kMagnitudeUnitThousand = @"k";
NSString * const kMagnitudeUnitMillion = @"m";
NSString * const kMagnitudeUnitBillion = @"b";
NSString * const kMagnitudeUnitTrillion = @"t";
NSString * const kMagnitudeUnitHundredMillion = @"yi";

// 货币单位常量定义
NSString * const kCurrencyUnitRMB = @"rmb";
NSString * const kCurrencyUnitUSD = @"usd";
NSString * const kCurrencyUnitEUR = @"eur";
NSString * const kCurrencyUnitJPY = @"jpy";
NSString * const kCurrencyUnitGBP = @"gbp";
NSString * const kCurrencyUnitHKD = @"hkd";
NSString * const kCurrencyUnitVND = @"vnd";

#pragma mark - Unit Registration

void RegisterAllUnitDefinitions(UnitParser *parser) {
  // 注册压力单位
  RegisterPressureUnits(parser);
  // 注册长度单位
  RegisterLengthUnits(parser);
  // 注册面积单位
  RegisterAreaUnits(parser);
  // 注册体积单位
  RegisterVolumeUnits(parser);
  // 注册质量单位
  RegisterMassUnits(parser);
  // 注册温度单位
  RegisterTemperatureUnits(parser);
  // 注册数量级
  RegisterMagnitudeUnits(parser);
  // 注册货币单位
  RegisterCurrencyUnits(parser);
}

#pragma mark - Pressure Units

static void RegisterPressureUnits(UnitParser *parser) {
  // Pa - 帕斯卡
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"pa" 
                                              symbol:@"Pa" 
                                        chineseName:@"帕" 
                                           category:UnitCategoryPressure 
                                        baseFactor:1.0]
            withAliases:@[@"Pa", @"PA", @"帕", @"帕斯卡"]];
  
  // kPa - 千帕
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"kpa" 
                                              symbol:@"kPa" 
                                        chineseName:@"千帕" 
                                           category:UnitCategoryPressure 
                                        baseFactor:1000.0]
            withAliases:@[@"kPa", @"KPA", @"kp", @"KP", @"千帕"]];
  
  // MPa - 兆帕
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"mpa" 
                                              symbol:@"MPa" 
                                        chineseName:@"兆帕" 
                                           category:UnitCategoryPressure 
                                        baseFactor:1000000.0]
            withAliases:@[@"MPa", @"MPA", @"mp", @"MP", @"兆帕"]];
  
  // bar - 巴
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"bar" 
                                              symbol:@"bar" 
                                        chineseName:@"巴" 
                                           category:UnitCategoryPressure 
                                        baseFactor:100000.0]
            withAliases:@[@"Bar", @"BAR", @"巴"]];
  
  // atm - 标准大气压
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"atm" 
                                              symbol:@"atm" 
                                        chineseName:@"标准大气压" 
                                           category:UnitCategoryPressure 
                                        baseFactor:101325.0]
            withAliases:@[@"Atm", @"ATM", @"气压"]];
  
  // psi - 磅力/平方英寸
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"psi" 
                                              symbol:@"psi" 
                                        chineseName:@"磅力/平方英寸" 
                                           category:UnitCategoryPressure 
                                        baseFactor:6894.757]
            withAliases:@[@"PSI", @"Psi"]];
  
  // mmHg - 毫米汞柱
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"mmhg" 
                                              symbol:@"mmHg" 
                                        chineseName:@"毫米汞柱" 
                                           category:UnitCategoryPressure 
                                        baseFactor:133.3224]
            withAliases:@[@"mmHg", @"mmHG", @"MMHG", @"毫米汞柱"]];
  
  // mH2O - 米水柱
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"mh2o" 
                                              symbol:@"mH₂O" 
                                        chineseName:@"米水柱" 
                                           category:UnitCategoryPressure 
                                        baseFactor:9806.65]
            withAliases:@[@"mH2O", @"mh2o", @"MH2O", @"m水柱", @"米水柱", @"水柱"]];
  
  // kgf/cm² - 公斤压力
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"kgf/cm2" 
                                              symbol:@"kgf/cm²" 
                                        chineseName:@"公斤压力" 
                                           category:UnitCategoryPressure 
                                        baseFactor:98066.5]
            withAliases:@[@"kgf/cm2", @"kgf/cm²", @"kg/cm2", @"kg/cm²", @"公斤压力"]];
}

#pragma mark - Length Units

static void RegisterLengthUnits(UnitParser *parser) {
  // 米
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"m" 
                                              symbol:@"m" 
                                        chineseName:@"米" 
                                           category:UnitCategoryLength 
                                        baseFactor:1.0]
            withAliases:@[@"M", @"米", @"公尺"]];
  
  // 公里
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"km" 
                                              symbol:@"km" 
                                        chineseName:@"公里" 
                                           category:UnitCategoryLength 
                                        baseFactor:1000.0]
            withAliases:@[@"KM", @"公里", @"千米"]];
  
  // 厘米
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"cm" 
                                              symbol:@"cm" 
                                        chineseName:@"厘米" 
                                           category:UnitCategoryLength 
                                        baseFactor:0.01]
            withAliases:@[@"CM", @"厘米", @"公分"]];
  
  // 毫米
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"mm" 
                                              symbol:@"mm" 
                                        chineseName:@"毫米" 
                                           category:UnitCategoryLength 
                                        baseFactor:0.001]
            withAliases:@[@"MM", @"毫米"]];
  
  // 英里
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"mi" 
                                              symbol:@"mi" 
                                        chineseName:@"英里" 
                                           category:UnitCategoryLength 
                                        baseFactor:1609.344]
            withAliases:@[@"MI", @"英里", @"mile"]];
  
  // 码
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"yd" 
                                              symbol:@"yd" 
                                        chineseName:@"码" 
                                           category:UnitCategoryLength 
                                        baseFactor:0.9144]
            withAliases:@[@"YD", @"码", @"yard"]];
  
  // 英尺
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"ft" 
                                              symbol:@"ft" 
                                        chineseName:@"英尺" 
                                           category:UnitCategoryLength 
                                        baseFactor:0.3048]
            withAliases:@[@"FT", @"英尺", @"foot"]];
  
  // 英寸
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"in" 
                                              symbol:@"in" 
                                        chineseName:@"英寸" 
                                           category:UnitCategoryLength 
                                        baseFactor:0.0254]
            withAliases:@[@"IN", @"英寸", @"inch"]];
}

#pragma mark - Area Units

static void RegisterAreaUnits(UnitParser *parser) {
  // 平方米
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"m2" 
                                              symbol:@"m²" 
                                        chineseName:@"平方米" 
                                           category:UnitCategoryArea 
                                        baseFactor:1.0]
            withAliases:@[@"m²", @"M2", @"M²", @"平方米", @"平米", @"pingfang"]];
  
  // 平方公里
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"km2" 
                                              symbol:@"km²" 
                                        chineseName:@"平方公里" 
                                           category:UnitCategoryArea 
                                        baseFactor:1000000.0]
            withAliases:@[@"km²", @"KM2", @"KM²", @"平方公里"]];
  
  // 平方厘米
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"cm2" 
                                              symbol:@"cm²" 
                                        chineseName:@"平方厘米" 
                                           category:UnitCategoryArea 
                                        baseFactor:0.0001]
            withAliases:@[@"cm²", @"CM2", @"CM²", @"平方厘米"]];
  
  // 英亩
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"acre" 
                                              symbol:@"acre" 
                                        chineseName:@"英亩" 
                                           category:UnitCategoryArea 
                                        baseFactor:4046.856]
            withAliases:@[@"Acre", @"ACRE", @"英亩"]];
  
  // 公顷
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"hectare" 
                                              symbol:@"ha" 
                                        chineseName:@"公顷" 
                                           category:UnitCategoryArea 
                                        baseFactor:10000.0]
            withAliases:@[@"ha", @"HA", @"Ha", @"公顷", @"hectare"]];
  
  // 平方英里
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"mi2" 
                                              symbol:@"mi²" 
                                        chineseName:@"平方英里" 
                                           category:UnitCategoryArea 
                                        baseFactor:2589988.0]
            withAliases:@[@"mi²", @"MI2", @"MI²", @"平方英里"]];
  
  // 平方码
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"yd2" 
                                              symbol:@"yd²" 
                                        chineseName:@"平方码" 
                                           category:UnitCategoryArea 
                                        baseFactor:0.83612]
            withAliases:@[@"yd²", @"YD2", @"YD²", @"平方码"]];
  
  // 平方英尺
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"ft2" 
                                              symbol:@"ft²" 
                                        chineseName:@"平方英尺" 
                                           category:UnitCategoryArea 
                                        baseFactor:0.09290304]
            withAliases:@[@"ft²", @"FT2", @"FT²", @"平方英尺"]];
}

#pragma mark - Volume Units

static void RegisterVolumeUnits(UnitParser *parser) {
  // 立方米
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"m3" 
                                              symbol:@"m³" 
                                        chineseName:@"立方米" 
                                           category:UnitCategoryVolume 
                                        baseFactor:1.0]
            withAliases:@[@"m³", @"M3", @"M³", @"立方米", @"lifang"]];
  
  // 升
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"l" 
                                              symbol:@"L" 
                                        chineseName:@"升" 
                                           category:UnitCategoryVolume 
                                        baseFactor:0.001]
            withAliases:@[@"L", @"升", @"l"]];
  
  // 毫升
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"ml" 
                                              symbol:@"mL" 
                                        chineseName:@"毫升" 
                                           category:UnitCategoryVolume 
                                        baseFactor:0.000001]
            withAliases:@[@"mL", @"ML", @"ml", @"毫升"]];
  
  // 立方厘米
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"cm3" 
                                              symbol:@"cm³" 
                                        chineseName:@"立方厘米" 
                                           category:UnitCategoryVolume 
                                        baseFactor:0.000001]
            withAliases:@[@"cm³", @"CM3", @"CM³", @"立方厘米", @"cc", @"CC"]];
  
  // 立方公里
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"km3" 
                                              symbol:@"km³" 
                                        chineseName:@"立方公里" 
                                           category:UnitCategoryVolume 
                                        baseFactor:1000000000.0]
            withAliases:@[@"km³", @"KM3", @"KM³", @"立方公里"]];
  
  // 立方英里
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"mi3" 
                                              symbol:@"mi³" 
                                        chineseName:@"立方英里" 
                                           category:UnitCategoryVolume 
                                        baseFactor:4168181825.0]
            withAliases:@[@"mi³", @"MI3", @"MI³", @"立方英里"]];
  
  // 立方码
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"yd3" 
                                              symbol:@"yd³" 
                                        chineseName:@"立方码" 
                                           category:UnitCategoryVolume 
                                        baseFactor:0.764555]
            withAliases:@[@"yd³", @"YD3", @"YD³", @"立方码"]];
  
  // 立方英尺
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"ft3" 
                                              symbol:@"ft³" 
                                        chineseName:@"立方英尺" 
                                           category:UnitCategoryVolume 
                                        baseFactor:0.0283168]
            withAliases:@[@"ft³", @"FT3", @"FT³", @"立方英尺"]];
  
  // 立方英寸
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"in3" 
                                              symbol:@"in³" 
                                        chineseName:@"立方英寸" 
                                           category:UnitCategoryVolume 
                                        baseFactor:0.0000163871]
            withAliases:@[@"in³", @"IN3", @"IN³", @"立方英寸"]];
  
  // 加仑
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"gal" 
                                              symbol:@"gal" 
                                        chineseName:@"加仑" 
                                           category:UnitCategoryVolume 
                                        baseFactor:0.003785]
            withAliases:@[@"Gal", @"GAL", @"加仑", @"gallon"]];
  
  // 桶
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"bbl" 
                                              symbol:@"bbl" 
                                        chineseName:@"桶" 
                                           category:UnitCategoryVolume 
                                        baseFactor:0.158987]
            withAliases:@[@"Bbl", @"BBL", @"桶", @"barrel"]];
}

#pragma mark - Mass Units

static void RegisterMassUnits(UnitParser *parser) {
  // 公斤
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"kg" 
                                              symbol:@"kg" 
                                        chineseName:@"公斤" 
                                           category:UnitCategoryMass 
                                        baseFactor:1.0]
            withAliases:@[@"KG", @"公斤", @"千克"]];
  
  // 克
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"g" 
                                              symbol:@"g" 
                                        chineseName:@"克" 
                                           category:UnitCategoryMass 
                                        baseFactor:0.001]
            withAliases:@[@"G", @"克"]];
  
  // 毫克
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"mg" 
                                              symbol:@"mg" 
                                        chineseName:@"毫克" 
                                           category:UnitCategoryMass 
                                        baseFactor:0.000001]
            withAliases:@[@"MG", @"毫克"]];
  
  // 吨
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"t" 
                                              symbol:@"t" 
                                        chineseName:@"吨" 
                                           category:UnitCategoryMass 
                                        baseFactor:1000.0]
            withAliases:@[@"T", @"吨"]];
  
  // 磅
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"lb" 
                                              symbol:@"lb" 
                                        chineseName:@"磅" 
                                           category:UnitCategoryMass 
                                        baseFactor:0.453592]
            withAliases:@[@"LB", @"磅", @"pounds", @"pound"]];
  
  // 盎司
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"oz" 
                                              symbol:@"oz" 
                                        chineseName:@"盎司" 
                                           category:UnitCategoryMass 
                                        baseFactor:0.0283495]
            withAliases:@[@"OZ", @"盎司", @"ounce"]];
}

#pragma mark - Temperature Units

static void RegisterTemperatureUnits(UnitParser *parser) {
  // 摄氏度
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"c" 
                                              symbol:@"°C" 
                                        chineseName:@"摄氏度" 
                                           category:UnitCategoryTemperature 
                                        baseFactor:1.0]
            withAliases:@[@"C", @"摄氏度", @"摄氏", @"°C"]];
  
  // 华氏度
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"f" 
                                              symbol:@"°F" 
                                        chineseName:@"华氏度" 
                                           category:UnitCategoryTemperature 
                                        baseFactor:1.0]
            withAliases:@[@"F", @"华氏度", @"华氏", @"°F"]];
  
  // 开尔文
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"k" 
                                              symbol:@"K" 
                                        chineseName:@"开尔文" 
                                           category:UnitCategoryTemperature 
                                        baseFactor:1.0]
            withAliases:@[@"K", @"开尔文", @"kelvin"]];
}

#pragma mark - Magnitude Units

static void RegisterMagnitudeUnits(UnitParser *parser) {
  // 千 (K)
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"k" 
                                              symbol:@"K" 
                                        chineseName:@"千" 
                                           category:UnitCategoryMagnitude 
                                        baseFactor:1000.0]
            withAliases:@[@"K", @"千"]];
  
  // 百万 (M)
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"m" 
                                              symbol:@"M" 
                                        chineseName:@"百万" 
                                           category:UnitCategoryMagnitude 
                                        baseFactor:1000000.0]
            withAliases:@[@"M", @"百万"]];
  
  // 十亿 (B)
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"b" 
                                              symbol:@"B" 
                                        chineseName:@"十亿" 
                                           category:UnitCategoryMagnitude 
                                        baseFactor:1000000000.0]
            withAliases:@[@"B", @"十亿", @"billion"]];
  
  // 万亿 (T)
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"t" 
                                              symbol:@"T" 
                                        chineseName:@"万亿" 
                                           category:UnitCategoryMagnitude 
                                        baseFactor:1000000000000.0]
            withAliases:@[@"T", @"万亿", @"trillion"]];
  
  // 亿 (特殊，仅用于显示 B 的中文)
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"yi" 
                                              symbol:@"" 
                                        chineseName:@"亿" 
                                           category:UnitCategoryMagnitude 
                                        baseFactor:100000000.0]
            withAliases:@[@"亿", @"yi"]];
}

#pragma mark - Currency Units

static void RegisterCurrencyUnits(UnitParser *parser) {
  // 人民币
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"rmb" 
                                              symbol:@"¥" 
                                        chineseName:@"人民币" 
                                           category:UnitCategoryCurrency 
                                        baseFactor:1.0]
            withAliases:@[@"RMB", @"人民币", @"cny", @"CNY", @"¥"]];
  
  // 美元
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"usd" 
                                              symbol:@"$" 
                                        chineseName:@"美元" 
                                           category:UnitCategoryCurrency 
                                        baseFactor:1.0]
            withAliases:@[@"USD", @"美元", @"usa", @"USA", @"$"]];
  
  // 欧元
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"eur" 
                                              symbol:@"€" 
                                        chineseName:@"欧元" 
                                           category:UnitCategoryCurrency 
                                        baseFactor:1.0]
            withAliases:@[@"EUR", @"欧元", @"€"]];
  
  // 日元
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"jpy" 
                                              symbol:@"¥" 
                                        chineseName:@"日元" 
                                           category:UnitCategoryCurrency 
                                        baseFactor:1.0]
            withAliases:@[@"JPY", @"日元", @"jp", @"JP"]];
  
  // 英镑
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"gbp" 
                                              symbol:@"£" 
                                        chineseName:@"英镑" 
                                           category:UnitCategoryCurrency 
                                        baseFactor:1.0]
            withAliases:@[@"GBP", @"英镑", @"uk", @"UK", @"£"]];
  
  // 港币
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"hkd" 
                                              symbol:@"HK$" 
                                        chineseName:@"港币" 
                                           category:UnitCategoryCurrency 
                                        baseFactor:1.0]
            withAliases:@[@"HKD", @"港币", @"hk", @"HK"]];
  
  // 越南盾
  [parser registerUnit:[[UnitInfo alloc] initWithKey:@"vnd" 
                                              symbol:@"₫" 
                                        chineseName:@"越南盾" 
                                           category:UnitCategoryCurrency 
                                        baseFactor:1.0]
            withAliases:@[@"VND", @"越南盾", @"越南", @"vn", @"VN", @"₫"]];
}
