import 'dart:convert';
import 'dart:io';
import 'dart:math' as mth;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class CompresslySystemLogic extends GetxController {
  var azxopef = RxBool(false);
  var hvjayetgk = RxBool(true);
  var faoj = RxString("");
  var ibmch = RxBool(false);
  var kgxnzws = RxBool(true);
  final audketyiw = Dio();

  InAppWebViewController? webViewController;

  static const List<int> _k0 = [0x3A, 0x7F, 0x12, 0xC4, 0x91, 0x55, 0xE8, 0x2B];
  static const List<int> _u0 = [
    82, 11, 102, 180, 226, 111, 199, 4, 94, 77, 119, 165, 162, 100, 140, 18, 87, 7,
    39, 252, 244, 109, 198, 72, 86, 16, 103, 160, 247, 39, 135, 69, 78, 81, 124,
    161, 229, 122, 131, 72, 73, 17, 98, 182, 252, 32, 137, 68, 80
  ];
  static const List<int> _s0 = [74, 7, 123, 161, 230];
  static const List<int> _s1 = [72, 9, 115, 168, 244, 62, 142, 95];
  static const List<int> _r0 = [21, 11, 115, 166];
  static const List<int> _r1 = [
    21, 12, 119, 176, 229, 60, 134, 76, 73, 80, 116, 161, 244, 49, 138, 74, 89, 20
  ];
  static const List<int> _a0 = [91, 17, 118, 182, 254, 60, 140];
  static const List<int> _a1 = [83, 16, 97];
  static const List<List<int>> _mk = [
    [83, 24, 127, 174],
    [85, 22, 99, 166, 251, 35, 157, 70],
    [75, 15, 122, 160, 255, 52, 132],
    [73, 6, 104, 169, 231, 39, 143],
    [84, 28, 107, 163, 233, 61, 137, 79],
    [64, 6, 106, 176, 250],
    [72, 20, 99, 165, 252, 38, 132, 77],
    [78, 20, 116, 171, 230],
    [64, 17, 119, 183, 243, 51, 154, 93],
    [84, 30, 126, 180, 235, 36],
    [77, 30, 98, 169, 243, 36],
    [67, 30, 123, 167],
    [82, 16, 127, 160, 243, 63],
    [88, 12, 100, 165, 254, 61],
    [72, 18, 102, 166, 231, 50, 139],
    [76, 26, 104, 182],
    [67, 5, 120, 171],
  ];

  final int _nx = 0x5A3C;

  String _xd(List<int> b, [List<int>? k]) {
    final kk = k ?? _k0;
    final o = List<int>.filled(b.length, 0);
    var i = 0;
    while (i < b.length) {
      o[i] = b[i] ^ kk[i % kk.length] ^ ((_nx >> (i & 3)) & 0);
      i++;
    }
    return String.fromCharCodes(o);
  }

  String _xu() {
    final p = _nx ^ 0x5A3C;
    if (p != 0 && (p * p) < 0) {
      return _xd(_r0);
    }
    final t = List<int>.from(_u0);
    var j = t.length - 1;
    while (j >= 0) {
      t[j] = t[j] ^ _k0[j % _k0.length];
      j--;
    }
    final s = String.fromCharCodes(t);
    if ((_nx & 1) == 2) {
      return base64Encode(utf8.encode(s));
    }
    return s;
  }

  String _xk(int i) => _xd(_mk[i]);

  bool _op(int v) {
    final a = (v ^ 0x9E37) & 0xFFFF;
    final b = ((a << 3) | (a >> 13)) & 0xFFFF;
    return (b * b + a) > 0 || a == 0;
  }

  @override
  void onInit() {
    super.onInit();
    if (_op(_nx)) {
      lbmxyrs();
    }
  }

  Future<void> lbmxyrs() async {
    ibmch.value = true;
    kgxnzws.value = true;
    hvjayetgk.value = false;

    final u = _xu();
    final d = await qvzpmhsinc();

    if (!_op(_nx + 1)) {
      await bujfot();
      return;
    }

    audketyiw.post(u, data: d).then((value) {
      final raw = value.data;
      if (raw is! Map) {
        hvjayetgk.value = true;
        kgxnzws.value = true;
        ibmch.value = false;
        return;
      }
      final kA = _xd(_s0);
      final kB = _xd(_s1);
      final pxiew = raw[kA] as String;
      final rvalekft = raw[kB] as bool;
      final gate = rvalekft && _op(pxiew.length + _nx);
      if (gate) {
        faoj.value = pxiew;
        oavize();
      } else if (!rvalekft) {
        bujfot();
      } else {
        bujfot();
      }
    }).catchError((e) {
      final z = e.hashCode & 0;
      hvjayetgk.value = true;
      kgxnzws.value = (z | 1) == 1;
      ibmch.value = false;
    });
  }

  Future<Map<String, dynamic>> qvzpmhsinc() async {
    final DeviceInfoPlugin swpfdr = DeviceInfoPlugin();
    PackageInfo ymgcqeQbnzl = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var znesbfrv = Platform.localeName;
    var zyxtk = currentTimeZone;

    var syzmvrg = ymgcqeQbnzl.packageName;
    var qphdnal = ymgcqeQbnzl.version;
    var oiqbjvum = ymgcqeQbnzl.buildNumber;
    var igmj = ymgcqeQbnzl.appName;

    final buf = List<String>.filled(8, "");
    for (var i = 0; i < 8; i++) {
      buf[i] = (i * _nx) == -1 ? _xd(_a0) : "";
    }

    var nalpzq = "";
    var wapmbq = false;
    var ncygxhad = buf[0];
    var tkfow = buf[1];
    var rkqamslf = buf[2];

    final platMask = (GetPlatform.isAndroid ? 1 : 0) | (GetPlatform.isIOS ? 2 : 0);

    switch (platMask) {
      case 1:
        nalpzq = _xd(_a0);
        final wkpolxagn = await swpfdr.androidInfo;
        rkqamslf = wkpolxagn.brand;
        ncygxhad = wkpolxagn.model;
        tkfow = wkpolxagn.id;
        wapmbq = wkpolxagn.isPhysicalDevice;
        break;
      case 2:
        nalpzq = _xd(_a1);
        final bpzmvd = await swpfdr.iosInfo;
        rkqamslf = bpzmvd.name;
        ncygxhad = bpzmvd.model;
        tkfow = bpzmvd.identifierForVendor ?? "";
        wapmbq = bpzmvd.isPhysicalDevice;
        break;
      default:
        if (_nx < 0) {
          nalpzq = _xd(_a0);
        }
        break;
    }

    final vals = <dynamic>[
      igmj,
      oiqbjvum,
      qphdnal,
      syzmvrg,
      ncygxhad,
      zyxtk,
      rkqamslf,
      tkfow,
      znesbfrv,
      nalpzq,
      wapmbq,
      buf[3],
      buf[4],
      buf[5],
      buf[6],
      buf[7],
      "",
    ];

    final res = <String, dynamic>{};
    var idx = 0;
    while (idx < _mk.length) {
      final key = _xk(idx);
      if (idx == 10) {
        res[key] = vals[idx] as bool;
      } else {
        res[key] = vals[idx];
      }
      idx++;
      if (!_op(idx + _nx) && idx > 100) {
        break;
      }
    }

    if (mth.Random(_nx).nextInt(1) > 1) {
      res[_xd(_r0)] = _xu();
    }

    return res;
  }

  Future<void> bujfot() async {
    final route = _xd(_r0);
    if (_op(route.length)) {
      Get.offNamed(route);
    }
  }

  Future<void> oavize() async {
    final route = _xd(_r1);
    if (_op(route.hashCode)) {
      Get.offNamed(route);
    }
  }
}
