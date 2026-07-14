import 'package:compressly/pages/compressly_settings/compressly_settings_feedback.dart';
import 'package:compressly/pages/compressly_system/compressly_system_binding.dart';
import 'package:compressly/pages/compressly_system/compressly_system_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'db_compressly/data.dart';
import '../pages/compressly_tab/compressly_tab_binding.dart';
import '../pages/compressly_tab/compressly_tab_view.dart';
import '../pages/compressly_home/compressly_home_binding.dart';
import '../pages/compressly_home/compressly_home_view.dart';
import '../pages/compressly_image_compress/compressly_image_compress_binding.dart';
import '../pages/compressly_image_compress/compressly_image_compress_view.dart';
import '../pages/compressly_result/compressly_result_binding.dart';
import '../pages/compressly_result/compressly_result_view.dart';
import '../pages/compressly_format_convert/compressly_format_convert_binding.dart';
import '../pages/compressly_format_convert/compressly_format_convert_view.dart';
import '../pages/compressly_compress_to_size/compressly_compress_to_size_binding.dart';
import '../pages/compressly_compress_to_size/compressly_compress_to_size_view.dart';
import '../pages/compressly_video_compress/compressly_video_compress_binding.dart';
import '../pages/compressly_video_compress/compressly_video_compress_view.dart';
import '../pages/compressly_audio_compress/compressly_audio_compress_binding.dart';
import '../pages/compressly_audio_compress/compressly_audio_compress_view.dart';
import '../pages/compressly_exif_result/compressly_exif_result_binding.dart';
import '../pages/compressly_exif_result/compressly_exif_result_view.dart';
import '../pages/compressly_resize/compressly_resize_binding.dart';
import '../pages/compressly_resize/compressly_resize_view.dart';
import '../pages/compressly_grid_crop/compressly_grid_crop_binding.dart';
import '../pages/compressly_grid_crop/compressly_grid_crop_view.dart';
import '../pages/compressly_grid_crop_result/compressly_grid_crop_result_binding.dart';
import '../pages/compressly_grid_crop_result/compressly_grid_crop_result_view.dart';
const Color primaryColor = Color(0xFFEF4444);
const Color primaryLight = Color(0xFFFCA5A5);
const Color primaryContainer = Color(0xFFFEE2E2);
const Color secondaryColor = Color(0xFF2563EB);
const Color secondaryContainer = Color(0xFFEFF6FF);
const Color bgColor = Color(0xFFF5F5F7);
const Color surfaceColor = Color(0xFFFFFFFF);
const Color textPrimary = Color(0xFF1C1C1E);
const Color textSecondary = Color(0xFF8E8E93);
const Color textDisabled = Color(0xFFC7C7CC);
const Color borderColor = Color(0xFFE5E5EA);
const Color iconInactive = Color(0xFFAEAEB2);
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await DbCompressly.instance.db;
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          getPages: CompressConfig,
          initialRoute: '/',
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: bgColor,
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              surface: surfaceColor,
            ),
            appBarTheme: const AppBarTheme(
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              backgroundColor: surfaceColor,
              foregroundColor: textPrimary,
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(10.w)),
              ),
            ),
            dividerTheme: DividerThemeData(
              thickness: 1,
              color: Colors.grey[200],
            ),
          ),
          builder: (context, child) {
            return GestureDetector(
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: child,
            );
          },
        );
      },
    );
  }
}
List<GetPage<dynamic>> CompressConfig = [
  GetPage(
    name: '/',
    page: () => const CompresslySystemView(),
    binding: CompresslySystemBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/tab',
    page: () => const CompresslyTabView(),
    binding: CompresslyTabBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/home',
    page: () => const CompresslyHomeView(),
    binding: CompresslyHomeBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/compress/image',
    page: () => const CompresslyImageCompressView(),
    binding: CompresslyImageCompressBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/result',
    page: () => const CompresslyResultView(),
    binding: CompresslyResultBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/convert',
    page: () => const CompresslyFormatConvertView(),
    binding: CompresslyFormatConvertBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/compress/target-size',
    page: () => const CompresslyCompressToSizeView(),
    binding: CompresslyCompressToSizeBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/compress/video',
    page: () => const CompresslyVideoCompressView(),
    binding: CompresslyVideoCompressBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/compress/audio',
    page: () => const CompresslyAudioCompressView(),
    binding: CompresslyAudioCompressBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/tools/exif-result',
    page: () => const CompresslyExifResultView(),
    binding: CompresslyExifResultBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/tools/resize',
    page: () => const CompresslyResizeView(),
    binding: CompresslyResizeBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/tools/grid-crop',
    page: () => const CompresslyGridCropView(),
    binding: CompresslyGridCropBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/tools/grid-crop/result',
    page: () => const CompresslyGridCropResultView(),
    binding: CompresslyGridCropResultBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/settings/feedback',
    page: () => const CompresslySettingsFeedback(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
];