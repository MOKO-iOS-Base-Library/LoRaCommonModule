//
//  MKLoRaAlertAlarmSettingsController.m
//  MKLoRaCommonModule
//
//  Created by aa on 2026/11/18.
//

#import "MKLoRaAlertAlarmSettingsController.h"

#import "Masonry.h"

#import "MLInputDodger.h"

#import "MKMacroDefines.h"
#import "MKBaseTableView.h"
#import "UIView+MKAdd.h"

#import "MKHudManager.h"
#import "MKTextButtonCell.h"
#import "MKTextSwitchCell.h"
#import "MKTextFieldCell.h"
#import "MKTableSectionLineHeader.h"

@interface MKLoRaAlertAlarmSettingsController ()<UITableViewDelegate,
UITableViewDataSource,
MKTextButtonCellDelegate,
MKTextFieldCellDelegate,
mk_textSwitchCellDelegate>

@property (nonatomic, strong)MKBaseTableView *tableView;

@property (nonatomic, strong)NSMutableArray *section0List;

@property (nonatomic, strong)NSMutableArray *section1List;

@property (nonatomic, strong)NSMutableArray *section2List;

@property (nonatomic, strong)NSMutableArray *headerList;

@end

@implementation MKLoRaAlertAlarmSettingsController

- (void)dealloc {
    NSLog(@"MKLoRaAlertAlarmSettingsController销毁");
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    self.view.shiftHeightAsDodgeViewForMLInputDodger = 50.0f;
    [self.view registerAsDodgeViewForMLInputDodgerWithOriginalY:self.view.frame.origin.y];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self loadSubViews];
    [self readDataFromDevice];
}

#pragma mark - super method
- (void)rightButtonMethod {
    [self saveParamsToDevice];
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44.f;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (section == 1) {
        //没有需要输入的参数时不展示该分段
        return (self.section1List.count ? 10.f : 0.f);
    }
    return 10.f;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    MKTableSectionLineHeader *headerView = [MKTableSectionLineHeader initHeaderViewWithTableView:tableView];
    headerView.headerModel = self.headerList[section];
    return headerView;
}

#pragma mark - UITableViewDataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.headerList.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return self.section0List.count;
    }
    if (section == 1) {
        return self.section1List.count;
    }
    if (section == 2) {
        return self.section2List.count;
    }
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        MKTextButtonCell *cell = [MKTextButtonCell initCellWithTableView:tableView];
        cell.dataModel = self.section0List[indexPath.row];
        cell.delegate = self;
        return cell;
    }
    if (indexPath.section == 1) {
        MKTextFieldCell *cell = [MKTextFieldCell initCellWithTableView:tableView];
        cell.dataModel = self.section1List[indexPath.row];
        cell.delegate = self;
        return cell;
    }
    MKTextSwitchCell *cell = [MKTextSwitchCell initCellWithTableView:tableView];
    cell.dataModel = self.section2List[indexPath.row];
    cell.delegate = self;
    return cell;
}

#pragma mark - MKTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
/// @param index 当前cell所在的index
/// @param dataListIndex 点击按钮选中的dataList里面的index
/// @param value dataList[dataListIndex]
- (void)mk_loraTextButtonCellSelected:(NSInteger)index
                        dataListIndex:(NSInteger)dataListIndex
                                value:(NSString *)value {
    if (index == 0) {
        //Trigger Mode
        MKTextButtonCellModel *cellModel = self.section0List[0];
        cellModel.dataListIndex = dataListIndex;
        self.protocol.mode = dataListIndex;
        return;
    }
    if (index == 1) {
        //Positioning Strategy
        MKTextButtonCellModel *cellModel = self.section0List[1];
        cellModel.dataListIndex = dataListIndex;
        self.protocol.strategy = dataListIndex;
        return;
    }
    if (index == 2) {
        //End Method
        MKTextButtonCellModel *cellModel = self.section0List[2];
        cellModel.dataListIndex = dataListIndex;
        self.protocol.endMethod = dataListIndex;
        //结束方式变化后需要展示对应结束方式下面的参数
        [self.section1List removeAllObjects];
        [self loadSection1Datas];
        [self.tableView reloadData];
        return;
    }
    if (index == 3) {
        //Buzzer
        MKTextButtonCellModel *cellModel = self.section0List[3];
        cellModel.dataListIndex = dataListIndex;
        self.protocol.buzzer = dataListIndex;
        return;
    }
}

#pragma mark - MKTextFieldCellDelegate
/// textField内容发送改变时的回调事件
/// @param index 当前cell所在的index
/// @param value 当前textField的值
- (void)mk_deviceTextCellValueChanged:(NSInteger)index textValue:(NSString *)value {
    if (index == 0) {
        //Report Interval
        MKTextFieldCellModel *cellModel = [self textCellModelWithIndex:index];
        cellModel.textFieldValue = value;
        self.protocol.interval = value;
        return;
    }
    if (index == 1) {
        //Number of Fix
        MKTextFieldCellModel *cellModel = [self textCellModelWithIndex:index];
        cellModel.textFieldValue = value;
        self.protocol.fixCount = value;
        return;
    }
    if (index == 2) {
        //Fix Interval
        MKTextFieldCellModel *cellModel = [self textCellModelWithIndex:index];
        cellModel.textFieldValue = value;
        self.protocol.fixIntervalByCount = value;
        return;
    }
    if (index == 3) {
        //Fix Timeout
        MKTextFieldCellModel *cellModel = [self textCellModelWithIndex:index];
        cellModel.textFieldValue = value;
        self.protocol.timeoutByDuration = value;
        return;
    }
    if (index == 4) {
        //Fix Interval
        MKTextFieldCellModel *cellModel = [self textCellModelWithIndex:index];
        cellModel.textFieldValue = value;
        self.protocol.fixIntervalByDuration = value;
        return;
    }
    if (index == 5) {
        //Motor Intensity
        MKTextFieldCellModel *cellModel = [self textCellModelWithIndex:index];
        cellModel.textFieldValue = value;
        self.protocol.motorIntensity = value;
        return;
    }
}

#pragma mark - mk_textSwitchCellDelegate
/// 开关状态发生改变了
/// @param isOn 当前开关状态
/// @param index 当前cell所在的index
- (void)mk_textSwitchCellStatusChanged:(BOOL)isOn index:(NSInteger)index {
    if (index == 0) {
        //Notify Event On Alert Start
        self.protocol.start = isOn;
        MKTextSwitchCellModel *cellModel = self.section2List[0];
        cellModel.isOn = isOn;
        return;
    }
    if (index == 1) {
        //Notify Event On Alert End
        self.protocol.end = isOn;
        MKTextSwitchCellModel *cellModel = self.section2List[1];
        cellModel.isOn = isOn;
        return;
    }
}

#pragma mark - interface
- (void)readDataFromDevice {
    [[MKHudManager share] showHUDWithTitle:@"Reading..." inView:self.view isPenetration:NO];
    @weakify(self);
    [self.protocol readDataWithSucBlock:^{
        @strongify(self);
        [[MKHudManager share] hide];
        [self loadSectionDatas];
    } failedBlock:^(NSError * _Nonnull error) {
        @strongify(self);
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

- (void)saveParamsToDevice {
    [[MKHudManager share] showHUDWithTitle:@"Config..." inView:self.view isPenetration:NO];
    @weakify(self);
    [self.protocol configDataWithSucBlock:^{
        @strongify(self);
        [[MKHudManager share] hide];
        [self.view showCentralToast:@"Success"];
    } failedBlock:^(NSError * _Nonnull error) {
        @strongify(self);
        [[MKHudManager share] hide];
        [self.view showCentralToast:error.userInfo[@"errorInfo"]];
    }];
}

#pragma mark - loadSections
- (void)loadSectionDatas {
    [self loadSection0Datas];
    [self loadSection1Datas];
    [self loadSection2Datas];
    
    for (NSInteger i = 0;i < 3;i ++){
        MKTableSectionLineHeaderModel *headerModel = [[MKTableSectionLineHeaderModel alloc] init];
        [self.headerList addObject:headerModel];
    }
    
    [self.tableView reloadData];
}

- (void)loadSection0Datas {
    MKTextButtonCellModel *cellModel1 = [[MKTextButtonCellModel alloc] init];
    cellModel1.index = 0;
    cellModel1.msg = @"Trigger Mode";
    cellModel1.dataList = [self triggerModeDataList];
    cellModel1.dataListIndex = self.protocol.mode;
    [self.section0List addObject:cellModel1];
    
    MKTextButtonCellModel *cellModel2 = [[MKTextButtonCellModel alloc] init];
    cellModel2.index = 1;
    cellModel2.msg = @"Positioning Strategy";
    cellModel2.dataList = [self positioningStrategyDataList];
    cellModel2.dataListIndex = self.protocol.strategy;
    [self.section0List addObject:cellModel2];
    
    if ([self.protocol respondsToSelector:@selector(endMethod)]) {
        MKTextButtonCellModel *cellModel3 = [[MKTextButtonCellModel alloc] init];
        cellModel3.index = 2;
        cellModel3.msg = @"End Method";
        cellModel3.dataList = [self endMethodDataList];
        cellModel3.dataListIndex = self.protocol.endMethod;
        [self.section0List addObject:cellModel3];
    }
    
    if ([self.protocol respondsToSelector:@selector(buzzer)]) {
        MKTextButtonCellModel *cellModel4 = [[MKTextButtonCellModel alloc] init];
        cellModel4.index = 3;
        cellModel4.msg = @"Buzzer";
        cellModel4.dataList = [self buzzerDataList];
        cellModel4.dataListIndex = self.protocol.buzzer;
        [self.section0List addObject:cellModel4];
    }
}

- (void)loadSection1Datas {
    if (![self.protocol respondsToSelector:@selector(interval)]) {
        return;
    }
    NSInteger endMethod = 0;
    if ([self.protocol respondsToSelector:@selector(endMethod)]) {
        endMethod = self.protocol.endMethod;
    }
    if (endMethod == 1) {
        //按次数结束
        MKTextFieldCellModel *cellModel1 = [[MKTextFieldCellModel alloc] init];
        cellModel1.index = 1;
        cellModel1.msg = @"Number of Fix";
        cellModel1.textPlaceholder = @"1~255";
        cellModel1.textFieldType = mk_realNumberOnly;
        cellModel1.textFieldValue = self.protocol.fixCount;
        cellModel1.maxLength = 3;
        [self.section1List addObject:cellModel1];
        
        MKTextFieldCellModel *cellModel2 = [[MKTextFieldCellModel alloc] init];
        cellModel2.index = 2;
        cellModel2.msg = @"Fix Interval";
        cellModel2.textPlaceholder = @"10~600";
        cellModel2.textFieldType = mk_realNumberOnly;
        cellModel2.textFieldValue = self.protocol.fixIntervalByCount;
        cellModel2.maxLength = 3;
        cellModel2.unit = @"s";
        [self.section1List addObject:cellModel2];
    }else if (endMethod == 2) {
        //按时长结束
        MKTextFieldCellModel *cellModel1 = [[MKTextFieldCellModel alloc] init];
        cellModel1.index = 3;
        cellModel1.msg = @"Fix Timeout";
        cellModel1.textPlaceholder = @"10~65535";
        cellModel1.textFieldType = mk_realNumberOnly;
        cellModel1.textFieldValue = self.protocol.timeoutByDuration;
        cellModel1.maxLength = 5;
        cellModel1.unit = @"s";
        [self.section1List addObject:cellModel1];
        
        MKTextFieldCellModel *cellModel2 = [[MKTextFieldCellModel alloc] init];
        cellModel2.index = 4;
        cellModel2.msg = @"Fix Interval";
        cellModel2.textPlaceholder = @"10~600";
        cellModel2.textFieldType = mk_realNumberOnly;
        cellModel2.textFieldValue = self.protocol.fixIntervalByDuration;
        cellModel2.maxLength = 3;
        cellModel2.unit = @"s";
        [self.section1List addObject:cellModel2];
    }else {
        //持续报警
        MKTextFieldCellModel *cellModel = [[MKTextFieldCellModel alloc] init];
        cellModel.index = 0;
        cellModel.msg = @"Report Interval";
        cellModel.textPlaceholder = @"10~600";
        cellModel.textFieldType = mk_realNumberOnly;
        cellModel.textFieldValue = self.protocol.interval;
        cellModel.maxLength = 3;
        cellModel.unit = @"s";
        [self.section1List addObject:cellModel];
    }
    
    if ([self.protocol respondsToSelector:@selector(motorIntensity)]) {
        MKTextFieldCellModel *cellModel = [[MKTextFieldCellModel alloc] init];
        cellModel.index = 5;
        cellModel.msg = @"Motor Intensity";
        cellModel.textPlaceholder = @"0~100";
        cellModel.textFieldType = mk_realNumberOnly;
        cellModel.textFieldValue = self.protocol.motorIntensity;
        cellModel.maxLength = 3;
        [self.section1List addObject:cellModel];
    }
}

- (void)loadSection2Datas {
    MKTextSwitchCellModel *cellModel1 = [[MKTextSwitchCellModel alloc] init];
    cellModel1.index = 0;
    cellModel1.msg = @"Notify Event On Alert Start";
    cellModel1.isOn = self.protocol.start;
    [self.section2List addObject:cellModel1];
    
    MKTextSwitchCellModel *cellModel2 = [[MKTextSwitchCellModel alloc] init];
    cellModel2.index = 1;
    cellModel2.msg = @"Notify Event On Alert End";
    cellModel2.isOn = self.protocol.end;
    [self.section2List addObject:cellModel2];
}

#pragma mark - private method
- (MKTextFieldCellModel *)textCellModelWithIndex:(NSInteger)index {
    for (MKTextFieldCellModel *cellModel in self.section1List) {
        if (cellModel.index == index) {
            return cellModel;
        }
    }
    return nil;
}

#pragma mark - trigger mode
- (NSArray<NSString *> *)triggerModeDataList {
    if ([self.protocol respondsToSelector:@selector(triggerModeDataList)]) {
        NSArray<NSString *> *list = self.protocol.triggerModeDataList;
        if (list.count) {
            return list;
        }
    }
    return @[@"Single Click",@"Double Click",@"Long Press 1s",@"Long Press 2s",@"Long Press 3s"];
}

#pragma mark - positioning strategy
- (NSArray<NSString *> *)positioningStrategyDataList {
    if ([self.protocol respondsToSelector:@selector(strategyDataList)]) {
        NSArray<NSString *> *list = self.protocol.strategyDataList;
        if (list.count) {
            return list;
        }
    }
    return @[@"WIFI",@"BLE",@"GPS",@"WIFI+GPS",@"BLE+GPS",@"WIFI+BLE",@"WIFI+BLE+GPS"];
}

#pragma mark - end method
- (NSArray<NSString *> *)endMethodDataList {
    if ([self.protocol respondsToSelector:@selector(endMethodDataList)]) {
        NSArray<NSString *> *list = self.protocol.endMethodDataList;
        if (list.count) {
            return list;
        }
    }
    return @[@"Continuous Alarm",@"End By Count",@"End By Duration"];
}

#pragma mark - buzzer
- (NSArray<NSString *> *)buzzerDataList {
    if ([self.protocol respondsToSelector:@selector(buzzerDataList)]) {
        NSArray<NSString *> *list = self.protocol.buzzerDataList;
        if (list.count) {
            return list;
        }
    }
    return @[@"No",@"Alarm",@"Normal"];
}

#pragma mark - UI
- (void)loadSubViews {
    self.defaultTitle = @"Alert Alarm Settings";
    [self.rightButton setImage:LOADICON(@"MKLoRaCommonModule", @"MKLoRaAlertAlarmSettingsController", @"mk_loraModule_loraDeviceMode_slotSaveIcon.png") forState:UIControlStateNormal];
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(0);
        make.right.mas_equalTo(0);
        make.top.equalTo(self.view).offset(kTopBarHeight);
        make.bottom.equalTo(self.view).offset(-kSafeAreaHeight);
    }];
}

#pragma mark - getter
- (MKBaseTableView *)tableView {
    if (!_tableView) {
        _tableView = [[MKBaseTableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.delegate = self;
        _tableView.dataSource = self;
    }
    return _tableView;
}

- (NSMutableArray *)section0List {
    if (!_section0List) {
        _section0List = [NSMutableArray array];
    }
    return _section0List;
}

- (NSMutableArray *)section1List {
    if (!_section1List) {
        _section1List = [NSMutableArray array];
    }
    return _section1List;
}

- (NSMutableArray *)section2List {
    if (!_section2List) {
        _section2List = [NSMutableArray array];
    }
    return _section2List;
}

- (NSMutableArray *)headerList {
    if (!_headerList) {
        _headerList = [NSMutableArray array];
    }
    return _headerList;
}

@end
