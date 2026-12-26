import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The list screens' headers start their title row 45 from the top. A phone with
/// a taller status bar (a notch, the Dynamic Island) needs the header moved down
/// by this much; on others it is 0 and the header is as designed.
double headerInset(BuildContext context) =>
    math.max(0, MediaQuery.paddingOf(context).top + 4 - 45);
