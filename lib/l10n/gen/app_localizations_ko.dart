// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get cancel => '취소';

  @override
  String get ok => '확인';

  @override
  String get save => '저장';

  @override
  String get close => '닫기';

  @override
  String get retry => '다시 시도';

  @override
  String get delete => '삭제';

  @override
  String get register => '등록';

  @override
  String get play => '플레이';

  @override
  String get settings => '설정';

  @override
  String get gateMaintenanceTitle => '점검 중이에요';

  @override
  String get gateMaintenanceBody => '더 나은 서비스를 위해 점검하고 있어요.\n잠시 뒤 다시 시도해 주세요.';

  @override
  String get gateUpdateTitle => '새 버전이 나왔어요';

  @override
  String get gateUpdateBody => '계속 쓰려면 최신 버전으로 업데이트해 주세요.';

  @override
  String get gateUpdateAction => '업데이트하러 가기';

  @override
  String errPsnToken(String code) {
    return 'PSN 토큰 요청 실패 ($code)';
  }

  @override
  String get errPsnNoToken => 'PSN 응답에 토큰이 없습니다';

  @override
  String errPsnAccount(String code) {
    return 'PSN 계정 정보 요청 실패 ($code)';
  }

  @override
  String get errPsnNoAccountId => 'PSN 응답에 계정 ID가 없습니다';

  @override
  String get registNoResponse => '콘솔이 응답하지 않습니다';

  @override
  String get registCheckPin => '등록에 실패했습니다. PIN과 PSN 계정을 확인해 주세요';

  @override
  String get controllerTest => '컨트롤러 테스트';

  @override
  String get psnUnlink => 'PSN 계정 연결 해제';

  @override
  String get homeWakePsnHint => '인터넷(PSN)으로 연결하는 콘솔은 「연결」을 누르면 켜지면서 연결돼요';

  @override
  String get homePsnConsoleNotFound => 'PSN 콘솔 목록에서 그 콘솔을 찾지 못했습니다';

  @override
  String get homeRegisteredNotFound => '등록한 콘솔을 찾지 못했습니다';

  @override
  String get homeAlreadyOn => '콘솔이 이미 켜져 있어요';

  @override
  String get homeLanNotFound => '같은 와이파이에서 콘솔을 찾지 못했습니다';

  @override
  String homeWaking(String name) {
    return '$name을(를) 켜는 중이에요';
  }

  @override
  String get homeWakeFailedLan => '콘솔이 켜지지 않았습니다. 같은 와이파이인지 확인해 주세요';

  @override
  String homePsnListFailed(String error) {
    return 'PSN 콘솔 목록을 불러오지 못했습니다 ($error)';
  }

  @override
  String homeLanSearchFailed(String error) {
    return '같은 와이파이의 콘솔을 찾지 못했습니다 ($error)';
  }

  @override
  String get homePsnExpired => 'PSN 로그인이 만료되었습니다. 다시 로그인해 주세요';

  @override
  String connectFailed(String error) {
    return '연결하지 못했습니다: $error';
  }

  @override
  String get homeWakeFailedRemote => '콘솔이 켜지지 않았습니다. 콘솔의 리모트 플레이 설정을 확인해 주세요';

  @override
  String get homeSectionPsn => '내 PSN 계정의 콘솔 · 어디서나 연결';

  @override
  String get homePsnLoading => 'PSN에서 콘솔을 불러오는 중입니다.';

  @override
  String get homePsnEmpty => 'PSN 계정에 연결된 콘솔이 없습니다.';

  @override
  String get statusPsnAvailable => 'PSN 연결 가능';

  @override
  String get statusRemotePlayOff => '리모트 플레이 꺼짐';

  @override
  String get homeSectionLan => '같은 와이파이의 콘솔';

  @override
  String get homeLanNoPermission =>
      '주변 기기(로컬 네트워크) 권한이 없어 같은 와이파이의 콘솔을 찾을 수 없습니다. 설정 > 애플리케이션 > KZ remote > 권한에서 허용하면 됩니다. 집 밖 연결은 위 PSN 목록으로 됩니다.';

  @override
  String get homeLanSearching => '콘솔을 찾는 중입니다. 휴대폰과 콘솔이 같은 와이파이에 있어야 합니다.';

  @override
  String get homeLanNotFoundHint =>
      '같은 와이파이에서 콘솔을 찾지 못했습니다. 집 밖이라면 위 PSN 목록에서 연결하면 됩니다.';

  @override
  String get statusOn => '켜짐';

  @override
  String get statusStandby => '대기 모드';

  @override
  String get statusChecking => '확인 중';

  @override
  String get homeSectionRegistered => '등록한 콘솔';

  @override
  String get statusNotFound => '찾을 수 없음';

  @override
  String get accountCardTitle => 'PSN 계정 연결';

  @override
  String get accountCardBody => '콘솔을 등록하려면 콘솔에 로그인된 PSN 계정이 필요합니다.';

  @override
  String get psnLogin => 'PSN 로그인';

  @override
  String get psnLoginBrowserHint =>
      '브라우저에서 로그인을 마치면 \"redirect\" 페이지가 나옵니다. 거기서 공유 → KZ remote를 누르거나, 주소를 복사해서 돌아오면 됩니다.';

  @override
  String get psnLoginPasskey => '패스키로 로그인 (브라우저)';

  @override
  String get padTestPrompt => '컨트롤러 버튼을 아무거나 눌러 보세요.';

  @override
  String padTestConnected(String device) {
    return '연결된 컨트롤러: $device';
  }

  @override
  String get padTestSwapped => 'A↔B, X↔Y 바꿔서 보내는 중';

  @override
  String get padTestStraight => '버튼을 그대로 보내는 중';

  @override
  String get padStickLeftL3 => '왼쪽 스틱 (L3)';

  @override
  String get padStickRightR3 => '오른쪽 스틱 (R3)';

  @override
  String get padTestRaw => '컨트롤러가 보낸 원래 신호';

  @override
  String get padShare => '공유';

  @override
  String get padOptions => '옵션';

  @override
  String get padTouchpad => '터치패드';

  @override
  String get padDpad => '방향키';

  @override
  String get padLeftStick => '왼쪽 스틱';

  @override
  String get padRightStick => '오른쪽 스틱';

  @override
  String get registPinRequired => 'PIN 8자리를 입력해 주세요';

  @override
  String registFailed(String error) {
    return '등록에 실패했습니다: $error';
  }

  @override
  String get registPathPs5 => '설정 > 시스템 > 리모트 플레이 > 기기 연결';

  @override
  String get registPathPs4 => '설정 > 리모트 플레이 연결 설정 > 기기 추가';

  @override
  String get registTitle => '콘솔 등록';

  @override
  String registPrompt(String path) {
    return '콘솔에서 $path 로 들어가면 나오는 숫자 8자리를 입력해 주세요.';
  }

  @override
  String get streamConnecting => '연결 중';

  @override
  String get replaySaving => '방금 30초를 사진첩에 저장하는 중입니다';

  @override
  String get replayEmpty => '아직 담긴 장면이 없어요. 조금 뒤에 다시 눌러 주세요';

  @override
  String get replayBusy => '앞의 영상을 저장하는 중이에요';

  @override
  String get saveDenied => '사진첩 저장 권한이 없어 저장하지 못했습니다';

  @override
  String get saveFailed => '저장하지 못했습니다';

  @override
  String get recordingSavingOnLeave => '녹화는 사진첩에 저장하는 중입니다';

  @override
  String reconnecting(String attempt, String max) {
    return '연결이 끊겨 다시 연결하는 중 ($attempt/$max)';
  }

  @override
  String get connectingPsn => 'PSN으로 콘솔에 연결 중';

  @override
  String get connectingConsole => '콘솔과 연결 중';

  @override
  String get consoleNoResponse =>
      '콘솔이 응답하지 않았어요. 콘솔이 켜져 있는지 확인하고 1~2분 뒤 다시 연결해 주세요.';

  @override
  String get reconnected => '다시 연결했습니다';

  @override
  String disconnected(String reason) {
    return '연결이 끊겼습니다 ($reason)';
  }

  @override
  String get openingVideo => '영상 통로를 여는 중';

  @override
  String get loginPinWrong => '로그인 PIN이 틀렸습니다';

  @override
  String get loginPin => '로그인 PIN';

  @override
  String get screenshotSaved => '스크린샷을 사진첩(KZ remote)에 저장했습니다';

  @override
  String get screenshotFailed => '스크린샷을 저장하지 못했습니다';

  @override
  String get recordDenied => '사진첩 저장 권한이 없어 녹화할 수 없습니다';

  @override
  String get recordStartFailed => '녹화를 시작하지 못했습니다';

  @override
  String get recordNothing => '녹화된 화면이 없어 저장하지 않았습니다';

  @override
  String recordSaving(String time) {
    return '녹화($time)를 사진첩에 저장하는 중입니다';
  }

  @override
  String get recordSavingShort => '녹화를 사진첩에 저장하는 중입니다';

  @override
  String withRecordSaving(String message) {
    return '$message · 녹화는 저장하는 중입니다';
  }

  @override
  String get quitting => '종료 중';

  @override
  String get quitConfirm => '리모트 플레이를 끝낼까요?';

  @override
  String get continuePlay => '계속하기';

  @override
  String get quit => '끝내기';

  @override
  String get padLayoutSaved => '화면 패드 배치를 저장했습니다';

  @override
  String get padEditHint => '움직일 버튼을 끌어 보세요';

  @override
  String get padSmaller => '작게';

  @override
  String get padBigger => '크게';

  @override
  String get padOpacity => '투명도';

  @override
  String get padReset => '처음대로';

  @override
  String get sectionScreen => '화면';

  @override
  String get showStats => '연결 상태 표시';

  @override
  String get showStatsSub => '핑·초당 프레임·화질·끊김을 구석에 작게';

  @override
  String get videoFit => '화면 맞춤';

  @override
  String get fitContain => '맞춤';

  @override
  String get fitCover => '채우기';

  @override
  String get fitFill => '늘리기';

  @override
  String get sectionConnection => '연결';

  @override
  String get autoReconnect => '끊기면 자동으로 다시 연결';

  @override
  String get autoReconnectSub => '와이파이가 잠깐 끊겨도 최대 3번 다시 붙어요';

  @override
  String get sectionSave => '저장';

  @override
  String get replayBuffer => '방금 30초 저장';

  @override
  String get replayBufferSub => '늘 마지막 30초를 담아 두었다가 메뉴의 「방금 30초」로 저장해요';

  @override
  String get sectionControls => '조작';

  @override
  String get padEdit => '화면 패드 배치 바꾸기';

  @override
  String get padEditSub => '버튼 위치·크기·투명도를 내 손에 맞게';

  @override
  String get gyroAim => '폰 기울여 조준';

  @override
  String get gyroAimSub => '폰을 돌리고 숙이면 오른쪽 스틱이 움직여요';

  @override
  String get sensitivity => '감도';

  @override
  String get invertY => '위아래 반대로';

  @override
  String get turbo => '연사 버튼';

  @override
  String get turboSub => '고른 버튼은 누르고 있으면 1초에 10번 눌러져요';

  @override
  String get swapAB => '컨트롤러 A↔B, X↔Y 바꾸기';

  @override
  String get swapABSub => '스위치·엑스박스 배치 컨트롤러용';

  @override
  String get swapOnToast => '컨트롤러 A↔B, X↔Y를 바꿔서 보냅니다';

  @override
  String get swapOffToast => '컨트롤러 버튼을 그대로 보냅니다';

  @override
  String get cantDisplayTitle => '콘솔의 지금 화면은 리모트 플레이로 볼 수 없어요';

  @override
  String get cantDisplayBody => '영상 앱(넷플릭스·유튜브 등)이나 일부 게임 장면은 소니가 막아 둡니다.';

  @override
  String get goConsoleHome => '콘솔 홈 화면으로 가기';

  @override
  String recordingClock(String time) {
    return '녹화 $time';
  }

  @override
  String get hidePad => '패드 숨기기';

  @override
  String get showPad => '패드 보이기';

  @override
  String get unmute => '소리 켜기';

  @override
  String get mute => '소리 끄기';

  @override
  String get screenshot => '스크린샷';

  @override
  String get stopRecording => '녹화 끝내기';

  @override
  String get record => '녹화';

  @override
  String get replay30 => '방금 30초';

  @override
  String get statsChecking => '상태 확인 중';

  @override
  String stats(String rtt, String fps, String mbps, String loss) {
    return '핑 ${rtt}ms · ${fps}fps · ${mbps}Mbps · 끊김 $loss%';
  }

  @override
  String get sectionGeneral => '일반';

  @override
  String get language => '언어';

  @override
  String get languageSystem => '시스템 기본';

  @override
  String get sectionSupport => '지원';

  @override
  String get feedback => '건의·문의';

  @override
  String get feedbackSub => '불편한 점이나 바라는 기능을 알려 주세요';

  @override
  String get fbCategory => '종류';

  @override
  String get fbSuggestion => '건의';

  @override
  String get fbQuestion => '문의';

  @override
  String get fbBug => '오류 신고';

  @override
  String get fbBody => '내용';

  @override
  String get fbBodyHint => '자세히 적어 주실수록 빨리 도와드릴 수 있어요';

  @override
  String get fbBodyRequired => '내용을 입력해 주세요';

  @override
  String get fbContact => '답장 받을 이메일 (선택)';

  @override
  String get fbContactInvalid => '이메일 형식을 확인해 주세요';

  @override
  String get fbDeviceNote => '앱 버전과 기기 모델이 함께 전송됩니다.';

  @override
  String get fbSend => '보내기';

  @override
  String get fbSending => '보내는 중…';

  @override
  String get fbSent => '보내 주셔서 고맙습니다. 꼼꼼히 읽어 볼게요';

  @override
  String get fbFailed => '보내지 못했습니다. 인터넷 연결을 확인하고 다시 시도해 주세요';

  @override
  String get sectionInfo => '정보';

  @override
  String get version => '버전';

  @override
  String get appInfo => '앱 정보';

  @override
  String get appInfoSub => '버전, 만든 곳, 오픈소스 라이선스';

  @override
  String get changelog => '업데이트 내역';

  @override
  String get changelogSub => '버전마다 무엇이 바뀌었는지 볼 수 있어요';

  @override
  String get appTagline => 'PS5·PS4를 폰에서 플레이하는 리모트 플레이 앱';

  @override
  String get developer => '만든 곳';

  @override
  String get openSource => '오픈소스 라이선스';

  @override
  String get currentVersionTag => '지금 버전';

  @override
  String get newBadge => '새 소식';

  @override
  String get coachNext => '다음';

  @override
  String get coachSkip => '건너뛰기';

  @override
  String get coachDone => '시작하기';

  @override
  String get coachHomePsnTitle => 'PSN 계정 연결';

  @override
  String get coachHomePsnBody => 'PSN에 로그인하면 콘솔을 등록하고, 집 밖에서도 플레이할 수 있어요.';

  @override
  String get coachHomeLanTitle => '같은 와이파이의 콘솔';

  @override
  String get coachHomeLanBody =>
      '폰과 콘솔이 같은 와이파이에 있으면 여기에 자동으로 나타나요. 처음 한 번 등록하면 다음부터 바로 플레이해요.';

  @override
  String get coachHomePadTitle => '컨트롤러 테스트';

  @override
  String get coachHomePadBody => '블루투스 컨트롤러를 연결했다면 버튼이 제대로 눌리는지 여기서 확인해요.';

  @override
  String get coachHomeSettingsTitle => '설정';

  @override
  String get coachHomeSettingsBody => '언어를 바꾸거나, 사용법을 다시 보거나, 건의·문의를 보낼 수 있어요.';

  @override
  String get coachStreamMenuTitle => '메뉴';

  @override
  String get coachStreamMenuBody =>
      '위쪽 가운데 손잡이를 누르면 메뉴가 열려요. 패드 숨기기, 녹화, 설정, 끝내기가 여기 있어요.';

  @override
  String get coachStreamTouchTitle => '화면 터치 = 터치패드';

  @override
  String get coachStreamTouchBody => '화면 패드를 숨기면 화면 아무 곳이나 눌러 터치패드를 누를 수 있어요.';

  @override
  String get coachStreamTapTitle => '두 번 탭 = 스크린샷';

  @override
  String get coachStreamTapBody => '화면 빈 곳을 빠르게 두 번 누르면 바로 스크린샷을 저장해요.';

  @override
  String get coachStreamHoldTitle => '길게 누르기 = 녹화';

  @override
  String get coachStreamHoldBody =>
      '화면 빈 곳을 1초 동안 누르고 있으면 녹화가 시작되고, 한 번 더 길게 누르면 끝나요.';

  @override
  String get gestureShortcuts => '화면 제스처로 저장';

  @override
  String get gestureShortcutsSub => '두 번 탭하면 스크린샷, 길게 누르면 녹화 시작·끝';

  @override
  String get guide => '사용법';

  @override
  String get guideSub => '연결부터 플레이 중 조작까지';

  @override
  String get guideReplay => '처음 안내 다시 보기';

  @override
  String get guideReplayDone => '홈과 플레이 화면에서 안내를 다시 보여 드려요';

  @override
  String get guideConnectTitle => '콘솔 연결하기';

  @override
  String get guideConnectBody =>
      '• 콘솔 설정에서 리모트 플레이를 켜 두세요.\n• 같은 와이파이: 홈 화면에 나타난 콘솔을 눌러 한 번 등록하면 다음부터 바로 플레이해요.\n• 집 밖에서: PSN에 로그인하면 인터넷으로 콘솔에 연결해요.\n• 콘솔이 대기 모드면 앱이 깨워서 연결해요.';

  @override
  String get guidePlayTitle => '플레이 중 조작';

  @override
  String get guidePlayBody =>
      '• 위쪽 가운데 손잡이: 메뉴 열기\n• 화면 패드를 숨긴 상태에서 화면 누르기: 터치패드\n• 빈 곳 두 번 탭: 스크린샷\n• 빈 곳 1초 길게 누르기: 녹화 시작·끝\n• 화면 스틱 두 번 탭: L3·R3\n• 뒤로 가기: 플레이 끝내기';

  @override
  String get guidePadTitle => '화면 패드와 컨트롤러';

  @override
  String get guidePadBody =>
      '• 플레이 중 메뉴 → 설정 → 「화면 패드 배치 바꾸기」에서 버튼 위치·크기·투명도를 바꿀 수 있어요.\n• 블루투스 컨트롤러를 연결하면 화면 패드가 자동으로 숨겨져요.\n• 홈 화면 오른쪽 위 컨트롤러 아이콘에서 버튼이 잘 눌리는지 확인할 수 있어요.';

  @override
  String get guideExtrasTitle => '편리한 기능';

  @override
  String get guideExtrasBody =>
      '• 방금 30초: 메뉴에서 누르면 지난 30초를 영상으로 저장해요.\n• 연결 상태 표시, 화면 맞춤, 자동 재연결, 연사, 기울여 조준은 플레이 중 메뉴 → 설정에서 켜요.\n• 홈 화면 위젯으로 마지막에 쓴 콘솔을 바로 켜고 연결할 수 있어요.';

  @override
  String get guideTroubleTitle => '잘 안 될 때';

  @override
  String get guideTroubleBody =>
      '• 콘솔이 안 보이면 폰과 콘솔이 같은 와이파이인지 확인하고, 화면을 아래로 당겨 새로 고침하세요.\n• 화면이 가려지면 게임이 리모트 플레이 화면을 막은 거예요. 「콘솔 홈 화면으로 가기」를 누르세요.\n• 자주 끊기면 5GHz 와이파이를 쓰거나 콘솔을 유선으로 연결해 보세요.\n• 그래도 안 되면 설정 → 건의·문의로 알려 주세요.';

  @override
  String get privacyPolicy => '개인정보처리방침';

  @override
  String get adPrivacy => '광고 개인정보 선택';

  @override
  String get adPrivacySub => '광고 맞춤 설정 동의를 바꿀 수 있어요';
}
