import 'dart:io';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_player/video_player.dart';

class MediaViewerPage extends StatefulWidget {
  final AssetEntity entity;
  final String heroTag;

  const MediaViewerPage({
    super.key,
    required this.entity,
    required this.heroTag,
  });

  @override
  State<MediaViewerPage> createState() => _MediaViewerPageState();
}

class _MediaViewerPageState extends State<MediaViewerPage> {
  VideoPlayerController? _videoController;
  ChewieController? _chewie;

  @override
  void initState() {
    super.initState();
    if (widget.entity.type == AssetType.video) {
      _initVideo();
    }
  }

  Future<void> _initVideo() async {
    final file = await widget.entity.file; // maneja MOV, MP4, etc.
    if (file == null) return;
    final vc = VideoPlayerController.file(File(file.path));
    await vc.initialize();
    final chewie = ChewieController(
      videoPlayerController: vc,
      autoPlay: true,
      looping: false,
      allowMuting: true,
    );
    setState(() {
      _videoController = vc;
      _chewie = chewie;
    });
  }

  @override
  void dispose() {
    _chewie?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isVideo = widget.entity.type == AssetType.video;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(isVideo ? 'Video' : 'Foto'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: isVideo
            ? (_chewie == null
                ? const CircularProgressIndicator()
                : Chewie(controller: _chewie!))
            : FutureBuilder(
                future: widget.entity.originBytes, // HEIC/HEIF soportado
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return Hero(
                    tag: widget.heroTag,
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 5,
                      child: Image.memory(
                        snap.data!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
