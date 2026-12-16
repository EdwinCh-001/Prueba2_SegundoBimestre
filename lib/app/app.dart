import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/theme/app_theme.dart';
import '../features/role/presentation/role_selection_page.dart';
import '../features/shared/domain/app_state.dart';

class RutaSeguraApp extends StatefulWidget {
  const RutaSeguraApp({super.key});

  @override
  State<RutaSeguraApp> createState() => _RutaSeguraAppState();
}

class _RutaSeguraAppState extends State<RutaSeguraApp> {
  late final AppState appState;

  @override
  void initState() {
    super.initState();
    appState = AppState(Supabase.instance.client);
  }

  @override
  void dispose() {
    appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'RutaSegura',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          home: RoleSelectionPage(appState: appState),
        );
      },
    );
  }
}
