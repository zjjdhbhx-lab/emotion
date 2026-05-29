import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app.dart';
import 'providers/emotion_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDateFormatting('zh_CN');
  runApp(
    ChangeNotifierProvider(
      create: (_) => EmotionProvider(),
      child: const CupertinoApp(
        title: '心晴',
        debugShowCheckedModeBanner: false,
        home: EmotionApp(),
      ),
    ),
  );
}
