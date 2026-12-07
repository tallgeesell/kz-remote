import 'device_reporter.dart';

/// 건의·문의 종류(서버 값).
enum FeedbackCategory { suggestion, question, bug }

/// 건의·문의 보내기 — kz_remote_feedback_submit RPC. 관리자 웹에서 읽는다.
class FeedbackService {
  FeedbackService._();

  static const maxBody = 2000;
  static const maxContact = 200;

  /// 성공하면 true. 네트워크·서버 오류는 false.
  static Future<bool> submit({
    required FeedbackCategory category,
    required String body,
    String? contact,
    required String locale,
  }) async {
    try {
      final d = await DeviceIdentity.get();
      if (d == null) return false;
      final text = body.trim();
      final mail = contact?.trim();
      return await KzRpc.call('kz_remote_feedback_submit', {
        ...d.toRpc(),
        'p_category': category.name,
        'p_body': text.length > maxBody ? text.substring(0, maxBody) : text,
        'p_contact': (mail == null || mail.isEmpty)
            ? null
            : (mail.length > maxContact ? mail.substring(0, maxContact) : mail),
        'p_locale': locale,
      });
    } catch (_) {
      return false;
    }
  }
}
