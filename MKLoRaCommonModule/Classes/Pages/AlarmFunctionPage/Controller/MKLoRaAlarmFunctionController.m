//
//  MKLoRaAlarmFunctionController.m
//  MKLoRaCommonModule
//
//  Created by aa on 2026/11/18.
//

#import "MKLoRaAlarmFunctionController.h"

#import "Masonry.h"

#import "MLInputDodger.h"

#import "MKMacroDefines.h"
#import "MKBaseTableView.h"
#import "UIView+MKAdd.h"

#import "MKHudManager.h"
#import "MKTextButtonCell.h"
#import "MKNormalTextCell.h"

#import "Views/MKLoRaAlarmFunctionCell/MKLoRaAlarmFunctionCell.h"

#import "Pages/AlertAlarmSettingsPage/Controller/MKLoRaAlertAlarmSettingsController.h"
#import "Pages/SosAlarmSettingsPage/Controller/MKLoRaSosAlarmSettingsController.h"

@interface MKLoRaAlarmFunctionController ()<UITableViewDelegate,
UITableViewDataSource,
MKTextButtonCellDelegate,
MKLoRaAlarmFunctionCellDelegate>

@property (nonatomic, strong)MKBaseTableView *tableView;

@property (nonatomic, strong)NSMutableArray *section0List;

@property (nonatomic, strong)NSMutableArray *section1List;

@property (nonatomic, strong)NSMutableArray *section2List;

@end

@implementation MKLoRaAlarmFunctionController

- (void)dealloc {
    NSLog(@"MKLoRaAlarmFunctionController销毁");
}

- (void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    self.view.shiftHeightAsDodgeViewForMLInputDodger = 50.0f;
    [self.view registerAsDodgeViewForMLInputDodgerWithOriginalY:self.view.frame.origin.y];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self loadSubViews];
    [self readDatasFromDevice];
}

#pragma mark - super method
- (void)rightButtonMethod {
    [self saveDataToDevice];
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44.f;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 2 && indexPath.row == 0) {
        //Alert Alarm Settings
        UIViewController *vc = [self alertAlarmSettingsController];
        [self.navigationController pushViewController:vc animated:YES];
        return;
    }
    if (indexPath.section == 2 && indexPath.row == 1) {
        //SOS Alarm Settings
        UIViewController *vc = [self sosAlarmSettingsController];
        [self.navigationController pushViewController:vc animated:YES];
        return;
    }
}

#pragma mark - sub page
- (UIViewController *)alertAlarmSettingsController {
    if ([self.protocol respondsToSelector:@selector(alertAlarmSettingsPageController)]) {
        UIViewController *customVC = [self.protocol alertAlarmSettingsPageController];
        if (customVC) {
            return customVC;
        }
    }
    MKLoRaAlertAlarmSettingsController *vc = [[MKLoRaAlertAlarmSettingsController alloc] init];
    if ([self.protocol respondsToSelector:@selector(alertAlarmSettingsProtocol)]) {
        vc.protocol = self.protocol.alertAlarmSettingsProtocol;
    }
    return vc;
}

- (UIViewController *)sosAlarmSettingsController {
    if ([self.protocol respondsToSelector:@selector(sosAlarmSettingsPageController)]) {
        UIViewController *customVC = [self.protocol sosAlarmSettingsPageController];
        if (customVC) {
            return customVC;
        }
    }
    MKLoRaSosAlarmSettingsController *vc = [[MKLoRaSosAlarmSettingsController alloc] init];
    if ([self.protocol respondsToSelector:@selector(sosAlarmSettingsProtocol)]) {
        vc.protocol = self.protocol.sosAlarmSettingsProtocol;
    }
    return vc;
}

#pragma mark - UITableViewDataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 3;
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
        MKLoRaAlarmFunctionCell *cell = [MKLoRaAlarmFunctionCell initCellWithTableView:tableView];
        cell.dataModel = self.section1List[indexPath.row];
        cell.delegate = self;
        return cell;
    }
    
    MKNormalTextCell *cell = [MKNormalTextCell initCellWithTableView:tableView];
    cell.dataModel = self.section2List[indexPath.row];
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
        //Alarm Type
        MKTextButtonCellModel *cellModel = self.section0List[0];
        cellModel.dataListIndex = dataListIndex;
        self.protocol.alarmType = dataListIndex;
        return;
    }
    if (index == 1) {
        //Alarm Priority
        MKTextButtonCellModel *cellModel = self.section0List[1];
        cellModel.dataListIndex = dataListIndex;
        self.protocol.priority = dataListIndex;
        return;
    }
}

#pragma mark - MKLoRaAlarmFunctionCellDelegate
- (void)mk_loraModule_exitAlarmTypeChanged:(NSString *)value {
    self.protocol.exitTime = value;
    MKLoRaAlarmFunctionCellModel *cellModel = self.section1List[0];
    cellModel.exitTime = value;
}

#pragma mark - interface
- (void)readDatasFromDevice {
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

- (void)saveDataToDevice {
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
    
    [self.tableView reloadData];
}

- (void)loadSection0Datas {
    MKTextButtonCellModel *cellModel = [[MKTextButtonCellModel alloc] init];
    cellModel.index = 0;
    cellModel.msg = @"Alarm Type";
    cellModel.buttonLabelFont = MKFont(11.f);
    cellModel.dataList = [self alarmTypeDataList];
    cellModel.dataListIndex = self.protocol.alarmType;
    [self.section0List addObject:cellModel];
    
    if ([self.protocol respondsToSelector:@selector(priority)]) {
        MKTextButtonCellModel *priorityCellModel = [[MKTextButtonCellModel alloc] init];
        priorityCellModel.index = 1;
        priorityCellModel.msg = @"Alarm Priority";
        priorityCellModel.buttonLabelFont = MKFont(11.f);
        priorityCellModel.dataList = [self priorityDataList];
        priorityCellModel.dataListIndex = self.protocol.priority;
        [self.section0List addObject:priorityCellModel];
    }
}

- (void)loadSection1Datas {
    if ([self.protocol respondsToSelector:@selector(alarmFunctionPageHideExitTime)]
        && [self.protocol alarmFunctionPageHideExitTime]) {
        //不需要展示Exit Alarm Type
        return;
    }
    MKLoRaAlarmFunctionCellModel *cellModel = [[MKLoRaAlarmFunctionCellModel alloc] init];
    cellModel.exitTime = self.protocol.exitTime;
    [self.section1List addObject:cellModel];
}

- (void)loadSection2Datas {
    MKNormalTextCellModel *cellModel1 = [[MKNormalTextCellModel alloc] init];
    cellModel1.leftMsg = @"Alert Alarm Settings";
    cellModel1.showRightIcon = YES;
    [self.section2List addObject:cellModel1];
    
    MKNormalTextCellModel *cellModel2 = [[MKNormalTextCellModel alloc] init];
    cellModel2.leftMsg = @"SOS Alarm Settings";
    cellModel2.showRightIcon = YES;
    [self.section2List addObject:cellModel2];
}

#pragma mark - alarm type
- (NSArray<NSString *> *)alarmTypeDataList {
    if ([self.protocol respondsToSelector:@selector(alarmTypeDataList)]) {
        NSArray<NSString *> *list = self.protocol.alarmTypeDataList;
        if (list.count) {
            return list;
        }
    }
    return @[@"NO",@"Alert",@"SOS"];
}

#pragma mark - alarm priority
- (NSArray<NSString *> *)priorityDataList {
    if ([self.protocol respondsToSelector:@selector(priorityDataList)]) {
        NSArray<NSString *> *list = self.protocol.priorityDataList;
        if (list.count) {
            return list;
        }
    }
    return @[@"SOS Alarm First",@"Subsequent Alarm First",@"Current Alarm First"];
}

#pragma mark - UI
- (void)loadSubViews {
    self.defaultTitle = @"Alarm Function";
    [self.rightButton setImage:LOADICON(@"MKLoRaCommonModule", @"MKLoRaAlarmFunctionController", @"mk_loraModule_loraDeviceMode_slotSaveIcon.png") forState:UIControlStateNormal];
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
        _tableView.backgroundColor = RGBCOLOR(242, 242, 242);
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

@end
