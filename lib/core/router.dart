import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:cekgizi/core/constants/app_strings.dart';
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
        builder: (context, state) =>
            OpeningScreen(nextLocation: nextAfterOpening()),
      ),
      GoRoute(
        path: '/scan',
        name: '/scan',
        builder: (context, state) => const ScanScreen(),
      ),
      // Tanya Gizi: layar penuh, dibuka dari bubble (bukan tab shell).
      GoRoute(
        path: '/tanya',
        name: '/tanya',
        builder: (context, state) => const TanyaScreen(),
      ),
      // Detail resep: layar penuh di atas tab Resep (tanpa nav bawah).
      GoRoute(
        path: '/recipes/:id',
        name: '/recipes/detail',
        builder: (context, state) =>
            RecipeDetailScreen(recipeId: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/makan',
                name: '/makan',
                builder: (context, state) => const MakanScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/recipes',
                name: '/recipes',
                builder: (context, state) => const RecipesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/growth',
                name: '/growth',
                builder: (context, state) => const GrowthScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                name: '/account',
                builder: (context, state) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/onboarding',
        name: '/onboarding',
        builder: (context, state) => OnboardingScreen(prefs: prefs),
      ),
      GoRoute(
        path: '/consent',
        name: '/consent',
        builder: (context, state) => ConsentScreen(prefs: prefs),
      ),
      GoRoute(
        path: '/children',
        name: '/children',
        builder: (context, state) => const ChildrenScreen(),
      ),
      GoRoute(
        path: '/children/add',
        name: '/children/add',
        builder: (context, state) => const ChildFormScreen(),
      ),
      // UX-13A: atur ulang area foto profil sebelum dipakai (lokal saja).
      GoRoute(
        path: '/children/photo-crop',
        name: '/children/photo-crop',
        builder: (context, state) =>
            ChildPhotoCropScreen(args: state.extra! as ChildPhotoCropArgs),
      ),
      GoRoute(
        path: '/children/:id/edit',
        name: '/children/:id/edit',
        builder: (context, state) =>
            _EditChildRoute(childId: state.pathParameters['id']!),
      ),
    ],
  );
});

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
