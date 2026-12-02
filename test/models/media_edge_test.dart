import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/media/media.dart';

void main() {
  test('MediaEdge(node: null).toProto() completes without throwing', () {
    const edge = MediaEdge(relationType: 'SEQUEL');
    final proto = edge.toProto();

    expect(proto.relationType, 'SEQUEL');
    expect(proto.hasNode(), isFalse);
  });
}
