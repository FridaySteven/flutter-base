enum AppDeviceClass { compact, medium, expanded }

final class AppBreakpoints {
  const AppBreakpoints._();

  static const compactMax = 599.0;
  static const mediumMin = 600.0;
  static const expandedMin = 840.0;

  static AppDeviceClass classify(double width) {
    if (width < mediumMin) return AppDeviceClass.compact;
    if (width < expandedMin) return AppDeviceClass.medium;
    return AppDeviceClass.expanded;
  }
}
