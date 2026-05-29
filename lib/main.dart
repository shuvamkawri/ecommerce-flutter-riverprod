import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/providers/core_providers.dart';
import 'app.dart';

// main.dart — app entry point.
//
// WHY ProviderScope at the root:
//  ProviderScope is the Riverpod DI container. ALL providers are lazily created
//  and cached within this scope. Without it, any ref.watch/read call throws.
//
// WHY override sharedPreferencesProvider here:
//  SharedPreferences.getInstance() is async — we must await it before runApp()
//  so httpClientProvider (which depends on prefs) is available the moment the
//  first provider is read. Overriding at ProviderScope injects the instance
//  once with no async gaps during the widget tree build.

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        // Inject the awaited SharedPreferences so every provider that reads
        // sharedPreferencesProvider receives this exact instance.
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const EcommerceApp(),
    ),
  );
}
