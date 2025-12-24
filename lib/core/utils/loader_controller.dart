import 'package:flutter/material.dart';

class LoaderController {
  // Singleton
  static final LoaderController _instance = LoaderController._internal();
  factory LoaderController() => _instance;
  LoaderController._internal();

  // ValueNotifier para que la UI escuche cambios sin Riverpod (más simple para inyectar en Dio)
  final ValueNotifier<bool> isLoading = ValueNotifier(false);

  int _requestCount = 0;

  void show() {
    _requestCount++;
    if (_requestCount == 1) {
      isLoading.value = true;
    }
  }

  void hide() {
    if (_requestCount > 0) {
      _requestCount--;
      if (_requestCount == 0) {
        isLoading.value = false;
      }
    }
  }
}