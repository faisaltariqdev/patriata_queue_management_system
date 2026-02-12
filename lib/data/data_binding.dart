import 'package:get/get.dart';
import 'package:patriata/controllers/admin_controller/admin_controller.dart';
import 'package:patriata/controllers/home_controller/home_controller.dart';
import 'package:patriata/controllers/login_controller/login_controller.dart';

import '../controllers/splash_controller/splash_conntroller.dart';


class DataBinding extends Bindings {
  @override
  void dependencies() {
    //Get.lazyPut<SplashController>(() => SplashController());
    Get.put(HomeController(), permanent: true);
    Get.put(LoginController(), permanent: true);
    Get.put(AdminController(), permanent: true);
  }
}
