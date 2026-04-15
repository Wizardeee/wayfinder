import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'nav.dart';
import 'package:wayfinder/data/journey_provider.dart';
import 'package:wayfinder/data/route_repository.dart';
import 'data/simulation_provider.dart';

/// Main entry point for the application
///
/// This sets up:
/// - Provider state management (ThemeProvider, CounterProvider)
/// - go_router navigation
/// - Material 3 theming with light/dark modes
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<RouteRepository>(
          create: (_) => FallbackRouteRepository(primary: BackendRouteRepository(), fallback: DemoRouteRepository()),
        ),
        ChangeNotifierProvider<SimulationProvider>(
          create: (context) => SimulationProvider(routeRepository: context.read<RouteRepository>()),
        ),
        ChangeNotifierProvider<JourneyProvider>(
          create: (context) => JourneyProvider(routeRepository: context.read<RouteRepository>(), simulationProvider: context.read<SimulationProvider>()),
        ),
      ],
      child: MaterialApp.router(
        title: 'TransitFlow',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
