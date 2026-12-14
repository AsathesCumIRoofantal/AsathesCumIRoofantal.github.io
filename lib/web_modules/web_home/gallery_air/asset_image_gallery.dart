import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AssetImageGallery extends StatefulWidget {
  final String assetFolder;
  final int crossAxisCount;

  const AssetImageGallery({
    super.key,
    this.assetFolder = 'assets/images/',
    this.crossAxisCount = 3,
  });

  @override
  State<AssetImageGallery> createState() => _AssetImageGalleryState();
}

class _AssetImageGalleryState extends State<AssetImageGallery> {
  List<String> images = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadImages();
  }
  //GOOD123

  DateTime? _dateFromPath(String path) {
    final name = path.split('/').last;

    // Matches 2024-05-12, 2024_05_12, or 20240512
    final match = RegExp(r'(\d{4})[-_]?(\d{2})[-_]?(\d{2})').firstMatch(name);
    if (match == null) return null;

    return DateTime.tryParse(
      '${match.group(1)}-${match.group(2)}-${match.group(3)}',
    );
  }

  Future<void> loadImages() async {
    final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
      rootBundle,
    );

    final List<String> extensions = [
      '.png',
      '.jpg',
      '.jpeg',
      '.webp',
      '.gif',
      '.bmp',
    ];

    final files =
        manifest.listAssets().where((path) {
          final lower = path.toLowerCase();

          return lower.startsWith(widget.assetFolder) &&
              extensions.any((ext) => lower.endsWith(ext));
        }).toList()..sort((a, b) {
          final da = _dateFromPath(a);
          final db = _dateFromPath(b);

          if (da == null && db == null) return a.compareTo(b); // fallback: name
          if (da == null) return 1; // undated files go last
          if (db == null) return -1;

          final cmp = da.compareTo(db); // ascending (oldest first)
          return cmp != 0 ? cmp : a.compareTo(b); // tie-break by name
        });

    if (!mounted) return;

    setState(() {
      images = files;
      loading = false;
    });
  }

  void openViewer(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImageViewer(images: images, initialIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (images.isEmpty) {
      return const Center(child: Text('No images found'));
    }

    return GridView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.all(8),
      itemCount: images.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () => openViewer(index),
          child: Hero(
            tag: images[index],
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(images[index], fit: BoxFit.cover),
            ),
          ),
        );
      },
    );
  }
}

class ImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const ImageViewer({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<ImageViewer> {
  late PageController controller;
  late int currentIndex;

  @override
  void initState() {
    super.initState();

    currentIndex = widget.initialIndex;

    controller = PageController(initialPage: currentIndex);
  }

  void previousImage() {
    if (currentIndex > 0) {
      controller.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void nextImage() {
    if (currentIndex < widget.images.length - 1) {
      controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${currentIndex + 1} / ${widget.images.length}'),
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          PageView.builder(
            controller: controller,
            itemCount: widget.images.length,
            onPageChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Center(
                child: Hero(
                  tag: widget.images[index],
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4,
                    child: Image.asset(
                      widget.images[index],
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              );
            },
          ),

          Positioned(
            left: 8,
            child: IconButton(
              onPressed: currentIndex > 0 ? previousImage : null,
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            ),
          ),

          Positioned(
            right: 8,
            child: IconButton(
              onPressed: currentIndex < widget.images.length - 1
                  ? nextImage
                  : null,
              icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
