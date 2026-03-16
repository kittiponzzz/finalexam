// Web stub implementation for `File`.

// This stub is only used on web and is not intended to actually read files.
// It exists so code can compile in web builds even if it references `File`.

class File {
  final String path;
  File(this.path);

  Future<bool> exists() async => false;
  Future<List<int>> readAsBytes() async => <int>[];
}
