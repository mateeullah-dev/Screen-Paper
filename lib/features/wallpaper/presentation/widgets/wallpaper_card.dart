import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../router/app_router.dart';
import '../../domain/entities/wallpaper_entity.dart';
import '../screens/wallpaper_detail_screen.dart';

class WallpaperCard extends StatelessWidget {
  const WallpaperCard({
    super.key,
    required this.wallpapers,
    required this.index,
  });
  final List<WallpaperEntity> wallpapers;
  final int index;

  WallpaperEntity get wallpaper => wallpapers[index];

  Color get _placeholderColor {
    try {
      return Color(
        int.parse(wallpaper.color.replaceFirst('#', '0xff')),
      );
    } catch (_) {
      return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(
        AppRoutes.wallpaperDetail,
        extra: WallpaperDetailArgs(wallpapers: wallpapers, initialIndex: index),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'wallpaper_${wallpaper.id}',
              child: CachedNetworkImage(
                imageUrl: wallpaper.thumbUrl,
                fit: BoxFit.cover,
                color: _placeholderColor,
                colorBlendMode: BlendMode.multiply,
                placeholder: (context, url) => Container(
                  color: _placeholderColor,
                ),
                errorWidget: (context, url, error) => Container(
                  color: _placeholderColor,
                  child: const Icon(Icons.broken_image_outlined,
                      color: Colors.white54),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        wallpaper.photographerName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.favorite, color: Colors.white54, size: 11),
                    const SizedBox(width: 2),
                    Text(
                      '${wallpaper.likes}',
                      style: const TextStyle(color: Colors.white54, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
