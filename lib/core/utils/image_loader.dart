import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'file_io.dart';

/// Cross-platform image loader that works on both mobile and web
class CrossPlatformImage extends StatefulWidget {
  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const CrossPlatformImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  State<CrossPlatformImage> createState() => _CrossPlatformImageState();
}

class _CrossPlatformImageState extends State<CrossPlatformImage> {
  late Future<Uint8List?> _imageBytesFuture;

  @override
  void initState() {
    super.initState();
    _imageBytesFuture = _loadImageBytes();
  }

  Future<Uint8List?> _loadImageBytes() async {
    try {
      if (widget.imagePath.isEmpty) {
        debugPrint('Image path is empty');
        return null;
      }

      // Web uses network/blob URLs; we don't load bytes via File on web.
      if (kIsWeb) {
        debugPrint('Skipping file read on Web for: ${widget.imagePath}');
        return null;
      }

      var path = widget.imagePath.trim();

      // Normalize common schemes (e.g., file:///) so File can open it.
      if (path.startsWith('file://')) {
        path = Uri.parse(path).toFilePath();
      }

      debugPrint('Loading image from: $path');

      final file = File(path);
      
      // Check if file exists
      final exists = await file.exists();
      if (!exists) {
        debugPrint('File does not exist at path: ${widget.imagePath}');
        return null;
      }

      // Try to read the file
      final bytes = await file.readAsBytes();
      
      if (bytes.isEmpty) {
        debugPrint('File is empty: ${widget.imagePath}');
        return null;
      }

      debugPrint('Image loaded successfully: ${widget.imagePath} (${bytes.length} bytes)');
        return Uint8List.fromList(bytes);
    } catch (e) {
      debugPrint('Error loading image from path: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // For web (and any URL-based image) we should use network image rather than File.
    if (widget.imagePath.startsWith('http') ||
        widget.imagePath.startsWith('blob:') ||
        widget.imagePath.startsWith('data:')) {
      return _buildNetworkImage(widget.imagePath);
    }

    return FutureBuilder<Uint8List?>(
      future: _imageBytesFuture,
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingWidget();
        }

        // Error or no data
        if (snapshot.hasError) {
          debugPrint('Error in FutureBuilder: ${snapshot.error}');
          return _buildErrorWidget('Error: ${snapshot.error}');
        }

        if (snapshot.data == null) {
          debugPrint('No image data available for: ${widget.imagePath}');
          return _buildErrorWidget('Image not found\n${widget.imagePath}');
        }

        // Image loaded successfully
        return _buildImageWidget(snapshot.data!);
      },
    );
  }

  Widget _buildNetworkImage(String url) {
    final imageWidget = Image.network(
      url,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Error loading network image: $error');
        return _buildErrorWidget('Failed to load image');
      },
    );

    if (widget.borderRadius != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _buildLoadingWidget() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey[200],
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_not_supported, color: Colors.grey[400], size: 40),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageWidget(Uint8List imageBytes) {
    final imageWidget = Image.memory(
      imageBytes,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Error displaying image in memory: $error');
        return _buildErrorWidget('Failed to display image');
      },
    );

    // Wrap with border radius if provided
    if (widget.borderRadius != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}

/// Simple image widget builder for consistent image loading
Widget buildCrossImageWidget(
  String imagePath, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  BorderRadius? borderRadius,
}) {
  return CrossPlatformImage(
    imagePath: imagePath,
    width: width,
    height: height,
    fit: fit,
    borderRadius: borderRadius,
  );
}
