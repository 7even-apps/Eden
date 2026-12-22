import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

EdgeInsets edenToastificationMargin(
  BuildContext context,
  AlignmentGeometry alignment,
) {
  final pad = MediaQuery.paddingOf(context);
  final y = alignment.resolve(Directionality.of(context)).y;
  if (y <= -0.5) {
    return EdgeInsets.only(top: pad.top + 8, left: 12, right: 12);
  }
  if (y >= 0.5) {
    return EdgeInsets.only(bottom: 12 + pad.bottom, left: 12, right: 12);
  }
  return const EdgeInsets.symmetric(horizontal: 12);
}

ToastificationConfig edenToastificationConfig() {
  return const ToastificationConfig(
    itemWidth: 280,
    maxTitleLines: 4,
    marginBuilder: edenToastificationMargin,
  );
}
