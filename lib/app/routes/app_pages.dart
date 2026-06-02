import 'package:get/get.dart';
import '../../../modules/splash/splash_view.dart';
import '../../../modules/splash/splash_controller.dart';
import '../../../modules/auth/login/login_view.dart';
import '../../../modules/auth/login/login_controller.dart';
import '../../../modules/auth/register/register_view.dart';
import '../../../modules/auth/register/register_controller.dart';
import '../../../modules/home/home_view.dart';
import '../../../modules/home/home_controller.dart';
import '../../../modules/waiter/table_list/table_list_view.dart';
import '../../../modules/waiter/table_list/table_list_controller.dart';
import '../../../modules/waiter/table_order/table_order_view.dart';
import '../../../modules/waiter/table_order/table_order_controller.dart';
import '../../../modules/waiter/menu_select/menu_select_view.dart';
import '../../../modules/waiter/menu_select/menu_select_controller.dart';
import '../../../modules/chef/chef_view.dart';
import '../../../modules/chef/chef_controller.dart';
import '../../../modules/profile/profile_view.dart';
import '../../../modules/profile/profile_controller.dart';
import '../../../modules/owner/revenue/revenue_view.dart';
import '../../../modules/owner/revenue/revenue_controller.dart';
import '../../../modules/owner/menu_management/menu_management_view.dart';
import '../../../modules/owner/menu_management/menu_management_controller.dart';
import '../../../modules/owner/table_management/table_management_view.dart';
import '../../../modules/owner/table_management/table_management_controller.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => SplashView(),
      binding: BindingsBuilder(() => Get.put(SplashController())),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => LoginView(),
      binding: BindingsBuilder(() => Get.put(LoginController())),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => RegisterView(),
      binding: BindingsBuilder(() => Get.put(RegisterController())),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => HomeView(),
      binding: BindingsBuilder(() => Get.put(HomeController())),
    ),
    GetPage(
      name: AppRoutes.waiterTableList,
      page: () => TableListView(),
      binding: BindingsBuilder(() => Get.put(TableListController())),
    ),
    GetPage(
      name: AppRoutes.waiterTableOrder,
      page: () => TableOrderView(),
      binding: BindingsBuilder(() => Get.put(TableOrderController())),
    ),
    GetPage(
      name: AppRoutes.waiterMenuSelect,
      page: () => MenuSelectView(),
      binding: BindingsBuilder(() => Get.put(MenuSelectController())),
    ),
    GetPage(
      name: AppRoutes.chef,
      page: () => ChefView(),
      binding: BindingsBuilder(() => Get.put(ChefController())),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => ProfileView(),
      binding: BindingsBuilder(() => Get.put(ProfileController())),
    ),
    GetPage(
      name: AppRoutes.ownerRevenue,
      page: () => RevenueView(),
      binding: BindingsBuilder(() => Get.put(RevenueController())),
    ),
    GetPage(
      name: AppRoutes.ownerMenuManagement,
      page: () => MenuManagementView(),
      binding: BindingsBuilder(() => Get.put(MenuManagementController())),
    ),
    GetPage(
      name: AppRoutes.ownerTableManagement,
      page: () => TableManagementView(),
      binding: BindingsBuilder(() => Get.put(TableManagementController())),
    ),
  ];
}