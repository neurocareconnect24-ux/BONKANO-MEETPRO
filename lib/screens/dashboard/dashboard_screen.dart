import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bonkano_meet_pro/api/auth_apis.dart';
import 'package:bonkano_meet_pro/screens/auth/model/login_response.dart';
import 'package:bonkano_meet_pro/utils/local_storage.dart';
import 'package:nb_utils/nb_utils.dart';
import '../../main.dart';
import '../../utils/app_common.dart';
import '../../utils/colors.dart';
import '../../utils/common_base.dart';
import '../../utils/constants.dart';
import '../appointment/appointments_controller.dart';
import '../home/home_controller.dart';
import '../payout/payout_history_controller.dart';
import 'dashboard_controller.dart';
import 'components/menu.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  final DashboardController dashboardController = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return DoublePressBackWidget(
      message: locale.value.pressBackAgainToExitApp,
      child: Scaffold(
        body: Obx(() => dashboardController.screen[dashboardController.currentIndex.value]),
        bottomNavigationBar: Obx(() {
          final items = dashboardController.bottomNavItems;
          final currentIdx = dashboardController.currentIndex.value.clamp(0, items.length - 1);
          return Container(
            decoration: BoxDecoration(
              color: isDarkMode.value ? fullDarkCanvasColor : Colors.white,
              border: Border(
                top: BorderSide(
                  color: isDarkMode.value ? Colors.white12 : const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.transparent,
                elevation: 0,
                currentIndex: currentIdx,
                selectedItemColor: appColorPrimary,
                unselectedItemColor: const Color(0xFF64748B),
                showSelectedLabels: true,
                showUnselectedLabels: true,
                selectedFontSize: 11,
                unselectedFontSize: 11,
                selectedLabelStyle: boldTextStyle(size: 11, color: appColorPrimary),
                unselectedLabelStyle: primaryTextStyle(size: 11, color: const Color(0xFF64748B)),
                onTap: (index) {
                  if (!isLoggedIn.value && (index == 1 || index == 2)) {
                    doIfLoggedIn(() {
                      handleChangeTabIndex(index);
                    });
                  } else {
                    handleChangeTabIndex(index);
                  }
                },
                items: List.generate(items.length, (index) {
                  final BottomBarItem navBar = items[index];
                  return BottomNavigationBarItem(
                    icon: Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Image.asset(
                        navBar.icon,
                        width: 22,
                        height: 22,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    activeIcon: Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Image.asset(
                        navBar.activeIcon,
                        width: 22,
                        height: 22,
                        color: appColorPrimary,
                      ),
                    ),
                    label: navBar.title,
                  );
                }),
              ),
            ),
          );
        }),
      ),
    );
  }

  void handleChangeTabIndex(int index) {
    hideKeyBoardWithoutContext();
    dashboardController.selectedBottonNav(dashboardController.bottomNavItems[index]);
    dashboardController.currentIndex(index);
    try {
      String type = dashboardController.bottomNavItems[index].type;
      if (type == BottomItem.home.name || (type == BottomItem.settings.name && isLoggedIn.value)) {
        HomeController hCont = Get.find();
        hCont.getDashboardDetail(showLoader: false);
      } else if (isLoggedIn.value && type == BottomItem.appointment.name) {
        AppointmentsController aCont = Get.find();
        aCont.searchCont.clear();
        aCont.page(1);
        aCont.getAppointmentList();
      } else if (type == BottomItem.profile.name || type == BottomItem.payout.name) {
        AuthServiceApis.viewProfile().then((data) {
          loginUserData(UserData(
            id: loginUserData.value.id,
            firstName: data.userData.firstName,
            lastName: data.userData.lastName,
            userName: "${data.userData.firstName} ${data.userData.lastName}",
            mobile: data.userData.mobile,
            email: data.userData.email,
            userRole: loginUserData.value.userRole,
            gender: data.userData.gender,
            address: data.userData.address,
            apiToken: loginUserData.value.apiToken,
            profileImage: data.userData.profileImage,
            loginType: loginUserData.value.loginType,
            selectedClinic: selectedAppClinic.value,
          ));
          setValueToLocal(SharedPreferenceConst.USER_DATA, loginUserData.toJson());
        }).catchError((e) {
          toast(e.toString());
        });
        if (loginUserData.value.userRole.contains(EmployeeKeyConst.vendor) && type == BottomItem.payout.name) {
          PayoutHistoryCont pCont = Get.find();
          pCont.page(1);
          pCont.getPayoutList();
        }
      }
    } catch (e) {
      log('onItemSelected Err: $e');
    }
  }
}