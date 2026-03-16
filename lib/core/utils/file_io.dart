// Conditional file abstraction for platforms.
// On native platforms, this exports dart:io's File implementation.
// On Web, it provides a minimal stub so the code compiles (it won't be used).

export 'file_io_io.dart' if (dart.library.html) 'file_io_web.dart';
