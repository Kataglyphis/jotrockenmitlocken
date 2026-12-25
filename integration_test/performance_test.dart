// Frame timings of the app's main paths: run by flutter drive --profile and test_driver/perf_driver.dart.
import 'package:anthology_test_support/performance_contract.dart';
import 'package:jotrockenmitlocken/main.dart';
import 'package:material_ui/material_ui.dart';

void main() => registerPerformanceTests(
  app: () => const App(),
  tabs: const <IconData>[
    Icons.person_outlined,
    Icons.folder_open_outlined,
    Icons.description_outlined,
    Icons.house_outlined,
  ],
);
