import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/produk.dart';

/// Notifikasi lokal saat stok produk menipis atau habis.
class NotifikasiService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  }

  /// Meminta izin notifikasi (Android 13+).
  Future<void> mintaIzin() async {
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> stokMenipis(Produk p) async {
    final body = p.stok <= 0
        ? '${p.nama} sudah habis. Segera tambah stok.'
        : '${p.nama} tinggal ${p.stok} ${p.satuan}. Segera tambah stok.';
    await _plugin.show(
      id: p.id ?? 0,
      title: p.stok <= 0 ? 'Stok habis' : 'Stok menipis',
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'stok_menipis',
          'Stok menipis',
          channelDescription: 'Peringatan saat stok produk hampir habis',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
