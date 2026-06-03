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
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => LoginView(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => RegisterView(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => HomeView(),
    ),
    GetPage(
      name: AppRoutes.waiterTableList,
      page: () => TableListView(),
    ),
    GetPage(
      name: AppRoutes.waiterTableOrder,
      page: () => TableOrderView(),
    ),
    GetPage(
      name: AppRoutes.waiterMenuSelect,
      page: () => MenuSelectView(),
    ),
    GetPage(
      name: AppRoutes.chef,
      page: () => ChefView(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => ProfileView(),
    ),
    GetPage(
      name: AppRoutes.ownerRevenue,
      page: () => RevenueView(),
    ),
    GetPage(
      name: AppRoutes.ownerMenuManagement,
      page: () => MenuManagementView(),
    ),
    GetPage(
      name: AppRoutes.ownerTableManagement,
      page: () => TableManagementView(),
    ),
  ];
}