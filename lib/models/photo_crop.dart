/// Posisi kotak crop, relatif terhadap foto asli (0 sampai 1)
class PhotoCrop {
  final double x;
  final double y;
  final double width;
  final double height;

  const PhotoCrop({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  /// Mengembalikan null bila data kosong atau tidak valid
  static PhotoCrop? fromJson(Object? json) {
    if (json is! Map) return null;

    final x = json['x'];
    final y = json['y'];
    final width = json['w'];
    final height = json['h'];

    if (x is! num || y is! num || width is! num || height is! num) return null;
    if (x < 0 || y < 0 || width <= 0 || height <= 0) return null;
    if (x + width > 1.001 || y + height > 1.001) return null;

    return PhotoCrop(
      x: x.toDouble(),
      y: y.toDouble(),
      width: width.toDouble(),
      height: height.toDouble(),
    );
  }

  Map<String, Object> toJson() => {'x': x, 'y': y, 'w': width, 'h': height};

  bool isCloseTo(PhotoCrop other) {
    const tolerance = 0.001;
    return (x - other.x).abs() < tolerance &&
        (y - other.y).abs() < tolerance &&
        (width - other.width).abs() < tolerance &&
        (height - other.height).abs() < tolerance;
  }
}
