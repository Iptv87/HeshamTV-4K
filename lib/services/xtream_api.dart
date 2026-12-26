import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/xtream_account.dart';

class XtreamApi {
  static Future<void> refreshAccountInfo(XtreamAccount acc) async {
    try {
      final res = await http.get(Uri.parse(acc.apiUrl)).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final info = data['user_info'];
        if (info != null) {
          acc.status = (info['status'] ?? 'Active').toString();
          final exp = int.tryParse(info['exp_date']?.toString() ?? '');
          if (exp != null && exp > 0) {
            final dt = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
            acc.expDate = '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
          } else {
            acc.expDate = 'بدون انتهاء';
          }
          return;
        }
      }
      acc.status = 'فشل الاتصال';
    } catch (_) {
      acc.status = 'خطأ بالشبكة';
    }
  }

  static Future<List<dynamic>> getCategories(XtreamAccount acc, String action) async {
    final res = await http.get(Uri.parse('${acc.apiUrl}&action=$action'));
    if (res.statusCode == 200) return jsonDecode(res.body) as List<dynamic>;
    return [];
  }

  static Future<List<dynamic>> getStreams(XtreamAccount acc, String action, {String? categoryId}) async {
    final catParam = (categoryId != null && categoryId != 'ALL') ? '&category_id=$categoryId' : '';
    final res = await http.get(Uri.parse('${acc.apiUrl}&action=$action$catParam'));
    if (res.statusCode == 200) return jsonDecode(res.body) as List<dynamic>;
    return [];
  }

  // ✅ تم التصحيح: Future<Map<String, dynamic>> بدلاً من Future>
  static Future<Map<String, dynamic>> getVodInfo(XtreamAccount acc, String vodId) async {
    final res = await http.get(Uri.parse('${acc.apiUrl}&action=get_vod_info&vod_id=$vodId'));
    if (res.statusCode == 200) return jsonDecode(res.body) as Map<String, dynamic>;
    return {};
  }
}
