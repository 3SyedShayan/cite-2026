import 'dart:async';
import 'dart:core';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:detox/gen/assets/fonts.gen.dart';
import 'package:detox/services/fault/faults.dart';
import 'package:detox/services/firebase/crash/crashlytics.dart';
import 'package:detox/services/logging/app_log.dart';
import 'package:navigation_history_observer/navigation_history_observer.dart';
import 'package:supercharged/supercharged.dart';
import 'package:url_launcher/url_launcher.dart';

export 'package:detox/gen/assets/fonts.gen.dart';
export 'package:detox/services/fault/faults.dart';

export 'package:recase/recase.dart';
export 'package:supercharged/supercharged.dart';
export 'package:themed/themed.dart';

part '_props.dart';

part 'extension/_date.dart';
part 'extension/_double.dart';
part 'extension/_int.dart';
part 'extension/_num.dart';
part 'extension/_space.dart';
part 'extension/_string.dart';
part 'extension/_typography.dart';
part 'extension/_url.dart';
part 'extension/_context.dart';
part 'extension/_list.dart';
part 'extension/_global_key.dart';
part 'extension/_map.dart';
part 'extension/_enum.dart';
part 'extension/_name.dart';

part 'space/_data.dart';
part 'space/_model_edge_insets.dart';
part 'space/_model_widget.dart';
part 'space/_space.dart';
part 'space/_tokens.dart';

part 'theme/_colors.dart';
part 'theme/_material.dart';
part 'theme/_theme_data.dart';
part 'theme/_theme_model.dart';
part 'theme/_theme.dart';
part 'theme/_typography.dart';

part 'ui/_breakpoints.dart';
part 'ui/_media.dart';
part 'ui/_screen.dart';
part 'ui/_unit.dart';

part 'bloc/_action.dart';
part 'bloc/_paginated_list.dart';
part 'bloc/_state.dart';

class App {
  static void init(BuildContext context, [VoidCallback? callback]) {
    AppMedia.init(context);
    AppTheme.init(context);
    AppScreen.init();
    AppUnit.init();
    AppText.init();
    Space.init();

    if (callback != null) {
      callback();
    }
  }
}
