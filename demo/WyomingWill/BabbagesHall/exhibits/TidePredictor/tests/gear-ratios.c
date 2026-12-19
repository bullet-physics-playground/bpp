// gear-ratios.c: the best two-stage gear train (a/b)(c/d) for each of the
// tide predictor's ten constituents, its speed over S2's (the drive turns
// once in 12 hours, S2's speed), and M4's and M6's, should they be added.
// FINDINGS.md has the trains chosen.
//   gcc -O3 -o /tmp/gear-ratios gear-ratios.c -lm && /tmp/gear-ratios 60 17
// (the most teeth, the fewest: no gear under 17, which would need undercutting)
// N2's best here, 38/43 x 59/55, jams (its 59/55 pair as a second stage):
// lib/constituents.lua gives it 36/31 x 40/49 (FINDINGS.md).
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
int main(int argc, char **argv){
  const char *nm[] = {"M2","N2","S2","K1","O1","L2","NU2","K2","P1","2N2","M4","M6"};
  double sp[] = {28.984104,28.43973,30.0,15.041069,13.943035,29.528479,28.512583,30.082138,14.958931,27.895355,57.96821,86.95232};
  int lo = argc > 2 ? atoi(argv[2]) : 12, hi = argc > 1 ? atoi(argv[1]) : 120;
  for (int k = 0; k < 12; k++) {
    double r = sp[k] / 30.0, best = 1e9; int B[4] = {0};
    for (int a = lo; a <= hi; a++) for (int b = lo; b <= hi; b++) {
      double ab = (double)a / b;
      if (ab < 0.25 || ab > 4) continue;
      double cd = r / ab;
      for (int d = lo; d <= hi; d++) {
        int c = (int)floor(cd * d + 0.5);
        if (c < lo || c > hi) continue;
        double e = fabs(ab * c / d / r - 1);
        // (prefer fewer teeth in all when as good)
        if (e < best - 1e-12 || (fabs(e - best) < 1e-12 && a+b+c+d < B[0]+B[1]+B[2]+B[3])) { best = e; B[0]=a;B[1]=b;B[2]=c;B[3]=d; }
      }
    }
    printf("%-4s ratio %.8f  %3d/%3d x %3d/%3d = %.8f  error %.2e  (over 7 days: %.3f deg)\n", nm[k], r, B[0],B[1],B[2],B[3],
      (double)B[0]/B[1]*B[2]/B[3], best, best * 7 * 24 * sp[k]);
  }
}
