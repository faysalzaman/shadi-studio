// Collects the frame timings that integration_test/home_perf_test.dart
// reports. Run it with a profile build on a real phone (an emulator's
// timings mean little), with the phone's id from `puro flutter devices`:
//
//   puro flutter drive --profile -d <id> --driver=test_driver/perf_driver.dart \
//     --target=integration_test/home_perf_test.dart
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver();
