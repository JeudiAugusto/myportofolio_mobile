import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/menu.dart';

import 'package:provider/provider.dart';

import 'services/api_client.dart';
import 'services/auth_state.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<ApiClient>(
        create: (_) => ApiClient(),
        dispose: (_, client) => client.close(),
      ),
      ChangeNotifierProvider(
        create: (context) => AuthState(context.read<ApiClient>()),
      ),
    ],
    child: MaterialApp(
      title: 'MyPortfolio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    ),
  );
}
