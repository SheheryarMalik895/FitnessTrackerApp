import 'package:get/get.dart';
import '../../../data/repositories/fitness_repository.dart';
import '../../../data/services/fitness_service.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FitnessService>(() => FitnessService());
    Get.lazyPut<FitnessRepository>(
      () => FitnessRepository(fitnessService: Get.find<FitnessService>()),
    );
    Get.lazyPut<DashboardViewModel>(
      () => DashboardViewModel(fitnessRepository: Get.find<FitnessRepository>()),
    );
  }
}
