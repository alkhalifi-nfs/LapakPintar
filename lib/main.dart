import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'database/db_helper.dart';
import 'database/seed.dart';
import 'pages/home_shell.dart';
import 'providers/penjualan_provider.dart';
import 'providers/produk_provider.dart';
import 'providers/theme_provider.dart';
import 'repositories/penjualan_repository.dart';
import 'repositories/produk_repository.dart';
import 'services/notifikasi_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final db = DbHelper();
  if (const bool.fromEnvironment('SEED')) await seedDataContoh(db);

  final notifikasi = NotifikasiService();
  try {
    await notifikasi.init();
  } catch (_) {
    // Aplikasi tetap jalan walau notifikasi tidak tersedia.
  }

  final produkRepo = ProdukRepository(db);
  final produk = ProdukProvider(produkRepo);
  final penjualan = PenjualanProvider(PenjualanRepository(db), produkRepo,
      onStokMenipis: notifikasi.stokMenipis);
  final tema = ThemeProvider();
  await Future.wait([produk.load(), penjualan.load(), tema.load()]);

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: produk),
      ChangeNotifierProvider.value(value: penjualan),
      ChangeNotifierProvider.value(value: tema),
    ],
    child: const LapakPintarApp(),
  ));

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await notifikasi.mintaIzin();
    } catch (_) {}
  });
}

class LapakPintarApp extends StatelessWidget {
  const LapakPintarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<ThemeProvider>();
    return MaterialApp(
      title: 'LapakPintar',
      debugShowCheckedModeBanner: false,
      theme: temaTerang,
      darkTheme: temaGelap,
      themeMode: tema.mode,
      home: const HomeShell(),
    );
  }
}
