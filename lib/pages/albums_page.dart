import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import '../widgets/album_card.dart';
import 'media_grid_page.dart';

class AlbumsPage extends StatefulWidget {
  const AlbumsPage({super.key});

  @override
  State<AlbumsPage> createState() => _AlbumsPageState();
}

class _AlbumsPageState extends State<AlbumsPage> {
  List<AssetPathEntity> _albums = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAlbums();
  }

  Future<void> _loadAlbums() async {
    setState(() => _loading = true);

    // Obtener álbumes (fotos + videos). Incluye "Favoritos" en iOS.
    final paths = await PhotoManager.getAssetPathList(
      hasAll: true,
      type: RequestType.common,
      filterOption: FilterOptionGroup(
        // Ordena por fecha de creación (recientes primero)
        orders: [
          const OrderOption(
            type: OrderOptionType.createDate,
            asc: false,
          ),
        ],
      ),
    );

    setState(() {
      _albums = paths;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Álbumes'),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAlbums,
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _albums.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // tarjetas grandes
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.0,
                ),
                itemBuilder: (context, index) {
                  final album = _albums[index];
                  return ClipRRect(
                    borderRadius: radius,
                    child: AlbumCard(
                      album: album,
                      onTap: () async {
                        final count = await album.assetCountAsync;
                        if (!context.mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                MediaGridPage(album: album, count: count),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }
}
