import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

class AlbumCard extends StatelessWidget {
  final AssetPathEntity album;
  final VoidCallback onTap;

  const AlbumCard({super.key, required this.album, required this.onTap});

  Future<Uint8List?> _cover() async {
    final list = await album.getAssetListRange(start: 0, end: 1);
    if (list.isEmpty) return null;
    return list.first.thumbnailDataWithSize(const ThumbnailSize(1000, 1000));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _cover(),
      builder: (context, snap) {
        return InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (snap.hasData)
                Ink.image(
                  image: MemoryImage(snap.data!),
                  fit: BoxFit.cover,
                  child: const SizedBox.shrink(),
                )
              else
                Container(color: Theme.of(context).colorScheme.surfaceVariant),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [
                      Colors.black.withOpacity(0.55),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: FutureBuilder<int>(
                  future: album.assetCountAsync,
                  builder: (context, countSnap) {
                    final count = countSnap.data ?? 0;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          album.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$count elementos',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
