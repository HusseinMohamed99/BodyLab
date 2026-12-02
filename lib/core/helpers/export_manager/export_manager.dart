import 'dart:convert';
import 'dart:math';

import 'package:bodylab/cubit/body_state.dart';
import 'package:bodylab/generated/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

String appName = '';
String appPackageName = '';
String appVersion = '';
String appBuildNumber = '';

part './../../../cubit/body_cubit.dart';
part './../../../modules/body_result_screen.dart';
part './../../../modules/body_screen.dart';
part './../../../modules/history_screen.dart';
part './../../../modules/widgets/activity_selector.dart';
part './../../../modules/widgets/body_gauge.dart';
part './../../../modules/widgets/change_age_and_weight_widget.dart';
part './../../../modules/widgets/custom_age_and_weight.dart';
part './../../../modules/widgets/custom_button_calculator.dart';
part './../../../modules/widgets/custom_gender.dart';
part './../../../modules/widgets/custom_height.dart';
part './../../../modules/widgets/custom_result_text.dart';
part './../../../modules/widgets/select_gender_widget.dart';
part './../../../modules/widgets/trend_chart.dart';
part './../../../modules/widgets/waist_card.dart';
part './../style/color_manager.dart';
part './../style/text_style.dart';
