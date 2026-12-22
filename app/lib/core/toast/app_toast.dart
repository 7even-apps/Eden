import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

abstract final class AppToast {
  static const Duration _autoClose = Duration(seconds: 4);

  static void success(String message, [BuildContext? context]) {
    toastification.show(
      context: context,
      type: ToastificationType.success,
      style: ToastificationStyle.flatColored,
      title: Text(message, maxLines: 3, overflow: TextOverflow.ellipsis),
      autoCloseDuration: _autoClose,
      showIcon: true,
    );
  }

  static void error(String message, [BuildContext? context]) {
    toastification.show(
      context: context,
      type: ToastificationType.error,
      style: ToastificationStyle.flatColored,
      title: Text(message, maxLines: 4, overflow: TextOverflow.ellipsis),
      autoCloseDuration: _autoClose,
      showIcon: true,
    );
  }

  static void info(String message, [BuildContext? context]) {
    toastification.show(
      context: context,
      type: ToastificationType.info,
      style: ToastificationStyle.flatColored,
      title: Text(message, maxLines: 4, overflow: TextOverflow.ellipsis),
      autoCloseDuration: _autoClose,
      showIcon: true,
    );
  }

  static void warning(String message, [BuildContext? context]) {
    toastification.show(
      context: context,
      type: ToastificationType.warning,
      style: ToastificationStyle.flatColored,
      title: Text(message, maxLines: 4, overflow: TextOverflow.ellipsis),
      autoCloseDuration: _autoClose,
      showIcon: true,
    );
  }

  static void dismissAll() {
    toastification.dismissAll();
  }
}
