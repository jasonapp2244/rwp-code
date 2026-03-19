import 'dart:html' as html;
import 'package:admin/app/constant/collection_name.dart';
import 'package:admin/app/models/constant_model.dart';
import 'package:admin/app/utils/fire_store_utils.dart';

class GoogleMapsLoader {
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    // Avoid loading the API twice (e.g. if index.html had a script or load() was called again)
    final existing = html.document.querySelectorAll('script[src*="maps.googleapis.com"]');
    if (existing.isNotEmpty) {
      _loaded = true;
      return;
    }
    final doc = await FireStoreUtils.fireStore.collection(CollectionName.settings).doc('constant').get();
    if (!doc.exists) {
      throw Exception('Google Maps config document not found');
    }
    ConstantModel constantModel = ConstantModel.fromJson(doc.data()!);
    String apiKey = (constantModel.mapSettings?.googleMapKey ??
            constantModel.googleMapKey ??
            "")
        .toString()
        .trim();
    // Firestore may store key with leading dash (e.g. "-AIzaSy..."); strip it so the key is valid
    if (apiKey.startsWith('-')) {
      apiKey = apiKey.substring(1).trim();
    }
    print("Map Key:::$apiKey");
    _loaded = true;
    if (apiKey.isEmpty) return;
    final script = html.ScriptElement()
      ..src = 'https://maps.googleapis.com/maps/api/js?key=$apiKey&libraries=places&loading=async'
      ..type = 'application/javascript'
      ..defer = true
      ..async = true;
    html.document.head!.append(script);
  }
}
