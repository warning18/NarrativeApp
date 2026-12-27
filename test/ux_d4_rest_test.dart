// The d4 lands as a real one does (v2.10.166, the user's screenshot of a d4
// resting on an edge): on a face, an apex up, the landed face leaning back
// the 19.47 degrees a tetrahedron's side faces lean, its corner up. Checked on
// the solid itself: with the rest pose's tilt and roll, one face lies flat
// (its normal straight down), the landed face leans back, and its first
// corner is the apex, straight up.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/rendering.dart' show Matrix4;

import 'package:narrative_data_app/widgets/die_poly3d.dart';
import 'package:narrative_data_app/widgets/die_solids.dart';
import 'package:narrative_data_app/widgets/poly_die.dart';

void main() {
  test('the d4 rests on a face with its landed face leaning back', () {
    final s = dieSolidOf(DieShape.d4)!;
    final pose = dieRestPoseOf(DieShape.d4);
    Vec3 outward(int i) {
      final c = s.centre(i);
      final f = s.faces[i];
      var n = vnorm(
        vcross(
          vsub(s.verts[f[1]], s.verts[f[0]]),
          vsub(s.verts[f[2]], s.verts[f[0]]),
        ),
      );
      if (vdot(n, c) < 0) n = [-n[0], -n[1], -n[2]];
      return n;
    }

    // The turn that brings facet 0 square to the viewer, as the die draws it.
    final c0 = s.centre(0);
    final n0 = outward(0);
    final u = vnorm(vsub(s.verts[s.faces[0][0]], c0));
    final v = vcross(u, n0);
    final rest = Matrix4(
      u[0],
      v[0],
      -n0[0],
      0,
      u[1],
      v[1],
      -n0[1],
      0,
      u[2],
      v[2],
      -n0[2],
      0,
      0,
      0,
      0,
      1,
    );
    final model = Matrix4.identity()
      ..rotateX(pose.tilt)
      ..rotateZ(pose.roll)
      ..multiply(rest);
    final m = model.storage;
    Vec3 turned(Vec3 p) => [
          m[0] * p[0] + m[4] * p[1] + m[8] * p[2],
          m[1] * p[0] + m[5] * p[1] + m[9] * p[2],
          m[2] * p[0] + m[6] * p[1] + m[10] * p[2],
        ];

    final normals = [for (var i = 0; i < 4; i++) turned(outward(i))];
    // Screen y points down: the resting face's normal is (0, 1, 0).
    expect(
      normals.where((n) => n[1] > 0.999),
      hasLength(1),
      reason: 'one face lies flat on the table',
    );
    // The landed face leans back by 19.47 degrees, toward the viewer's side.
    expect(normals[0][2], closeTo(-math.sqrt(8) / 3, 1e-6));
    expect(normals[0][1], closeTo(-1 / 3, 1e-6));
    // Its first corner is the apex, straight up.
    final apex = turned(s.verts[s.faces[0][0]]);
    expect(apex[0].abs(), lessThan(1e-6));
    expect(apex[1], lessThan(0));
  });
}
