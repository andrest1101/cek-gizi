import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
import 'package:cekgizi/core/navigation/app_page_transitions.dart';
import 'package:cekgizi/core/navigation/motion_branch_container.dart';
import 'package:cekgizi/core/storage/local_prefs.dart';
import 'package:cekgizi/core/theme/app_spacing.dart';
import 'package:cekgizi/core/theme/app_theme.dart';
import 'package:cekgizi/features/account/presentation/screens/account_screen.dart';
import 'package:cekgizi/features/children/presentation/providers/children_providers.dart';
import 'package:cekgizi/features/children/presentation/screens/child_form_screen.dart';
import 'package:cekgizi/features/children/presentation/screens/child_photo_crop_screen.dart';
import 'package:cekgizi/features/children/presentation/screens/children_screen.dart';
import 'package:cekgizi/features/consent/presentation/screens/consent_screen.dart';
import 'package:cekgizi/features/growth/presentation/screens/growth_screen.dart';
import 'package:cekgizi/features/home/presentation/app_shell.dart';
import 'package:cekgizi/features/home/presentation/home_screen.dart';
import 'package:cekgizi/features/meals/presentation/screens/makan_screen.dart';
import 'package:cekgizi/features/meals/presentation/screens/scan_screen.dart';
import 'package:cekgizi/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:cekgizi/features/recipes/presentation/screens/recipe_detail_screen.dart';
import 'package:cekgizi/features/recipes/presentation/screens/recipes_screen.dart';
import 'package:cekgizi/features/chat/presentation/screens/tanya_screen.dart';
import 'package:cekgizi/features/splash/presentation/screens/opening_screen.dart';
import 'package:cekgizi/shared/widgets/error_card.dart';
import 'package:cekgizi/shared/widgets/skeleton.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final prefs = ref.watch(localPrefsProvider);

  String nextAfterOpening() {
    if (!prefs.isOnboardingCompleted) return '/onboarding';
    if (!prefs.isConsentAccepted) return '/consent';
    return '/';
  }

  return GoRouter(
    initialLocation: '/opening',
    redirect: (context, state) {
      final location = state.matchedLocation;
      // Opening selalu boleh tampil sekali saat aplikasi dimulai. Setelah
      // animasi, pengguna masuk ke onboarding/consent/Beranda. Aplikasi
      // berjalan sepenuhnya sebagai tamu: tidak ada gerbang login.
      if (location == '/opening') return null;
      if (!prefs.isOnboardingCompleted && location != '/onboarding') {
        return '/onboarding';
      }
      if (prefs.isOnboardingCompleted &&
          !prefs.isConsentAccepted &&
          location != '/consent') {
        return '/consent';
      }
      if (prefs.isOnboardingCompleted &&
          prefs.isConsentAccepted &&
          (location == '/onboarding' || location == '/consent')) {
        return '/';
      }
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text(AppStrings.routeNotFoundTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: ErrorCard(
            message: AppStrings.routeNotFoundBody,
            onRetry: () => context.go('/'),
          ),
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: '/opening',
        name: '/opening',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.fadeThrough,
          child: OpeningScreen(nextLocation: nextAfterOpening()),
        ),
      ),
      GoRoute(
        path: '/scan',
        name: '/scan',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.scan,
          child: const ScanScreen(),
        ),
      ),
      // Tanya Gizi: layar penuh, dibuka dari bubble (bukan tab shell).
      GoRoute(
        path: '/tanya',
        name: '/tanya',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.push,
          child: const TanyaScreen(),
        ),
      ),
      // Detail resep: layar penuh di atas tab Resep (tanpa nav bawah).
      GoRoute(
        path: '/recipes/:id',
        name: '/recipes/detail',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.push,
          child: RecipeDetailScreen(recipeId: state.pathParameters['id']!),
        ),
      ),
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        navigatorContainerBuilder: (context, navigationShell, children) =>
            MotionBranchContainer(
              currentIndex: navigationShell.currentIndex,
              children: children,
            ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: '/',
                pageBuilder: (context, state) =>
                    _branchPage(state, const HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/makan',
                name: '/makan',
                pageBuilder: (context, state) =>
                    _branchPage(state, const MakanScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/recipes',
                name: '/recipes',
                pageBuilder: (context, state) =>
                    _branchPage(state, const RecipesScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/growth',
                name: '/growth',
                pageBuilder: (context, state) =>
                    _branchPage(state, const GrowthScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                name: '/account',
                pageBuilder: (context, state) =>
                    _branchPage(state, const AccountScreen()),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/onboarding',
        name: '/onboarding',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.fadeThrough,
          child: OnboardingScreen(prefs: prefs),
        ),
      ),
      GoRoute(
        path: '/consent',
        name: '/consent',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.fadeThrough,
          child: ConsentScreen(prefs: prefs),
        ),
      ),
      GoRoute(
        path: '/children',
        name: '/children',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.push,
          child: const ChildrenScreen(),
        ),
      ),
      GoRoute(
        path: '/children/add',
        name: '/children/add',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.push,
          child: const ChildFormScreen(),
        ),
      ),
      // UX-13A: atur ulang area foto profil sebelum dipakai (lokal saja).
      GoRoute(
        path: '/children/photo-crop',
        name: '/children/photo-crop',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.push,
          child: ChildPhotoCropScreen(args: state.extra! as ChildPhotoCropArgs),
        ),
      ),
      GoRoute(
        path: '/children/:id/edit',
        name: '/children/:id/edit',
        pageBuilder: (context, state) => appMotionPage(
          context: context,
          state: state,
          style: AppPageTransitionStyle.push,
          child: _EditChildRoute(childId: state.pathParameters['id']!),
        ),
      ),
    ],
  );
});

/// Halaman tab di dalam shell tidak memakai transisi route sendiri; gerak
/// antar-tab ditangani [MotionBranchContainer] di atas.
Page<void> _branchPage(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(
      key: state.pageKey,
      name: state.name,
      arguments: state.extra,
      child: child,
    );

/// Tunggu daftar anak dimuat, lalu arahkan ke formulir edit.
class _EditChildRoute extends ConsumerWidget {
  const _EditChildRoute({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.colorsOf(context);
    final childrenAsync = ref.watch(childrenListProvider);
    return childrenAsync.when(
      loading: () => const Scaffold(
        body: Center(child: Skeleton(width: 96, height: 96, radius: 48)),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(title: const Text(AppStrings.childListTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: ErrorCard(
              message: AppStrings.childListLoadError,
              onRetry: () => ref.invalidate(childrenListProvider),
            ),
          ),
        ),
      ),
      data: (children) {
        final child = children.where((c) => c.id == childId).firstOrNull;
        if (child == null) {
          return Scaffold(
            appBar: AppBar(title: const Text(AppStrings.childListTitle)),
            body: Center(
              child: Text(
                AppStrings.childNotFound,
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
          );
        }
        return ChildFormScreen(existing: child);
      },
    );
  }
}
