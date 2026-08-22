import 'package:get/get.dart';
import '../viewmodels/splash_viewmodel.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<SplashViewModel>(SplashViewModel());
  }
}
