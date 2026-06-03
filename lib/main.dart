  import 'package:cafebridge/data/services/firebase_service.dart';
  import 'package:cafebridge/data/services/menu_service.dart';
  import 'package:cafebridge/data/services/order_service.dart';
  import 'package:cafebridge/data/services/revenue_service.dart';
  import 'package:cafebridge/modules/splash/splash_controller.dart';
  import 'package:cafebridge/modules/auth/login/login_controller.dart';
  import 'package:cafebridge/modules/auth/register/register_controller.dart';
  import 'package:cafebridge/modules/home/home_controller.dart';
  import 'package:cafebridge/modules/waiter/table_list/table_list_controller.dart';
  import 'package:cafebridge/modules/waiter/table_order/table_order_controller.dart';
  import 'package:cafebridge/modules/waiter/menu_select/menu_select_controller.dart';
  import 'package:cafebridge/modules/chef/chef_controller.dart';
  import 'package:cafebridge/modules/profile/profile_controller.dart';
  import 'package:cafebridge/modules/owner/revenue/revenue_controller.dart';
  import 'package:cafebridge/modules/owner/menu_management/menu_management_controller.dart';
  import 'package:cafebridge/modules/owner/table_management/table_management_controller.dart';
  import 'package:flutter/material.dart';
  import 'package:firebase_core/firebase_core.dart' hide FirebaseService;
  import 'package:get/get.dart';
  import 'package:get_storage/get_storage.dart';
  import 'app/app.dart';

  Future<void> main() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize Firebase with options from google-services.json
    const firebaseOptions = FirebaseOptions(
      apiKey: 'AIzaSyCDXML40wP5SYAo82XLhbfsoKEoY-rnV1c',
      appId: '1:847721735591:android:387206b2b4683d4c584282',
      projectId: 'restaurantbridge-8d555',
      storageBucket: 'restaurantbridge-8d555.firebasestorage.app',
      messagingSenderId: '847721735591',
    );
    await Firebase.initializeApp(options: firebaseOptions);

    // Initialize GetStorage for local cache
    await GetStorage.init();

    // Inject core services globally (permanent = survives route changes)
    Get.put(FirebaseService(), permanent: true);
    Get.put(OrderService(), permanent: true);
    Get.put(MenuService(), permanent: true);
    Get.put(RevenueService(), permanent: true);

    // Lazy-put all controllers so they're available when needed
    Get.lazyPut(() => SplashController(), fenix: true);
    Get.lazyPut(() => LoginController(), fenix: true);
    Get.lazyPut(() => RegisterController(), fenix: true);
    Get.lazyPut(() => HomeController(), fenix: true);
    Get.lazyPut(() => TableListController(), fenix: true);
    Get.lazyPut(() => TableOrderController(), fenix: true);
    Get.lazyPut(() => MenuSelectController(), fenix: true);
    Get.lazyPut(() => ChefController(), fenix: true);
    Get.lazyPut(() => ProfileController(), fenix: true);
    Get.lazyPut(() => RevenueController(), fenix: true);
    Get.lazyPut(() => MenuManagementController(), fenix: true);
    Get.lazyPut(() => TableManagementController(), fenix: true);

    runApp(const CafeBridgeApp());
  }