#!/usr/bin/env python3
"""Apply the local line-stroke fast path to Blood's ui.wgsl shader.

Straight strokes (grid lines) are mathematically quadratic Beziers with their control
point at the midpoint. Blood's stock stroke_fs runs five Newton steps for every covered
pixel; a straight segment can be projected analytically instead. The result is identical
and much cheaper on phone GPUs.
"""
import sys
from pathlib import Path

OLD = """    } else {
        t = bezier_t(p, s.ctrl.xy, s.ctrl.zw, s.end_w.xy);
        d = length(p - bezier_at(s.ctrl.xy, s.ctrl.zw, s.end_w.xy, t));
    }
"""

NEW = """    } else if (s.info.w == 0u) {
        let lp0 = s.ctrl.xy;
        let lp2 = s.end_w.xy;
        let ldv = lp2 - lp0;
        let ldd = dot(ldv, ldv);
        t = select(0.0, clamp(dot(p - lp0, ldv) / ldd, 0.0, 1.0), ldd > 1e-12);
        d = length(p - (lp0 + t * ldv));
    } else {
        t = bezier_t(p, s.ctrl.xy, s.ctrl.zw, s.end_w.xy);
        d = length(p - bezier_at(s.ctrl.xy, s.ctrl.zw, s.end_w.xy, t));
    }
"""


def main():
    if len(sys.argv) != 3:
        raise SystemExit("usage: patch_ui_wgsl.py IN OUT")
    src = Path(sys.argv[1]).read_text()
    if src.count(OLD) != 1:
        raise SystemExit("ui.wgsl line-stroke patch point not found exactly once")
    Path(sys.argv[2]).write_text(src.replace(OLD, NEW))


if __name__ == "__main__":
    main()
