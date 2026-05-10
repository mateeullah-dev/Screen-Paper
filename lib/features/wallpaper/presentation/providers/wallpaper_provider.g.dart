// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallpaper_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$wallpaperNotifierHash() => r'3ea308ee1126a72e78c99d21e183d9bca622f252';

/// See also [WallpaperNotifier].
@ProviderFor(WallpaperNotifier)
final wallpaperNotifierProvider =
    AutoDisposeAsyncNotifierProvider<
      WallpaperNotifier,
      List<WallpaperEntity>
    >.internal(
      WallpaperNotifier.new,
      name: r'wallpaperNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$wallpaperNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$WallpaperNotifier = AutoDisposeAsyncNotifier<List<WallpaperEntity>>;
String _$wallpaperSearchNotifierHash() =>
    r'147aa2c96cadb2f9e90bde2b34ece85959a65e92';

/// See also [WallpaperSearchNotifier].
@ProviderFor(WallpaperSearchNotifier)
final wallpaperSearchNotifierProvider =
    AutoDisposeAsyncNotifierProvider<
      WallpaperSearchNotifier,
      List<WallpaperEntity>
    >.internal(
      WallpaperSearchNotifier.new,
      name: r'wallpaperSearchNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$wallpaperSearchNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$WallpaperSearchNotifier =
    AutoDisposeAsyncNotifier<List<WallpaperEntity>>;
String _$savedWallpapersNotifierHash() =>
    r'5cfc2ef636dea87f509bab240fb11982ca297f08';

/// See also [SavedWallpapersNotifier].
@ProviderFor(SavedWallpapersNotifier)
final savedWallpapersNotifierProvider =
    AutoDisposeNotifierProvider<
      SavedWallpapersNotifier,
      List<WallpaperEntity>
    >.internal(
      SavedWallpapersNotifier.new,
      name: r'savedWallpapersNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$savedWallpapersNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SavedWallpapersNotifier = AutoDisposeNotifier<List<WallpaperEntity>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
