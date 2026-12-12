import 'dart:convert';

/// One frame entry in `hook_it_atlas/1` form.
Map<String, Object?> frameJson({
  double x = 0,
  double y = 0,
  double w = 10,
  double h = 10,
  double offsetX = 3,
  double offsetY = 5,
  double sourceW = 16,
  double sourceH = 20,
  double pivotX = 8,
  double pivotY = 10,
  String pass = 'lit',
  String blend = 'srcOver',
}) => {
  'x': x,
  'y': y,
  'w': w,
  'h': h,
  'offsetX': offsetX,
  'offsetY': offsetY,
  'sourceW': sourceW,
  'sourceH': sourceH,
  'pivotX': pivotX,
  'pivotY': pivotY,
  'pass': pass,
  'blend': blend,
};

/// A small atlas JSON with [frames], at [pxPerMetre].
String atlasJson(
  Map<String, Map<String, Object?>> frames, {
  double pxPerMetre = 128,
  String format = 'hook_it_atlas/1',
}) => jsonEncode({
  'frames': frames,
  'meta': {
    'format': format,
    'tier': 'high',
    'pxPerMetre': pxPerMetre,
    'image': 'test.atlas.png',
    'size': {'w': 64, 'h': 64},
  },
});
