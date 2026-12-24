import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/assets/heritage_art.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The app contains many full-screen PNG assets. Flutter's default 100 MB
  // decoded-image cache is unnecessarily high for the low-memory Android
  // devices we support and can push them into swap after visiting a few tabs.
  final imageCache = PaintingBinding.instance.imageCache;
  imageCache
    ..maximumSize = 150
    ..maximumSizeBytes = 64 << 20;
  // Khung, nút và cánh hoa của design system v15 được vẽ bằng Canvas nên cần
  // ảnh đã giải mã sẵn. Toàn bộ chỉ vài trăm KB.
  await HeritageArt.preload();
  runApp(const ProviderScope(child: TuViCuaToiApp()));
}
