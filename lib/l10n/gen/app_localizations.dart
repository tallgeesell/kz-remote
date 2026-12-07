import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @cancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get save;

  /// No description provided for @close.
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get retry;

  /// No description provided for @delete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get delete;

  /// No description provided for @register.
  ///
  /// In ko, this message translates to:
  /// **'등록'**
  String get register;

  /// No description provided for @play.
  ///
  /// In ko, this message translates to:
  /// **'플레이'**
  String get play;

  /// No description provided for @settings.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settings;

  /// No description provided for @gateMaintenanceTitle.
  ///
  /// In ko, this message translates to:
  /// **'점검 중이에요'**
  String get gateMaintenanceTitle;

  /// No description provided for @gateMaintenanceBody.
  ///
  /// In ko, this message translates to:
  /// **'더 나은 서비스를 위해 점검하고 있어요.\n잠시 뒤 다시 시도해 주세요.'**
  String get gateMaintenanceBody;

  /// No description provided for @gateUpdateTitle.
  ///
  /// In ko, this message translates to:
  /// **'새 버전이 나왔어요'**
  String get gateUpdateTitle;

  /// No description provided for @gateUpdateBody.
  ///
  /// In ko, this message translates to:
  /// **'계속 쓰려면 최신 버전으로 업데이트해 주세요.'**
  String get gateUpdateBody;

  /// No description provided for @gateUpdateAction.
  ///
  /// In ko, this message translates to:
  /// **'업데이트하러 가기'**
  String get gateUpdateAction;

  /// No description provided for @errPsnToken.
  ///
  /// In ko, this message translates to:
  /// **'PSN 토큰 요청 실패 ({code})'**
  String errPsnToken(String code);

  /// No description provided for @errPsnNoToken.
  ///
  /// In ko, this message translates to:
  /// **'PSN 응답에 토큰이 없습니다'**
  String get errPsnNoToken;

  /// No description provided for @errPsnAccount.
  ///
  /// In ko, this message translates to:
  /// **'PSN 계정 정보 요청 실패 ({code})'**
  String errPsnAccount(String code);

  /// No description provided for @errPsnNoAccountId.
  ///
  /// In ko, this message translates to:
  /// **'PSN 응답에 계정 ID가 없습니다'**
  String get errPsnNoAccountId;

  /// No description provided for @registNoResponse.
  ///
  /// In ko, this message translates to:
  /// **'콘솔이 응답하지 않습니다'**
  String get registNoResponse;

  /// No description provided for @registCheckPin.
  ///
  /// In ko, this message translates to:
  /// **'등록에 실패했습니다. PIN과 PSN 계정을 확인해 주세요'**
  String get registCheckPin;

  /// No description provided for @controllerTest.
  ///
  /// In ko, this message translates to:
  /// **'컨트롤러 테스트'**
  String get controllerTest;

  /// No description provided for @psnUnlink.
  ///
  /// In ko, this message translates to:
  /// **'PSN 계정 연결 해제'**
  String get psnUnlink;

  /// No description provided for @homeWakePsnHint.
  ///
  /// In ko, this message translates to:
  /// **'인터넷(PSN)으로 연결하는 콘솔은 「연결」을 누르면 켜지면서 연결돼요'**
  String get homeWakePsnHint;

  /// No description provided for @homePsnConsoleNotFound.
  ///
  /// In ko, this message translates to:
  /// **'PSN 콘솔 목록에서 그 콘솔을 찾지 못했습니다'**
  String get homePsnConsoleNotFound;

  /// No description provided for @homeRegisteredNotFound.
  ///
  /// In ko, this message translates to:
  /// **'등록한 콘솔을 찾지 못했습니다'**
  String get homeRegisteredNotFound;

  /// No description provided for @homeAlreadyOn.
  ///
  /// In ko, this message translates to:
  /// **'콘솔이 이미 켜져 있어요'**
  String get homeAlreadyOn;

  /// No description provided for @homeLanNotFound.
  ///
  /// In ko, this message translates to:
  /// **'같은 와이파이에서 콘솔을 찾지 못했습니다'**
  String get homeLanNotFound;

  /// No description provided for @homeWaking.
  ///
  /// In ko, this message translates to:
  /// **'{name}을(를) 켜는 중이에요'**
  String homeWaking(String name);

  /// No description provided for @homeWakeFailedLan.
  ///
  /// In ko, this message translates to:
  /// **'콘솔이 켜지지 않았습니다. 같은 와이파이인지 확인해 주세요'**
  String get homeWakeFailedLan;

  /// No description provided for @homePsnListFailed.
  ///
  /// In ko, this message translates to:
  /// **'PSN 콘솔 목록을 불러오지 못했습니다 ({error})'**
  String homePsnListFailed(String error);

  /// No description provided for @homeLanSearchFailed.
  ///
  /// In ko, this message translates to:
  /// **'같은 와이파이의 콘솔을 찾지 못했습니다 ({error})'**
  String homeLanSearchFailed(String error);

  /// No description provided for @homePsnExpired.
  ///
  /// In ko, this message translates to:
  /// **'PSN 로그인이 만료되었습니다. 다시 로그인해 주세요'**
  String get homePsnExpired;

  /// No description provided for @connectFailed.
  ///
  /// In ko, this message translates to:
  /// **'연결하지 못했습니다: {error}'**
  String connectFailed(String error);

  /// No description provided for @homeWakeFailedRemote.
  ///
  /// In ko, this message translates to:
  /// **'콘솔이 켜지지 않았습니다. 콘솔의 리모트 플레이 설정을 확인해 주세요'**
  String get homeWakeFailedRemote;

  /// No description provided for @homeSectionPsn.
  ///
  /// In ko, this message translates to:
  /// **'내 PSN 계정의 콘솔 · 어디서나 연결'**
  String get homeSectionPsn;

  /// No description provided for @homePsnLoading.
  ///
  /// In ko, this message translates to:
  /// **'PSN에서 콘솔을 불러오는 중입니다.'**
  String get homePsnLoading;

  /// No description provided for @homePsnEmpty.
  ///
  /// In ko, this message translates to:
  /// **'PSN 계정에 연결된 콘솔이 없습니다.'**
  String get homePsnEmpty;

  /// No description provided for @statusPsnAvailable.
  ///
  /// In ko, this message translates to:
  /// **'PSN 연결 가능'**
  String get statusPsnAvailable;

  /// No description provided for @statusRemotePlayOff.
  ///
  /// In ko, this message translates to:
  /// **'리모트 플레이 꺼짐'**
  String get statusRemotePlayOff;

  /// No description provided for @homeSectionLan.
  ///
  /// In ko, this message translates to:
  /// **'같은 와이파이의 콘솔'**
  String get homeSectionLan;

  /// No description provided for @homeLanNoPermission.
  ///
  /// In ko, this message translates to:
  /// **'주변 기기(로컬 네트워크) 권한이 없어 같은 와이파이의 콘솔을 찾을 수 없습니다. 설정 > 애플리케이션 > KZ remote > 권한에서 허용하면 됩니다. 집 밖 연결은 위 PSN 목록으로 됩니다.'**
  String get homeLanNoPermission;

  /// No description provided for @homeLanSearching.
  ///
  /// In ko, this message translates to:
  /// **'콘솔을 찾는 중입니다. 휴대폰과 콘솔이 같은 와이파이에 있어야 합니다.'**
  String get homeLanSearching;

  /// No description provided for @homeLanNotFoundHint.
  ///
  /// In ko, this message translates to:
  /// **'같은 와이파이에서 콘솔을 찾지 못했습니다. 집 밖이라면 위 PSN 목록에서 연결하면 됩니다.'**
  String get homeLanNotFoundHint;

  /// No description provided for @statusOn.
  ///
  /// In ko, this message translates to:
  /// **'켜짐'**
  String get statusOn;

  /// No description provided for @statusStandby.
  ///
  /// In ko, this message translates to:
  /// **'대기 모드'**
  String get statusStandby;

  /// No description provided for @statusChecking.
  ///
  /// In ko, this message translates to:
  /// **'확인 중'**
  String get statusChecking;

  /// No description provided for @homeSectionRegistered.
  ///
  /// In ko, this message translates to:
  /// **'등록한 콘솔'**
  String get homeSectionRegistered;

  /// No description provided for @statusNotFound.
  ///
  /// In ko, this message translates to:
  /// **'찾을 수 없음'**
  String get statusNotFound;

  /// No description provided for @accountCardTitle.
  ///
  /// In ko, this message translates to:
  /// **'PSN 계정 연결'**
  String get accountCardTitle;

  /// No description provided for @accountCardBody.
  ///
  /// In ko, this message translates to:
  /// **'콘솔을 등록하려면 콘솔에 로그인된 PSN 계정이 필요합니다.'**
  String get accountCardBody;

  /// No description provided for @psnLogin.
  ///
  /// In ko, this message translates to:
  /// **'PSN 로그인'**
  String get psnLogin;

  /// No description provided for @psnLoginBrowserHint.
  ///
  /// In ko, this message translates to:
  /// **'브라우저에서 로그인을 마치면 \"redirect\" 페이지가 나옵니다. 거기서 공유 → KZ remote를 누르거나, 주소를 복사해서 돌아오면 됩니다.'**
  String get psnLoginBrowserHint;

  /// No description provided for @psnLoginPasskey.
  ///
  /// In ko, this message translates to:
  /// **'패스키로 로그인 (브라우저)'**
  String get psnLoginPasskey;

  /// No description provided for @padTestPrompt.
  ///
  /// In ko, this message translates to:
  /// **'컨트롤러 버튼을 아무거나 눌러 보세요.'**
  String get padTestPrompt;

  /// No description provided for @padTestConnected.
  ///
  /// In ko, this message translates to:
  /// **'연결된 컨트롤러: {device}'**
  String padTestConnected(String device);

  /// No description provided for @padTestSwapped.
  ///
  /// In ko, this message translates to:
  /// **'A↔B, X↔Y 바꿔서 보내는 중'**
  String get padTestSwapped;

  /// No description provided for @padTestStraight.
  ///
  /// In ko, this message translates to:
  /// **'버튼을 그대로 보내는 중'**
  String get padTestStraight;

  /// No description provided for @padStickLeftL3.
  ///
  /// In ko, this message translates to:
  /// **'왼쪽 스틱 (L3)'**
  String get padStickLeftL3;

  /// No description provided for @padStickRightR3.
  ///
  /// In ko, this message translates to:
  /// **'오른쪽 스틱 (R3)'**
  String get padStickRightR3;

  /// No description provided for @padTestRaw.
  ///
  /// In ko, this message translates to:
  /// **'컨트롤러가 보낸 원래 신호'**
  String get padTestRaw;

  /// No description provided for @padShare.
  ///
  /// In ko, this message translates to:
  /// **'공유'**
  String get padShare;

  /// No description provided for @padOptions.
  ///
  /// In ko, this message translates to:
  /// **'옵션'**
  String get padOptions;

  /// No description provided for @padTouchpad.
  ///
  /// In ko, this message translates to:
  /// **'터치패드'**
  String get padTouchpad;

  /// No description provided for @padDpad.
  ///
  /// In ko, this message translates to:
  /// **'방향키'**
  String get padDpad;

  /// No description provided for @padLeftStick.
  ///
  /// In ko, this message translates to:
  /// **'왼쪽 스틱'**
  String get padLeftStick;

  /// No description provided for @padRightStick.
  ///
  /// In ko, this message translates to:
  /// **'오른쪽 스틱'**
  String get padRightStick;

  /// No description provided for @registPinRequired.
  ///
  /// In ko, this message translates to:
  /// **'PIN 8자리를 입력해 주세요'**
  String get registPinRequired;

  /// No description provided for @registFailed.
  ///
  /// In ko, this message translates to:
  /// **'등록에 실패했습니다: {error}'**
  String registFailed(String error);

  /// No description provided for @registPathPs5.
  ///
  /// In ko, this message translates to:
  /// **'설정 > 시스템 > 리모트 플레이 > 기기 연결'**
  String get registPathPs5;

  /// No description provided for @registPathPs4.
  ///
  /// In ko, this message translates to:
  /// **'설정 > 리모트 플레이 연결 설정 > 기기 추가'**
  String get registPathPs4;

  /// No description provided for @registTitle.
  ///
  /// In ko, this message translates to:
  /// **'콘솔 등록'**
  String get registTitle;

  /// No description provided for @registPrompt.
  ///
  /// In ko, this message translates to:
  /// **'콘솔에서 {path} 로 들어가면 나오는 숫자 8자리를 입력해 주세요.'**
  String registPrompt(String path);

  /// No description provided for @streamConnecting.
  ///
  /// In ko, this message translates to:
  /// **'연결 중'**
  String get streamConnecting;

  /// No description provided for @replaySaving.
  ///
  /// In ko, this message translates to:
  /// **'방금 30초를 사진첩에 저장하는 중입니다'**
  String get replaySaving;

  /// No description provided for @replayEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 담긴 장면이 없어요. 조금 뒤에 다시 눌러 주세요'**
  String get replayEmpty;

  /// No description provided for @replayBusy.
  ///
  /// In ko, this message translates to:
  /// **'앞의 영상을 저장하는 중이에요'**
  String get replayBusy;

  /// No description provided for @saveDenied.
  ///
  /// In ko, this message translates to:
  /// **'사진첩 저장 권한이 없어 저장하지 못했습니다'**
  String get saveDenied;

  /// No description provided for @saveFailed.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했습니다'**
  String get saveFailed;

  /// No description provided for @recordingSavingOnLeave.
  ///
  /// In ko, this message translates to:
  /// **'녹화는 사진첩에 저장하는 중입니다'**
  String get recordingSavingOnLeave;

  /// No description provided for @reconnecting.
  ///
  /// In ko, this message translates to:
  /// **'연결이 끊겨 다시 연결하는 중 ({attempt}/{max})'**
  String reconnecting(String attempt, String max);

  /// No description provided for @connectingPsn.
  ///
  /// In ko, this message translates to:
  /// **'PSN으로 콘솔에 연결 중'**
  String get connectingPsn;

  /// No description provided for @connectingConsole.
  ///
  /// In ko, this message translates to:
  /// **'콘솔과 연결 중'**
  String get connectingConsole;

  /// No description provided for @consoleNoResponse.
  ///
  /// In ko, this message translates to:
  /// **'콘솔이 응답하지 않았어요. 콘솔이 켜져 있는지 확인하고 1~2분 뒤 다시 연결해 주세요.'**
  String get consoleNoResponse;

  /// No description provided for @reconnected.
  ///
  /// In ko, this message translates to:
  /// **'다시 연결했습니다'**
  String get reconnected;

  /// No description provided for @disconnected.
  ///
  /// In ko, this message translates to:
  /// **'연결이 끊겼습니다 ({reason})'**
  String disconnected(String reason);

  /// No description provided for @openingVideo.
  ///
  /// In ko, this message translates to:
  /// **'영상 통로를 여는 중'**
  String get openingVideo;

  /// No description provided for @loginPinWrong.
  ///
  /// In ko, this message translates to:
  /// **'로그인 PIN이 틀렸습니다'**
  String get loginPinWrong;

  /// No description provided for @loginPin.
  ///
  /// In ko, this message translates to:
  /// **'로그인 PIN'**
  String get loginPin;

  /// No description provided for @screenshotSaved.
  ///
  /// In ko, this message translates to:
  /// **'스크린샷을 사진첩(KZ remote)에 저장했습니다'**
  String get screenshotSaved;

  /// No description provided for @screenshotFailed.
  ///
  /// In ko, this message translates to:
  /// **'스크린샷을 저장하지 못했습니다'**
  String get screenshotFailed;

  /// No description provided for @recordDenied.
  ///
  /// In ko, this message translates to:
  /// **'사진첩 저장 권한이 없어 녹화할 수 없습니다'**
  String get recordDenied;

  /// No description provided for @recordStartFailed.
  ///
  /// In ko, this message translates to:
  /// **'녹화를 시작하지 못했습니다'**
  String get recordStartFailed;

  /// No description provided for @recordNothing.
  ///
  /// In ko, this message translates to:
  /// **'녹화된 화면이 없어 저장하지 않았습니다'**
  String get recordNothing;

  /// No description provided for @recordSaving.
  ///
  /// In ko, this message translates to:
  /// **'녹화({time})를 사진첩에 저장하는 중입니다'**
  String recordSaving(String time);

  /// No description provided for @recordSavingShort.
  ///
  /// In ko, this message translates to:
  /// **'녹화를 사진첩에 저장하는 중입니다'**
  String get recordSavingShort;

  /// No description provided for @withRecordSaving.
  ///
  /// In ko, this message translates to:
  /// **'{message} · 녹화는 저장하는 중입니다'**
  String withRecordSaving(String message);

  /// No description provided for @quitting.
  ///
  /// In ko, this message translates to:
  /// **'종료 중'**
  String get quitting;

  /// No description provided for @quitConfirm.
  ///
  /// In ko, this message translates to:
  /// **'리모트 플레이를 끝낼까요?'**
  String get quitConfirm;

  /// No description provided for @continuePlay.
  ///
  /// In ko, this message translates to:
  /// **'계속하기'**
  String get continuePlay;

  /// No description provided for @quit.
  ///
  /// In ko, this message translates to:
  /// **'끝내기'**
  String get quit;

  /// No description provided for @padLayoutSaved.
  ///
  /// In ko, this message translates to:
  /// **'화면 패드 배치를 저장했습니다'**
  String get padLayoutSaved;

  /// No description provided for @padEditHint.
  ///
  /// In ko, this message translates to:
  /// **'움직일 버튼을 끌어 보세요'**
  String get padEditHint;

  /// No description provided for @padSmaller.
  ///
  /// In ko, this message translates to:
  /// **'작게'**
  String get padSmaller;

  /// No description provided for @padBigger.
  ///
  /// In ko, this message translates to:
  /// **'크게'**
  String get padBigger;

  /// No description provided for @padOpacity.
  ///
  /// In ko, this message translates to:
  /// **'투명도'**
  String get padOpacity;

  /// No description provided for @padReset.
  ///
  /// In ko, this message translates to:
  /// **'처음대로'**
  String get padReset;

  /// No description provided for @sectionScreen.
  ///
  /// In ko, this message translates to:
  /// **'화면'**
  String get sectionScreen;

  /// No description provided for @showStats.
  ///
  /// In ko, this message translates to:
  /// **'연결 상태 표시'**
  String get showStats;

  /// No description provided for @showStatsSub.
  ///
  /// In ko, this message translates to:
  /// **'핑·초당 프레임·화질·끊김을 구석에 작게'**
  String get showStatsSub;

  /// No description provided for @videoFit.
  ///
  /// In ko, this message translates to:
  /// **'화면 맞춤'**
  String get videoFit;

  /// No description provided for @fitContain.
  ///
  /// In ko, this message translates to:
  /// **'맞춤'**
  String get fitContain;

  /// No description provided for @fitCover.
  ///
  /// In ko, this message translates to:
  /// **'채우기'**
  String get fitCover;

  /// No description provided for @fitFill.
  ///
  /// In ko, this message translates to:
  /// **'늘리기'**
  String get fitFill;

  /// No description provided for @sectionConnection.
  ///
  /// In ko, this message translates to:
  /// **'연결'**
  String get sectionConnection;

  /// No description provided for @autoReconnect.
  ///
  /// In ko, this message translates to:
  /// **'끊기면 자동으로 다시 연결'**
  String get autoReconnect;

  /// No description provided for @autoReconnectSub.
  ///
  /// In ko, this message translates to:
  /// **'와이파이가 잠깐 끊겨도 최대 3번 다시 붙어요'**
  String get autoReconnectSub;

  /// No description provided for @sectionSave.
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get sectionSave;

  /// No description provided for @replayBuffer.
  ///
  /// In ko, this message translates to:
  /// **'방금 30초 저장'**
  String get replayBuffer;

  /// No description provided for @replayBufferSub.
  ///
  /// In ko, this message translates to:
  /// **'늘 마지막 30초를 담아 두었다가 메뉴의 「방금 30초」로 저장해요'**
  String get replayBufferSub;

  /// No description provided for @sectionControls.
  ///
  /// In ko, this message translates to:
  /// **'조작'**
  String get sectionControls;

  /// No description provided for @padEdit.
  ///
  /// In ko, this message translates to:
  /// **'화면 패드 배치 바꾸기'**
  String get padEdit;

  /// No description provided for @padEditSub.
  ///
  /// In ko, this message translates to:
  /// **'버튼 위치·크기·투명도를 내 손에 맞게'**
  String get padEditSub;

  /// No description provided for @gyroAim.
  ///
  /// In ko, this message translates to:
  /// **'폰 기울여 조준'**
  String get gyroAim;

  /// No description provided for @gyroAimSub.
  ///
  /// In ko, this message translates to:
  /// **'폰을 돌리고 숙이면 오른쪽 스틱이 움직여요'**
  String get gyroAimSub;

  /// No description provided for @sensitivity.
  ///
  /// In ko, this message translates to:
  /// **'감도'**
  String get sensitivity;

  /// No description provided for @invertY.
  ///
  /// In ko, this message translates to:
  /// **'위아래 반대로'**
  String get invertY;

  /// No description provided for @turbo.
  ///
  /// In ko, this message translates to:
  /// **'연사 버튼'**
  String get turbo;

  /// No description provided for @turboSub.
  ///
  /// In ko, this message translates to:
  /// **'고른 버튼은 누르고 있으면 1초에 10번 눌러져요'**
  String get turboSub;

  /// No description provided for @swapAB.
  ///
  /// In ko, this message translates to:
  /// **'컨트롤러 A↔B, X↔Y 바꾸기'**
  String get swapAB;

  /// No description provided for @swapABSub.
  ///
  /// In ko, this message translates to:
  /// **'스위치·엑스박스 배치 컨트롤러용'**
  String get swapABSub;

  /// No description provided for @swapOnToast.
  ///
  /// In ko, this message translates to:
  /// **'컨트롤러 A↔B, X↔Y를 바꿔서 보냅니다'**
  String get swapOnToast;

  /// No description provided for @swapOffToast.
  ///
  /// In ko, this message translates to:
  /// **'컨트롤러 버튼을 그대로 보냅니다'**
  String get swapOffToast;

  /// No description provided for @cantDisplayTitle.
  ///
  /// In ko, this message translates to:
  /// **'콘솔의 지금 화면은 리모트 플레이로 볼 수 없어요'**
  String get cantDisplayTitle;

  /// No description provided for @cantDisplayBody.
  ///
  /// In ko, this message translates to:
  /// **'영상 앱(넷플릭스·유튜브 등)이나 일부 게임 장면은 소니가 막아 둡니다.'**
  String get cantDisplayBody;

  /// No description provided for @goConsoleHome.
  ///
  /// In ko, this message translates to:
  /// **'콘솔 홈 화면으로 가기'**
  String get goConsoleHome;

  /// No description provided for @recordingClock.
  ///
  /// In ko, this message translates to:
  /// **'녹화 {time}'**
  String recordingClock(String time);

  /// No description provided for @hidePad.
  ///
  /// In ko, this message translates to:
  /// **'패드 숨기기'**
  String get hidePad;

  /// No description provided for @showPad.
  ///
  /// In ko, this message translates to:
  /// **'패드 보이기'**
  String get showPad;

  /// No description provided for @unmute.
  ///
  /// In ko, this message translates to:
  /// **'소리 켜기'**
  String get unmute;

  /// No description provided for @mute.
  ///
  /// In ko, this message translates to:
  /// **'소리 끄기'**
  String get mute;

  /// No description provided for @screenshot.
  ///
  /// In ko, this message translates to:
  /// **'스크린샷'**
  String get screenshot;

  /// No description provided for @stopRecording.
  ///
  /// In ko, this message translates to:
  /// **'녹화 끝내기'**
  String get stopRecording;

  /// No description provided for @record.
  ///
  /// In ko, this message translates to:
  /// **'녹화'**
  String get record;

  /// No description provided for @replay30.
  ///
  /// In ko, this message translates to:
  /// **'방금 30초'**
  String get replay30;

  /// No description provided for @statsChecking.
  ///
  /// In ko, this message translates to:
  /// **'상태 확인 중'**
  String get statsChecking;

  /// No description provided for @stats.
  ///
  /// In ko, this message translates to:
  /// **'핑 {rtt}ms · {fps}fps · {mbps}Mbps · 끊김 {loss}%'**
  String stats(String rtt, String fps, String mbps, String loss);

  /// No description provided for @sectionGeneral.
  ///
  /// In ko, this message translates to:
  /// **'일반'**
  String get sectionGeneral;

  /// No description provided for @language.
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In ko, this message translates to:
  /// **'시스템 기본'**
  String get languageSystem;

  /// No description provided for @sectionSupport.
  ///
  /// In ko, this message translates to:
  /// **'지원'**
  String get sectionSupport;

  /// No description provided for @feedback.
  ///
  /// In ko, this message translates to:
  /// **'건의·문의'**
  String get feedback;

  /// No description provided for @feedbackSub.
  ///
  /// In ko, this message translates to:
  /// **'불편한 점이나 바라는 기능을 알려 주세요'**
  String get feedbackSub;

  /// No description provided for @fbCategory.
  ///
  /// In ko, this message translates to:
  /// **'종류'**
  String get fbCategory;

  /// No description provided for @fbSuggestion.
  ///
  /// In ko, this message translates to:
  /// **'건의'**
  String get fbSuggestion;

  /// No description provided for @fbQuestion.
  ///
  /// In ko, this message translates to:
  /// **'문의'**
  String get fbQuestion;

  /// No description provided for @fbBug.
  ///
  /// In ko, this message translates to:
  /// **'오류 신고'**
  String get fbBug;

  /// No description provided for @fbBody.
  ///
  /// In ko, this message translates to:
  /// **'내용'**
  String get fbBody;

  /// No description provided for @fbBodyHint.
  ///
  /// In ko, this message translates to:
  /// **'자세히 적어 주실수록 빨리 도와드릴 수 있어요'**
  String get fbBodyHint;

  /// No description provided for @fbBodyRequired.
  ///
  /// In ko, this message translates to:
  /// **'내용을 입력해 주세요'**
  String get fbBodyRequired;

  /// No description provided for @fbContact.
  ///
  /// In ko, this message translates to:
  /// **'답장 받을 이메일 (선택)'**
  String get fbContact;

  /// No description provided for @fbContactInvalid.
  ///
  /// In ko, this message translates to:
  /// **'이메일 형식을 확인해 주세요'**
  String get fbContactInvalid;

  /// No description provided for @fbDeviceNote.
  ///
  /// In ko, this message translates to:
  /// **'앱 버전과 기기 모델이 함께 전송됩니다.'**
  String get fbDeviceNote;

  /// No description provided for @fbSend.
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get fbSend;

  /// No description provided for @fbSending.
  ///
  /// In ko, this message translates to:
  /// **'보내는 중…'**
  String get fbSending;

  /// No description provided for @fbSent.
  ///
  /// In ko, this message translates to:
  /// **'보내 주셔서 고맙습니다. 꼼꼼히 읽어 볼게요'**
  String get fbSent;

  /// No description provided for @fbFailed.
  ///
  /// In ko, this message translates to:
  /// **'보내지 못했습니다. 인터넷 연결을 확인하고 다시 시도해 주세요'**
  String get fbFailed;

  /// No description provided for @sectionInfo.
  ///
  /// In ko, this message translates to:
  /// **'정보'**
  String get sectionInfo;

  /// No description provided for @version.
  ///
  /// In ko, this message translates to:
  /// **'버전'**
  String get version;

  /// No description provided for @appInfo.
  ///
  /// In ko, this message translates to:
  /// **'앱 정보'**
  String get appInfo;

  /// No description provided for @appInfoSub.
  ///
  /// In ko, this message translates to:
  /// **'버전, 만든 곳, 오픈소스 라이선스'**
  String get appInfoSub;

  /// No description provided for @changelog.
  ///
  /// In ko, this message translates to:
  /// **'업데이트 내역'**
  String get changelog;

  /// No description provided for @changelogSub.
  ///
  /// In ko, this message translates to:
  /// **'버전마다 무엇이 바뀌었는지 볼 수 있어요'**
  String get changelogSub;

  /// No description provided for @appTagline.
  ///
  /// In ko, this message translates to:
  /// **'PS5·PS4를 폰에서 플레이하는 리모트 플레이 앱'**
  String get appTagline;

  /// No description provided for @developer.
  ///
  /// In ko, this message translates to:
  /// **'만든 곳'**
  String get developer;

  /// No description provided for @openSource.
  ///
  /// In ko, this message translates to:
  /// **'오픈소스 라이선스'**
  String get openSource;

  /// No description provided for @currentVersionTag.
  ///
  /// In ko, this message translates to:
  /// **'지금 버전'**
  String get currentVersionTag;

  /// No description provided for @newBadge.
  ///
  /// In ko, this message translates to:
  /// **'새 소식'**
  String get newBadge;

  /// No description provided for @coachNext.
  ///
  /// In ko, this message translates to:
  /// **'다음'**
  String get coachNext;

  /// No description provided for @coachSkip.
  ///
  /// In ko, this message translates to:
  /// **'건너뛰기'**
  String get coachSkip;

  /// No description provided for @coachDone.
  ///
  /// In ko, this message translates to:
  /// **'시작하기'**
  String get coachDone;

  /// No description provided for @coachHomePsnTitle.
  ///
  /// In ko, this message translates to:
  /// **'PSN 계정 연결'**
  String get coachHomePsnTitle;

  /// No description provided for @coachHomePsnBody.
  ///
  /// In ko, this message translates to:
  /// **'PSN에 로그인하면 콘솔을 등록하고, 집 밖에서도 플레이할 수 있어요.'**
  String get coachHomePsnBody;

  /// No description provided for @coachHomeLanTitle.
  ///
  /// In ko, this message translates to:
  /// **'같은 와이파이의 콘솔'**
  String get coachHomeLanTitle;

  /// No description provided for @coachHomeLanBody.
  ///
  /// In ko, this message translates to:
  /// **'폰과 콘솔이 같은 와이파이에 있으면 여기에 자동으로 나타나요. 처음 한 번 등록하면 다음부터 바로 플레이해요.'**
  String get coachHomeLanBody;

  /// No description provided for @coachHomePadTitle.
  ///
  /// In ko, this message translates to:
  /// **'컨트롤러 테스트'**
  String get coachHomePadTitle;

  /// No description provided for @coachHomePadBody.
  ///
  /// In ko, this message translates to:
  /// **'블루투스 컨트롤러를 연결했다면 버튼이 제대로 눌리는지 여기서 확인해요.'**
  String get coachHomePadBody;

  /// No description provided for @coachHomeSettingsTitle.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get coachHomeSettingsTitle;

  /// No description provided for @coachHomeSettingsBody.
  ///
  /// In ko, this message translates to:
  /// **'언어를 바꾸거나, 사용법을 다시 보거나, 건의·문의를 보낼 수 있어요.'**
  String get coachHomeSettingsBody;

  /// No description provided for @coachStreamMenuTitle.
  ///
  /// In ko, this message translates to:
  /// **'메뉴'**
  String get coachStreamMenuTitle;

  /// No description provided for @coachStreamMenuBody.
  ///
  /// In ko, this message translates to:
  /// **'위쪽 가운데 손잡이를 누르면 메뉴가 열려요. 패드 숨기기, 녹화, 설정, 끝내기가 여기 있어요.'**
  String get coachStreamMenuBody;

  /// No description provided for @coachStreamTouchTitle.
  ///
  /// In ko, this message translates to:
  /// **'화면 터치 = 터치패드'**
  String get coachStreamTouchTitle;

  /// No description provided for @coachStreamTouchBody.
  ///
  /// In ko, this message translates to:
  /// **'화면 패드를 숨기면 화면 아무 곳이나 눌러 터치패드를 누를 수 있어요.'**
  String get coachStreamTouchBody;

  /// No description provided for @coachStreamTapTitle.
  ///
  /// In ko, this message translates to:
  /// **'두 번 탭 = 스크린샷'**
  String get coachStreamTapTitle;

  /// No description provided for @coachStreamTapBody.
  ///
  /// In ko, this message translates to:
  /// **'화면 빈 곳을 빠르게 두 번 누르면 바로 스크린샷을 저장해요.'**
  String get coachStreamTapBody;

  /// No description provided for @coachStreamHoldTitle.
  ///
  /// In ko, this message translates to:
  /// **'길게 누르기 = 녹화'**
  String get coachStreamHoldTitle;

  /// No description provided for @coachStreamHoldBody.
  ///
  /// In ko, this message translates to:
  /// **'화면 빈 곳을 1초 동안 누르고 있으면 녹화가 시작되고, 한 번 더 길게 누르면 끝나요.'**
  String get coachStreamHoldBody;

  /// No description provided for @gestureShortcuts.
  ///
  /// In ko, this message translates to:
  /// **'화면 제스처로 저장'**
  String get gestureShortcuts;

  /// No description provided for @gestureShortcutsSub.
  ///
  /// In ko, this message translates to:
  /// **'두 번 탭하면 스크린샷, 길게 누르면 녹화 시작·끝'**
  String get gestureShortcutsSub;

  /// No description provided for @guide.
  ///
  /// In ko, this message translates to:
  /// **'사용법'**
  String get guide;

  /// No description provided for @guideSub.
  ///
  /// In ko, this message translates to:
  /// **'연결부터 플레이 중 조작까지'**
  String get guideSub;

  /// No description provided for @guideReplay.
  ///
  /// In ko, this message translates to:
  /// **'처음 안내 다시 보기'**
  String get guideReplay;

  /// No description provided for @guideReplayDone.
  ///
  /// In ko, this message translates to:
  /// **'홈과 플레이 화면에서 안내를 다시 보여 드려요'**
  String get guideReplayDone;

  /// No description provided for @guideConnectTitle.
  ///
  /// In ko, this message translates to:
  /// **'콘솔 연결하기'**
  String get guideConnectTitle;

  /// No description provided for @guideConnectBody.
  ///
  /// In ko, this message translates to:
  /// **'• 콘솔 설정에서 리모트 플레이를 켜 두세요.\n• 같은 와이파이: 홈 화면에 나타난 콘솔을 눌러 한 번 등록하면 다음부터 바로 플레이해요.\n• 집 밖에서: PSN에 로그인하면 인터넷으로 콘솔에 연결해요.\n• 콘솔이 대기 모드면 앱이 깨워서 연결해요.'**
  String get guideConnectBody;

  /// No description provided for @guidePlayTitle.
  ///
  /// In ko, this message translates to:
  /// **'플레이 중 조작'**
  String get guidePlayTitle;

  /// No description provided for @guidePlayBody.
  ///
  /// In ko, this message translates to:
  /// **'• 위쪽 가운데 손잡이: 메뉴 열기\n• 화면 패드를 숨긴 상태에서 화면 누르기: 터치패드\n• 빈 곳 두 번 탭: 스크린샷\n• 빈 곳 1초 길게 누르기: 녹화 시작·끝\n• 화면 스틱 두 번 탭: L3·R3\n• 뒤로 가기: 플레이 끝내기'**
  String get guidePlayBody;

  /// No description provided for @guidePadTitle.
  ///
  /// In ko, this message translates to:
  /// **'화면 패드와 컨트롤러'**
  String get guidePadTitle;

  /// No description provided for @guidePadBody.
  ///
  /// In ko, this message translates to:
  /// **'• 플레이 중 메뉴 → 설정 → 「화면 패드 배치 바꾸기」에서 버튼 위치·크기·투명도를 바꿀 수 있어요.\n• 블루투스 컨트롤러를 연결하면 화면 패드가 자동으로 숨겨져요.\n• 홈 화면 오른쪽 위 컨트롤러 아이콘에서 버튼이 잘 눌리는지 확인할 수 있어요.'**
  String get guidePadBody;

  /// No description provided for @guideExtrasTitle.
  ///
  /// In ko, this message translates to:
  /// **'편리한 기능'**
  String get guideExtrasTitle;

  /// No description provided for @guideExtrasBody.
  ///
  /// In ko, this message translates to:
  /// **'• 방금 30초: 메뉴에서 누르면 지난 30초를 영상으로 저장해요.\n• 연결 상태 표시, 화면 맞춤, 자동 재연결, 연사, 기울여 조준은 플레이 중 메뉴 → 설정에서 켜요.\n• 홈 화면 위젯으로 마지막에 쓴 콘솔을 바로 켜고 연결할 수 있어요.'**
  String get guideExtrasBody;

  /// No description provided for @guideTroubleTitle.
  ///
  /// In ko, this message translates to:
  /// **'잘 안 될 때'**
  String get guideTroubleTitle;

  /// No description provided for @guideTroubleBody.
  ///
  /// In ko, this message translates to:
  /// **'• 콘솔이 안 보이면 폰과 콘솔이 같은 와이파이인지 확인하고, 화면을 아래로 당겨 새로 고침하세요.\n• 화면이 가려지면 게임이 리모트 플레이 화면을 막은 거예요. 「콘솔 홈 화면으로 가기」를 누르세요.\n• 자주 끊기면 5GHz 와이파이를 쓰거나 콘솔을 유선으로 연결해 보세요.\n• 그래도 안 되면 설정 → 건의·문의로 알려 주세요.'**
  String get guideTroubleBody;

  /// No description provided for @privacyPolicy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보처리방침'**
  String get privacyPolicy;

  /// No description provided for @adPrivacy.
  ///
  /// In ko, this message translates to:
  /// **'광고 개인정보 선택'**
  String get adPrivacy;

  /// No description provided for @adPrivacySub.
  ///
  /// In ko, this message translates to:
  /// **'광고 맞춤 설정 동의를 바꿀 수 있어요'**
  String get adPrivacySub;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
