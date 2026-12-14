import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:facebook_app_events/facebook_app_events.dart';

/// Centerpty User app analytics — Firebase Analytics + Meta App Events.
///
/// Rules:
/// - Analytics never breaks shopping. Every call is fire-and-forget and
///   swallows its own errors.
/// - No personal data is sent: no email, phone, name or address.
/// - Runs on both Android and iOS from the same Firebase project
///   (centerpty-a4ff1) and the same Meta app.
class AnalyticsHelper {
  AnalyticsHelper._();

  static final FacebookAppEvents _facebook = FacebookAppEvents();

  /// Currency assumed for cart/checkout events. Panama prices are in USD.
  static const String currency = 'USD';

  static void _logFirebase(String name, Map<String, dynamic> parameters) {
    unawaited(FirebaseAnalytics.instance.logEvent(name: name, parameters: <String, Object>{for (final e in parameters.entries) e.key: e.value as Object})
        .then((_) {}, onError: (_) {}));
  }

  static void _logFacebook(String name, Map<String, dynamic> parameters) {
    unawaited(_facebook.logEvent(name: name, parameters: parameters)
        .then((_) {}, onError: (_) {}));
  }

  /// Call once from main() after Firebase.initializeApp().
  static void logAppOpened() {
    _logFirebase('app_open', <String, dynamic>{});
    _logFacebook('fb_mobile_activate_app', <String, dynamic>{});
  }

  static void logAddToCart({
    required int itemId,
    required double price,
    required int quantity,
    int? storeId,
  }) {
    final Map<String, dynamic> params = <String, dynamic>{
      'item_id': itemId.toString(),
      'price': price,
      'quantity': quantity,
      'currency': currency,
      if (storeId != null) 'store_id': storeId,
    };
    _logFirebase('add_to_cart', params);
    _logFacebook('fb_mobile_add_to_cart', params);
  }

  static void logViewCart({
    required double value,
    int? itemCount,
  }) {
    final Map<String, dynamic> params = <String, dynamic>{
      'value': value,
      'currency': currency,
      if (itemCount != null) 'item_count': itemCount,
    };
    _logFirebase('view_cart', params);
    _logFacebook('fb_mobile_view_cart', params);
  }

  static void logBeginCheckout({
    required double value,
    int? itemCount,
  }) {
    final Map<String, dynamic> params = <String, dynamic>{
      'value': value,
      'currency': currency,
      if (itemCount != null) 'item_count': itemCount,
    };
    _logFirebase('begin_checkout', params);
    _logFacebook('fb_mobile_initiated_checkout', params);
  }

  static void logBeginPayment({
    required double value,
    int? itemCount,
  }) {
    final Map<String, dynamic> params = <String, dynamic>{
      'value': value,
      'currency': currency,
      if (itemCount != null) 'item_count': itemCount,
    };
    _logFirebase('begin_payment', params);
  }

  static void logPurchase({
    required double value,
    required String orderId,
  }) {
    final Map<String, dynamic> params = <String, dynamic>{
      'value': value,
      'currency': currency,
      'transaction_id': orderId,
    };
    _logFirebase('purchase', params);
    _logFacebook('fb_mobile_purchase', params);
  }
}
