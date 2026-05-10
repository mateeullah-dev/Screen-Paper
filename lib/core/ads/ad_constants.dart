import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class AdConstants {
  static String get bannerId =>
      dotenv.env['ADMOB_BANNER_ID'] ??
      'ca-app-pub-3940256099942544/6300978111';

  static String get interstitialId =>
      dotenv.env['ADMOB_INTERSTITIAL_ID'] ??
      'ca-app-pub-3940256099942544/1033173712';
}
