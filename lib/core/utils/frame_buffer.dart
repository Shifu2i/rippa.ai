import 'dart:collection';
import 'dart:typed_data';

class FrameBuffer {
  final int maxFrames;
  final ListQueue<Uint8List> _buffer = ListQueue<Uint8List>();

  FrameBuffer({required this.maxFrames});

  void addFrame(Uint8List frame) {
    if (_buffer.length >= maxFrames) {
      _buffer.removeFirst();
    }
    _buffer.addLast(frame);
  }

  List<Uint8List> getFrames() {
    return _buffer.toList();
  }

  void clear() {
    _buffer.clear();
  }

  int get length => _buffer.length;
}
