import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'cubits/autor_cubit.dart';
import 'cubits/categoria_cubit.dart';
import 'cubits/editora_cubit.dart';
import 'cubits/livro_cubit.dart';
import 'repositories/autor_repository.dart';
import 'repositories/categoria_repository.dart';
import 'repositories/editora_repository.dart';
import 'repositories/livro_repository.dart';
import 'screens/home_screen.dart';
import 'utils/arquivos.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    try {
      await Arquivos.iniciar();
    } catch (e, stackTrace) {
      debugPrint('Erro ao iniciar o armazenamento: $e\n$stackTrace');
      runApp(const MaterialApp(
        home: Scaffold(
          body:
              Center(child: Text('Não foi possível iniciar o armazenamento.')),
        ),
      ));
      return;
    }
  }

  if (SupabaseConfig.configurado) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.anonKey,
      );
    } catch (e) {
      debugPrint('Erro ao iniciar o Supabase: $e');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // os cubits ficam no topo da árvore pra todas as telas usarem
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          lazy: false,
          create: (_) => AutorCubit(AutorRepository())..carregar(),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => CategoriaCubit(CategoriaRepository())..carregar(),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => EditoraCubit(EditoraRepository())..carregar(),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => LivroCubit(LivroRepository())..carregar(),
        ),
      ],
      child: MaterialApp(
        title: 'Minha Biblioteca',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFFF099D),
            primary: const Color(0xFFFF099D),
            onPrimary: const Color(0xFF261322),
            secondary: const Color(0xFFFDE12D),
            onSecondary: const Color(0xFF261322),
            surface: const Color(0xFFFFF3F0),
            onSurface: const Color(0xFF261322),
            outlineVariant: const Color(0xFFECCDD9),
          ),
          scaffoldBackgroundColor: const Color(0xFFFFF3F0),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFFFF3F0),
            foregroundColor: Color(0xFF261322),
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: Color(0xFF261322),
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFFFDE12D),
            foregroundColor: Color(0xFF261322),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF92215E),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              foregroundColor: const Color(0xFF92215E),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF92215E),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          useMaterial3: true,
        ),
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const HomeScreen(),
      ),
    );
  }
}
