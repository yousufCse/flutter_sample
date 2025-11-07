import 'package:dio/dio.dart';
import 'package:flutter_sample/features/upload_docs/utils/image_picker_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'storage.dart';

class Dependency {
  static Dependency? _instance;
  static Future<Dependency> initialize() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final dio = Dio();
    final imagePicker = ImagePicker();

    final storage = SharedPreferencesStorage(sharedPreferences);
    final api = Api(storage: storage, dio: dio);
    final filePicker = MultiImagePicker(picker: imagePicker);

    final instance = Dependency._internal(
      dio: dio,
      sharedPreferences: sharedPreferences,
      imagePicker: imagePicker,
      filePicker: filePicker,
      api: api,
      storage: storage,
    );
    _instance = instance;
    return instance;
  }

  static Dependency get instance => _instance!;

  final Dio dio;
  final SharedPreferences sharedPreferences;
  final ImagePicker imagePicker;
  final FilePicker filePicker;
  final Api api;
  final Storage storage;

  Dependency._internal({
    required this.dio,
    required this.sharedPreferences,
    required this.imagePicker,
    required this.filePicker,
    required this.api,
    required this.storage,
  });
}
