// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [ComponentGalleryPage]
class ComponentGalleryRoute extends PageRouteInfo<void> {
  const ComponentGalleryRoute({List<PageRouteInfo>? children})
    : super(ComponentGalleryRoute.name, initialChildren: children);

  static const String name = 'ComponentGalleryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ComponentGalleryPage();
    },
  );
}

/// generated route for
/// [GalleryFirstTabPage]
class GalleryFirstTabRoute extends PageRouteInfo<void> {
  const GalleryFirstTabRoute({List<PageRouteInfo>? children})
    : super(GalleryFirstTabRoute.name, initialChildren: children);

  static const String name = 'GalleryFirstTabRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const GalleryFirstTabPage();
    },
  );
}

/// generated route for
/// [GalleryFirstTabRootPage]
class GalleryFirstTabRootRoute extends PageRouteInfo<void> {
  const GalleryFirstTabRootRoute({List<PageRouteInfo>? children})
    : super(GalleryFirstTabRootRoute.name, initialChildren: children);

  static const String name = 'GalleryFirstTabRootRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const GalleryFirstTabRootPage();
    },
  );
}

/// generated route for
/// [GalleryNavigationDetailPage]
class GalleryNavigationDetailRoute extends PageRouteInfo<void> {
  const GalleryNavigationDetailRoute({List<PageRouteInfo>? children})
    : super(GalleryNavigationDetailRoute.name, initialChildren: children);

  static const String name = 'GalleryNavigationDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const GalleryNavigationDetailPage();
    },
  );
}

/// generated route for
/// [GallerySecondTabPage]
class GallerySecondTabRoute extends PageRouteInfo<void> {
  const GallerySecondTabRoute({List<PageRouteInfo>? children})
    : super(GallerySecondTabRoute.name, initialChildren: children);

  static const String name = 'GallerySecondTabRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const GallerySecondTabPage();
    },
  );
}

/// generated route for
/// [GallerySecondTabRootPage]
class GallerySecondTabRootRoute extends PageRouteInfo<void> {
  const GallerySecondTabRootRoute({List<PageRouteInfo>? children})
    : super(GallerySecondTabRootRoute.name, initialChildren: children);

  static const String name = 'GallerySecondTabRootRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const GallerySecondTabRootPage();
    },
  );
}

/// generated route for
/// [GalleryTabShellPage]
class GalleryTabShellRoute extends PageRouteInfo<GalleryTabShellRouteArgs> {
  GalleryTabShellRoute({
    ThemeData? previewTheme,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         GalleryTabShellRoute.name,
         args: GalleryTabShellRouteArgs(previewTheme: previewTheme, key: key),
         initialChildren: children,
       );

  static const String name = 'GalleryTabShellRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<GalleryTabShellRouteArgs>(
        orElse: () => const GalleryTabShellRouteArgs(),
      );
      return GalleryTabShellPage(
        previewTheme: args.previewTheme,
        key: args.key,
      );
    },
  );
}

class GalleryTabShellRouteArgs {
  const GalleryTabShellRouteArgs({this.previewTheme, this.key});

  final ThemeData? previewTheme;

  final Key? key;

  @override
  String toString() {
    return 'GalleryTabShellRouteArgs{previewTheme: $previewTheme, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GalleryTabShellRouteArgs) return false;
    return previewTheme == other.previewTheme && key == other.key;
  }

  @override
  int get hashCode => previewTheme.hashCode ^ key.hashCode;
}

/// generated route for
/// [HomePage]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HomePage();
    },
  );
}

/// generated route for
/// [SettingsPage]
class SettingsRoute extends PageRouteInfo<void> {
  const SettingsRoute({List<PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SettingsPage();
    },
  );
}
