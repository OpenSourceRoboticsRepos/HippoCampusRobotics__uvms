"""Run the bundled uvms_kinematic_ctrl analysis scripts headless.

Each script's main() is executed with the Agg backend; every figure it opens is
saved as PNG and the plotted data are checked for NaN/Inf.
"""
import os
import runpy
import sys
import tempfile

import matplotlib

matplotlib.use('Agg')
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402

SCRIPTS = [
    'test_activation.py',
    'test_ellipse.py',
    'test_svd_filtering.py',
    'plot_weighted_regularization_comparison.py',
]


def check_figures(name, out_dir):
    n_lines = 0
    n_bad = 0
    nums = plt.get_fignums()
    for k in nums:
        fig = plt.figure(k)
        for ax in fig.axes:
            for line in ax.get_lines():
                y = np.asarray(line.get_ydata(), dtype=float)
                n_lines += 1
                if not np.all(np.isfinite(y)):
                    n_bad += 1
        fig.savefig(os.path.join(out_dir, '%s_fig%d.png' % (name, k)), dpi=60)
    plt.close('all')
    return len(nums), n_lines, n_bad


def main():
    script_dir = sys.argv[1]
    out_dir = os.environ.get('DEMO_OUTPUT_DIR') or tempfile.mkdtemp(prefix='uvms_demo_')
    os.makedirs(out_dir, exist_ok=True)
    plt.show = lambda *a, **k: None
    ok = True
    for script in SCRIPTS:
        name = script[:-3]
        try:
            runpy.run_path(os.path.join(script_dir, script), run_name='__main__')
        except Exception as exc:  # report and continue with the next script
            print('[scripts] %s: ERROR %r' % (name, exc))
            ok = False
            plt.close('all')
            continue
        n_fig, n_lines, n_bad = check_figures(name, out_dir)
        status = 'OK' if n_fig > 0 and n_bad == 0 else 'FAIL'
        ok = ok and status == 'OK'
        print('[scripts] %s: %s (%d figures, %d curves, %d with NaN/Inf)'
              % (name, status, n_fig, n_lines, n_bad))
    print('[scripts] figures written to %s' % out_dir)
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
