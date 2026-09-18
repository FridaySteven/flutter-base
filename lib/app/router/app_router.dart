import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../features/component_gallery/presentation/screens/component_gallery_page.dart';
import '../../features/component_gallery/presentation/screens/gallery_navigation_pages.dart';
import '../../features/home/presentation/screens/home_page.dart';
import '../../features/settings/presentation/screens/settings_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
final class AppRouter extends RootStackRouter {
  @override
  RouteType get defaultRouteType => const RouteType.material();

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: HomeRoute.page, path: '/', initial: true),
    AutoRoute(page: SettingsRoute.page, path: '/settings'),
    AutoRoute(page: ComponentGalleryRoute.page, path: '/components'),
    AutoRoute(
      page: GalleryTabShellRoute.page,
      path: '/components/navigation',
      children: [
        AutoRoute(
          page: GalleryFirstTabRoute.page,
          path: 'first',
          initial: true,
          children: [
            AutoRoute(
              page: GalleryFirstTabRootRoute.page,
              path: '',
              initial: true,
            ),
            AutoRoute(page: GalleryNavigationDetailRoute.page, path: 'detail'),
          ],
        ),
        AutoRoute(
          page: GallerySecondTabRoute.page,
          path: 'second',
          children: [
            AutoRoute(
              page: GallerySecondTabRootRoute.page,
              path: '',
              initial: true,
            ),
            AutoRoute(page: GalleryNavigationDetailRoute.page, path: 'detail'),
          ],
        ),
      ],
    ),
    RedirectRoute(path: '*', redirectTo: '/'),
  ];
}
