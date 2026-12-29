//
//  MKLoRaAlarmFunctionPageProtocol.h
//  MKLoRaCommonModule
//
//  Created by aa on 2026/11/18.
//

#import <UIKit/UIKit.h>
#import "Pages/AlertAlarmSettingsPage/Protocol/MKLoRaAlertAlarmSettingsPageProtocol.h"
#import "Pages/SosAlarmSettingsPage/Protocol/MKLoRaSosAlarmSettingsPageProtocol.h"

NS_ASSUME_NONNULL_BEGIN

@protocol MKLoRaAlarmFunctionPageProtocol <NSObject>

/// 0:No  1:Alert  2:SOS
@property (nonatomic, assign)NSInteger alarmType;

@property (nonatomic, copy)NSString *exitTime;

- (void)readDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

- (void)configDataWithSucBlock:(void (^)(void))sucBlock failedBlock:(void (^)(NSError *error))failedBlock;

@optional

/// Alert Alarm Settings 子页的数据源，不实现时子页无数据
@property (nonatomic, strong, nullable) id <MKLoRaAlertAlarmSettingsPageProtocol> alertAlarmSettingsProtocol;

/// SOS Alarm Settings 子页的数据源，不实现时子页无数据
@property (nonatomic, strong, nullable) id <MKLoRaSosAlarmSettingsPageProtocol> sosAlarmSettingsProtocol;

/// Alarm Type 下拉列表，不实现时使用默认列表
@property (nonatomic, copy)NSArray<NSString *> *alarmTypeDataList;

/// 报警优先级，0:SOS报警优先 1:后续报警优先 2:当前报警优先，不实现时不展示
@property (nonatomic, assign)NSInteger priority;

/// 报警优先级下拉列表，不实现时使用默认列表
@property (nonatomic, copy)NSArray<NSString *> *priorityDataList;

/// 是否隐藏Exit Alarm Type(退出报警按键时长)设置项，不实现时展示
- (BOOL)alarmFunctionPageHideExitTime;

/// 自定义Alert Alarm Settings页面，实现后优先使用该页面
- (nullable UIViewController *)alertAlarmSettingsPageController;

/// 自定义SOS Alarm Settings页面，实现后优先使用该页面
- (nullable UIViewController *)sosAlarmSettingsPageController;

@end

NS_ASSUME_NONNULL_END
