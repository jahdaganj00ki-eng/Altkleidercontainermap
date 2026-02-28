import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/map_provider.dart';
import 'screens/map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MapProvider()),
      ],
      child: const AltkleiderApp(),
    ),
  );
}

class AltkleiderApp extends StatelessWidget {
  const AltkleiderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mapProvider = Provider.of<MapProvider>(context);

    return MaterialApp(
      title: 'Dresden Altkleider',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueGrey,
          brightness: mapProvider.isDarkMode ? Brightness.dark : Brightness.light,
        ),
      ),
      home: MapScreen(),
    );
  }
}
