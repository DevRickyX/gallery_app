import 'dart:typed_data';
import 'package:flutter/material.dart';

class MediaThumb extends StatelessWidget {
  final Uint8List? bytes;
  final bool isVideo;
  final String? durationLabel;
  final String dateLabel;
  final bool isFavorite;
  final VoidCallback onTap;
  final String heroTag;

  const MediaThumb({
    super.key,
    required this.bytes,
    required this.isVideo,
    required this.durationLabel,
    required this.dateLabel,
    required this.isFavorite,
    required this.onTap,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Hero(
      tag: heroTag,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              color: Theme.of(context).colorScheme.surfaceVariant,
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (bytes != null)
                    Image.memory(bytes!, fit: BoxFit.cover)
                  else
                    const Center(
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  // Degradado inferior para etiquetas
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Fecha
                  Positioned(
                    left: 8,
                    bottom: 6,
                    child: Text(
                      dateLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        shadows: [Shadow(blurRadius: 2, color: Colors.black45)],
                      ),
                    ),
                  ),
                  // Favorito
                  if (isFavorite)
                    const Positioned(
                      right: 6,
                      top: 6,
                      child: Icon(Icons.star_rounded,
                          color: Colors.amber, size: 20),
                    ),
                  // Indicador de video + duración
                  if (isVideo && durationLabel != null)
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.65),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.play_circle_fill,
                                size: 14, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              durationLabel!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
