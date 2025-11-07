import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import '../utils/format.dart';
import '../widgets/media_thumb.dart';
import 'media_viewer_page.dart';

class MediaGridPage extends StatefulWidget {
  final AssetPathEntity album;
  final int count;
  const MediaGridPage({super.key, required this.album, required this.count});

  @override
  State<MediaGridPage> createState() => _MediaGridPageState();
}

class _MediaGridPageState extends State<MediaGridPage> {
  final List<AssetEntity> _assets = [];
  bool _loading = true;
  bool _loadingMore = false;
  static const int _pageSize = 80;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _loadPage(reset: true);
  }

  Future<void> _loadPage({bool reset = false}) async {
    if (reset) {
      setState(() {
        _assets.clear();
        _loading = true;
        _page = 0;
      });
    }

    setState(() => _loadingMore = true);
    final items = await widget.album.getAssetListPaged(
      page: _page,
      size: _pageSize,
    );
    setState(() {
      _assets.addAll(items);
      _page += 1;
      _loading = false;
      _loadingMore = false;
    });
  }

  Future<void> _refresh() => _loadPage(reset: true);

  @override
  Widget build(BuildContext context) {
    final title = widget.album.name;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notif) {
                  if (!_loadingMore &&
                      notif.metrics.pixels >=
                          notif.metrics.maxScrollExtent - 800 &&
                      _assets.length < widget.count) {
                    _loadPage();
                  }
                  return false;
                },
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: _assets.length,
                  itemBuilder: (context, index) {
                    final asset = _assets[index];
                    return FutureBuilder<Uint8List?>(
                      future: asset
                          .thumbnailDataWithSize(const ThumbnailSize(400, 400)),
                      builder: (context, snap) {
                        return MediaThumb(
                          bytes: snap.data,
                          isVideo: asset.type == AssetType.video,
                          durationLabel: asset.type == AssetType.video
                              ? formatDuration(asset.videoDuration)
                              : null,
                          dateLabel: formatDay(asset.createDateTime),
                          isFavorite: asset.isFavorite,
                          onTap: () async {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MediaViewerPage(
                                  entity: asset,
                                  heroTag: 'asset_${asset.id}',
                                ),
                              ),
                            );
                          },
                          heroTag: 'asset_${asset.id}',
                        );
                      },
                    );
                  },
                ),
              ),
            ),
    );
  }
}
