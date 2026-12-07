import 'package:flutter/widgets.dart';

import '../core/psn.dart';
import '../core/remote.dart';
import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// 예외 → 화면에 보일 문구(그 나라 말). 모르는 예외는 원문.
String errorText(AppLocalizations l, Object e) {
  if (e is PsnAuthExpired) return l.homePsnExpired;
  if (e is RegistFailed) return e.noResponse ? l.registNoResponse : l.registCheckPin;
  if (e is PsnRequestFailed) {
    final code = '${e.status ?? ''}';
    return switch (e.kind) {
      PsnErrorKind.token => l.errPsnToken(code),
      PsnErrorKind.noToken => l.errPsnNoToken,
      PsnErrorKind.account => l.errPsnAccount(code),
      PsnErrorKind.noAccountId => l.errPsnNoAccountId,
    };
  }
  return e.toString().replaceFirst('Exception: ', '');
}
