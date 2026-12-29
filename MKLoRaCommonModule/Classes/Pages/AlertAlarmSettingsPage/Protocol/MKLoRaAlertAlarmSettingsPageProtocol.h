//
//  MKLoRaAlertAlarmSettingsPageProtocol.h
//  MKLoRaCommonModule
//
//  Created by aa on 2026/11/18.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol MKLoRaAlertAlarmSettingsPageProtocol <NSObject>

/// 0:Single Click  1:Double Click  2:Long Press 1s 3:Long Press 2s 4:Long Press 3s
@property (nonatomic, assign)NSInteger mode;

/// Positioning Strategy，索引对应 strategyDataList 中的可选项
@property (nonatomic, assign)NSInteger strategy;

@property (nonatomic, assign)BOOL start;

@property (nonatomic, assign)BOOL end;

- (void)readDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

- (void)configDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

@optional

/// Positioning Strategy 下拉列表，不实现时使用默认列表
@property (nonatomic, copy)NSArray<NSString *> *strategyDataList;

/// Trigger Mode 下拉列表，不实现时使用默认列表
@property (nonatomic, copy)NSArray<NSString *> *triggerModeDataList;

/// 持续报警下的定位上报间隔，单位秒，不实现时不展示
@property (nonatomic, copy)NSString *interval;

/// 报警结束方式，0:Continuous 1:By Count 2:By Duration，不实现时不展示
@property (nonatomic, assign)NSInteger endMethod;

/// 按次数结束下的定位次数，不实现时不展示
@property (nonatomic, copy)NSString *fixCount;

/// 按次数结束下的定位间隔，单位秒，不实现时不展示
@property (nonatomic, copy)NSString *fixIntervalByCount;

/// 按时长结束下的超时时长，单位秒，不实现时不展示
@property (nonatomic, copy)NSString *timeoutByDuration;

/// 按时长结束下的定位间隔，单位秒，不实现时不展示
@property (nonatomic, copy)NSString *fixIntervalByDuration;

/// 报警蜂鸣器声效，0:No 1:Alarm 2:Normal，不实现时不展示
@property (nonatomic, assign)NSInteger buzzer;

/// 报警马达震动强度，0~100，不实现时不展示
@property (nonatomic, copy)NSString *motorIntensity;

/// 报警结束方式下拉列表，不实现时使用默认列表
@property (nonatomic, copy)NSArray<NSString *> *endMethodDataList;

/// 蜂鸣器声效下拉列表，不实现时使用默认列表
@property (nonatomic, copy)NSArray<NSString *> *buzzerDataList;

@end

NS_ASSUME_NONNULL_END
