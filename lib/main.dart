import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/network_topology_controller.dart';
import 'views/main_screen.dart';

void main() {
  runApp(const PhysicalLayerSimulatorApp());
}

class PhysicalLayerSimulatorApp extends StatelessWidget {
  const PhysicalLayerSimulatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => NetworkTopologyController(),
      child: MaterialApp(
        title: '网络基石：物理层模拟器',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 2,
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        home: const MainScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
