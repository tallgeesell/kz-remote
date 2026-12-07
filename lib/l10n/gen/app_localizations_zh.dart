// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get cancel => '取消';

  @override
  String get ok => '确定';

  @override
  String get save => '保存';

  @override
  String get close => '关闭';

  @override
  String get retry => '重试';

  @override
  String get delete => '删除';

  @override
  String get register => '登记';

  @override
  String get play => '开始游玩';

  @override
  String get settings => '设置';

  @override
  String get gateMaintenanceTitle => '正在维护';

  @override
  String get gateMaintenanceBody => '为了提供更好的服务，我们正在维护。\n请稍后再试。';

  @override
  String get gateUpdateTitle => '有新版本了';

  @override
  String get gateUpdateBody => '请更新到最新版本后继续使用。';

  @override
  String get gateUpdateAction => '前往更新';

  @override
  String errPsnToken(String code) {
    return 'PSN 令牌请求失败（$code）';
  }

  @override
  String get errPsnNoToken => 'PSN 响应中没有令牌';

  @override
  String errPsnAccount(String code) {
    return 'PSN 账号信息请求失败（$code）';
  }

  @override
  String get errPsnNoAccountId => 'PSN 响应中没有账号 ID';

  @override
  String get registNoResponse => '主机没有响应';

  @override
  String get registCheckPin => '登记失败。请检查 PIN 码和 PSN 账号';

  @override
  String get controllerTest => '手柄测试';

  @override
  String get psnUnlink => '解除 PSN 账号关联';

  @override
  String get homeWakePsnHint => '通过互联网（PSN）连接的主机，点“连接”就会开机并连接';

  @override
  String get homePsnConsoleNotFound => '在 PSN 主机列表中找不到该主机';

  @override
  String get homeRegisteredNotFound => '找不到已登记的主机';

  @override
  String get homeAlreadyOn => '主机已经开机了';

  @override
  String get homeLanNotFound => '在同一 Wi-Fi 中找不到主机';

  @override
  String homeWaking(String name) {
    return '正在开启 $name';
  }

  @override
  String get homeWakeFailedLan => '主机没有开机。请确认是否在同一 Wi-Fi';

  @override
  String homePsnListFailed(String error) {
    return '无法加载 PSN 主机列表（$error）';
  }

  @override
  String homeLanSearchFailed(String error) {
    return '无法搜索同一 Wi-Fi 的主机（$error）';
  }

  @override
  String get homePsnExpired => 'PSN 登录已过期，请重新登录';

  @override
  String connectFailed(String error) {
    return '无法连接：$error';
  }

  @override
  String get homeWakeFailedRemote => '主机没有开机。请检查主机的遥控游戏设置';

  @override
  String get homeSectionPsn => '我的 PSN 账号主机 · 随处连接';

  @override
  String get homePsnLoading => '正在从 PSN 加载主机…';

  @override
  String get homePsnEmpty => 'PSN 账号下没有关联的主机。';

  @override
  String get statusPsnAvailable => '可通过 PSN 连接';

  @override
  String get statusRemotePlayOff => '遥控游戏已关闭';

  @override
  String get homeSectionLan => '同一 Wi-Fi 的主机';

  @override
  String get homeLanNoPermission =>
      '没有附近设备（本地网络）权限，无法搜索同一 Wi-Fi 的主机。请在 设置 > 应用 > KZ remote > 权限 中允许。在外面时可通过上方的 PSN 列表连接。';

  @override
  String get homeLanSearching => '正在搜索主机。手机和主机需要连接同一 Wi-Fi。';

  @override
  String get homeLanNotFoundHint => '在同一 Wi-Fi 中没有找到主机。如果不在家，请从上方的 PSN 列表连接。';

  @override
  String get statusOn => '已开机';

  @override
  String get statusStandby => '待机模式';

  @override
  String get statusChecking => '确认中';

  @override
  String get homeSectionRegistered => '已登记的主机';

  @override
  String get statusNotFound => '未找到';

  @override
  String get accountCardTitle => '关联 PSN 账号';

  @override
  String get accountCardBody => '登记主机需要使用主机上已登录的 PSN 账号。';

  @override
  String get psnLogin => '登录 PSN';

  @override
  String get psnLoginBrowserHint =>
      '在浏览器中登录后会出现“redirect”页面。在那里点 分享 → KZ remote，或复制网址后返回。';

  @override
  String get psnLoginPasskey => '使用通行密钥登录（浏览器）';

  @override
  String get padTestPrompt => '请按下手柄上的任意按键。';

  @override
  String padTestConnected(String device) {
    return '已连接的手柄：$device';
  }

  @override
  String get padTestSwapped => '正在交换 A↔B、X↔Y 后发送';

  @override
  String get padTestStraight => '按原样发送按键';

  @override
  String get padStickLeftL3 => '左摇杆（L3）';

  @override
  String get padStickRightR3 => '右摇杆（R3）';

  @override
  String get padTestRaw => '手柄发送的原始信号';

  @override
  String get padShare => '分享';

  @override
  String get padOptions => '选项';

  @override
  String get padTouchpad => '触摸板';

  @override
  String get padDpad => '方向键';

  @override
  String get padLeftStick => '左摇杆';

  @override
  String get padRightStick => '右摇杆';

  @override
  String get registPinRequired => '请输入 8 位 PIN 码';

  @override
  String registFailed(String error) {
    return '登记失败：$error';
  }

  @override
  String get registPathPs5 => '设置 > 系统 > 遥控游戏 > 连接设备';

  @override
  String get registPathPs4 => '设置 > 遥控游戏连接设置 > 添加设备';

  @override
  String get registTitle => '登记主机';

  @override
  String registPrompt(String path) {
    return '请在主机上进入 $path，输入显示的 8 位数字。';
  }

  @override
  String get streamConnecting => '连接中';

  @override
  String get replaySaving => '正在将刚才的 30 秒保存到相册';

  @override
  String get replayEmpty => '还没有录到画面，请稍后再试';

  @override
  String get replayBusy => '正在保存上一段视频';

  @override
  String get saveDenied => '没有相册存储权限，无法保存';

  @override
  String get saveFailed => '保存失败';

  @override
  String get recordingSavingOnLeave => '正在将录像保存到相册';

  @override
  String reconnecting(String attempt, String max) {
    return '连接中断，正在重新连接（$attempt/$max）';
  }

  @override
  String get connectingPsn => '正在通过 PSN 连接主机';

  @override
  String get connectingConsole => '正在连接主机';

  @override
  String get consoleNoResponse => '主机没有响应。请确认主机已开机，1～2 分钟后再连接。';

  @override
  String get reconnected => '已重新连接';

  @override
  String disconnected(String reason) {
    return '连接已断开（$reason）';
  }

  @override
  String get openingVideo => '正在建立视频通道';

  @override
  String get loginPinWrong => '登录密码错误';

  @override
  String get loginPin => '登录密码';

  @override
  String get screenshotSaved => '截图已保存到相册（KZ remote）';

  @override
  String get screenshotFailed => '截图保存失败';

  @override
  String get recordDenied => '没有相册存储权限，无法录像';

  @override
  String get recordStartFailed => '无法开始录像';

  @override
  String get recordNothing => '没有录到画面，未保存';

  @override
  String recordSaving(String time) {
    return '正在将录像（$time）保存到相册';
  }

  @override
  String get recordSavingShort => '正在将录像保存到相册';

  @override
  String withRecordSaving(String message) {
    return '$message · 正在保存录像';
  }

  @override
  String get quitting => '正在结束';

  @override
  String get quitConfirm => '要结束遥控游戏吗？';

  @override
  String get continuePlay => '继续';

  @override
  String get quit => '结束';

  @override
  String get padLayoutSaved => '已保存屏幕手柄布局';

  @override
  String get padEditHint => '拖动要移动的按键';

  @override
  String get padSmaller => '缩小';

  @override
  String get padBigger => '放大';

  @override
  String get padOpacity => '透明度';

  @override
  String get padReset => '恢复默认';

  @override
  String get sectionScreen => '画面';

  @override
  String get showStats => '显示连接状态';

  @override
  String get showStatsSub => '在角落小字显示延迟、帧率、码率和丢包';

  @override
  String get videoFit => '画面适配';

  @override
  String get fitContain => '适应';

  @override
  String get fitCover => '填满';

  @override
  String get fitFill => '拉伸';

  @override
  String get sectionConnection => '连接';

  @override
  String get autoReconnect => '断线后自动重连';

  @override
  String get autoReconnectSub => 'Wi-Fi 短暂断开时最多重连 3 次';

  @override
  String get sectionSave => '保存';

  @override
  String get replayBuffer => '保存刚才的 30 秒';

  @override
  String get replayBufferSub => '始终保留最近 30 秒，可在菜单的“刚才 30 秒”中保存';

  @override
  String get sectionControls => '操作';

  @override
  String get padEdit => '调整屏幕手柄布局';

  @override
  String get padEditSub => '按自己的习惯调整按键位置、大小和透明度';

  @override
  String get gyroAim => '倾斜手机瞄准';

  @override
  String get gyroAimSub => '转动或倾斜手机即可移动右摇杆';

  @override
  String get sensitivity => '灵敏度';

  @override
  String get invertY => '上下反转';

  @override
  String get turbo => '连发按键';

  @override
  String get turboSub => '选中的按键按住后每秒触发 10 次';

  @override
  String get swapAB => '交换手柄 A↔B、X↔Y';

  @override
  String get swapABSub => '适用于 Switch / Xbox 布局手柄';

  @override
  String get swapOnToast => '将交换手柄 A↔B、X↔Y 后发送';

  @override
  String get swapOffToast => '按原样发送手柄按键';

  @override
  String get cantDisplayTitle => '主机当前画面无法通过遥控游戏显示';

  @override
  String get cantDisplayBody => '视频应用（Netflix、YouTube 等）和部分游戏画面被索尼限制。';

  @override
  String get goConsoleHome => '前往主机主页';

  @override
  String recordingClock(String time) {
    return '录像 $time';
  }

  @override
  String get hidePad => '隐藏手柄';

  @override
  String get showPad => '显示手柄';

  @override
  String get unmute => '打开声音';

  @override
  String get mute => '关闭声音';

  @override
  String get screenshot => '截图';

  @override
  String get stopRecording => '停止录像';

  @override
  String get record => '录像';

  @override
  String get replay30 => '刚才 30 秒';

  @override
  String get statsChecking => '正在检查状态';

  @override
  String stats(String rtt, String fps, String mbps, String loss) {
    return '延迟 ${rtt}ms · ${fps}fps · ${mbps}Mbps · 丢包 $loss%';
  }

  @override
  String get sectionGeneral => '通用';

  @override
  String get language => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get sectionSupport => '支持';

  @override
  String get feedback => '建议与咨询';

  @override
  String get feedbackSub => '告诉我们不便之处或想要的功能';

  @override
  String get fbCategory => '类型';

  @override
  String get fbSuggestion => '建议';

  @override
  String get fbQuestion => '咨询';

  @override
  String get fbBug => '报告错误';

  @override
  String get fbBody => '内容';

  @override
  String get fbBodyHint => '描述越详细，我们越能尽快帮助您';

  @override
  String get fbBodyRequired => '请输入内容';

  @override
  String get fbContact => '接收回复的邮箱（选填）';

  @override
  String get fbContactInvalid => '请检查邮箱格式';

  @override
  String get fbDeviceNote => '应用版本和设备型号会一并发送。';

  @override
  String get fbSend => '发送';

  @override
  String get fbSending => '发送中…';

  @override
  String get fbSent => '感谢您的反馈，我们会认真阅读';

  @override
  String get fbFailed => '发送失败。请检查网络连接后重试';

  @override
  String get sectionInfo => '关于应用';

  @override
  String get version => '版本';

  @override
  String get appInfo => '应用信息';

  @override
  String get appInfoSub => '版本、开发者、开源许可';

  @override
  String get changelog => '更新记录';

  @override
  String get changelogSub => '查看每个版本的变化';

  @override
  String get appTagline => '在手机上畅玩 PS5·PS4 的遥控游戏应用';

  @override
  String get developer => '开发者';

  @override
  String get openSource => '开源许可';

  @override
  String get currentVersionTag => '当前版本';

  @override
  String get newBadge => '新';

  @override
  String get coachNext => '下一步';

  @override
  String get coachSkip => '跳过';

  @override
  String get coachDone => '开始使用';

  @override
  String get coachHomePsnTitle => '关联 PSN 账号';

  @override
  String get coachHomePsnBody => '登录 PSN 后即可注册主机,在外面也能游玩。';

  @override
  String get coachHomeLanTitle => '同一 Wi-Fi 下的主机';

  @override
  String get coachHomeLanBody => '手机和主机连接同一 Wi-Fi 时,主机会自动显示在这里。注册一次后,下次即可直接游玩。';

  @override
  String get coachHomePadTitle => '手柄测试';

  @override
  String get coachHomePadBody => '连接了蓝牙手柄?可以在这里检查按键是否正常。';

  @override
  String get coachHomeSettingsTitle => '设置';

  @override
  String get coachHomeSettingsBody => '可以更改语言、重新查看使用方法,或发送建议和咨询。';

  @override
  String get coachStreamMenuTitle => '菜单';

  @override
  String get coachStreamMenuBody => '点击顶部中间的把手打开菜单。隐藏按键、录像、设置和退出都在这里。';

  @override
  String get coachStreamTouchTitle => '触摸屏幕 = 触摸板';

  @override
  String get coachStreamTouchBody => '隐藏屏幕手柄后,点击屏幕任意位置即可按下触摸板。';

  @override
  String get coachStreamTapTitle => '双击 = 截图';

  @override
  String get coachStreamTapBody => '快速双击画面空白处即可保存截图。';

  @override
  String get coachStreamHoldTitle => '长按 = 录像';

  @override
  String get coachStreamHoldBody => '长按画面空白处 1 秒开始录像,再次长按即可结束。';

  @override
  String get gestureShortcuts => '用屏幕手势保存';

  @override
  String get gestureShortcutsSub => '双击截图,长按开始或结束录像';

  @override
  String get guide => '使用方法';

  @override
  String get guideSub => '从连接到游玩中的操作';

  @override
  String get guideReplay => '重新查看新手引导';

  @override
  String get guideReplayDone => '将在主页和游玩画面再次显示引导';

  @override
  String get guideConnectTitle => '连接主机';

  @override
  String get guideConnectBody =>
      '• 请在主机设置中开启遥控游戏。\n• 同一 Wi-Fi:点击主页上出现的主机并注册一次,之后即可直接游玩。\n• 在外面:登录 PSN 即可通过互联网连接主机。\n• 主机处于待机模式时,应用会唤醒并连接。';

  @override
  String get guidePlayTitle => '游玩中的操作';

  @override
  String get guidePlayBody =>
      '• 顶部中间的把手:打开菜单\n• 隐藏屏幕手柄后点击屏幕:触摸板\n• 双击空白处:截图\n• 长按空白处 1 秒:开始或结束录像\n• 双击屏幕摇杆:L3·R3\n• 返回:结束游玩';

  @override
  String get guidePadTitle => '屏幕手柄与手柄';

  @override
  String get guidePadBody =>
      '• 游玩中可在菜单 → 设置 → 「调整屏幕手柄布局」中调整按键位置、大小和透明度。\n• 连接蓝牙手柄后,屏幕手柄会自动隐藏。\n• 可在主页右上角的手柄图标中检查按键是否正常。';

  @override
  String get guideExtrasTitle => '实用功能';

  @override
  String get guideExtrasBody =>
      '• 刚才 30 秒:在菜单中点击即可把刚才 30 秒存成视频。\n• 连接状态显示、画面适应、自动重连、连发、倾斜瞄准可在游玩中的菜单 → 设置中开启。\n• 使用主屏幕小组件可直接开启并连接上次使用的主机。';

  @override
  String get guideTroubleTitle => '遇到问题时';

  @override
  String get guideTroubleBody =>
      '• 找不到主机时,请确认手机和主机在同一 Wi-Fi,然后下拉刷新。\n• 画面被遮挡时,是游戏限制了遥控游戏画面。请点击「前往主机主页」。\n• 经常断线时,请尝试使用 5GHz Wi-Fi 或让主机使用有线网络。\n• 仍无法解决时,请通过设置 → 建议与咨询告诉我们。';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get adPrivacy => '广告隐私选项';

  @override
  String get adPrivacySub => '可更改个性化广告的同意设置';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get cancel => '取消';

  @override
  String get ok => '確定';

  @override
  String get save => '儲存';

  @override
  String get close => '關閉';

  @override
  String get retry => '重試';

  @override
  String get delete => '刪除';

  @override
  String get register => '登錄';

  @override
  String get play => '開始遊玩';

  @override
  String get settings => '設定';

  @override
  String get gateMaintenanceTitle => '維護中';

  @override
  String get gateMaintenanceBody => '為了提供更好的服務，我們正在維護。\n請稍後再試。';

  @override
  String get gateUpdateTitle => '有新版本了';

  @override
  String get gateUpdateBody => '請更新至最新版本後繼續使用。';

  @override
  String get gateUpdateAction => '前往更新';

  @override
  String errPsnToken(String code) {
    return 'PSN 權杖請求失敗（$code）';
  }

  @override
  String get errPsnNoToken => 'PSN 回應中沒有權杖';

  @override
  String errPsnAccount(String code) {
    return 'PSN 帳號資訊請求失敗（$code）';
  }

  @override
  String get errPsnNoAccountId => 'PSN 回應中沒有帳號 ID';

  @override
  String get registNoResponse => '主機沒有回應';

  @override
  String get registCheckPin => '登錄失敗。請確認 PIN 碼和 PSN 帳號';

  @override
  String get controllerTest => '控制器測試';

  @override
  String get psnUnlink => '解除 PSN 帳號連結';

  @override
  String get homeWakePsnHint => '透過網際網路（PSN）連線的主機，點「連線」就會開機並連線';

  @override
  String get homePsnConsoleNotFound => '在 PSN 主機列表中找不到該主機';

  @override
  String get homeRegisteredNotFound => '找不到已登錄的主機';

  @override
  String get homeAlreadyOn => '主機已經開機了';

  @override
  String get homeLanNotFound => '在同一 Wi-Fi 中找不到主機';

  @override
  String homeWaking(String name) {
    return '正在開啟 $name';
  }

  @override
  String get homeWakeFailedLan => '主機沒有開機。請確認是否在同一 Wi-Fi';

  @override
  String homePsnListFailed(String error) {
    return '無法載入 PSN 主機列表（$error）';
  }

  @override
  String homeLanSearchFailed(String error) {
    return '無法搜尋同一 Wi-Fi 的主機（$error）';
  }

  @override
  String get homePsnExpired => 'PSN 登入已過期，請重新登入';

  @override
  String connectFailed(String error) {
    return '無法連線：$error';
  }

  @override
  String get homeWakeFailedRemote => '主機沒有開機。請檢查主機的遙控遊玩設定';

  @override
  String get homeSectionPsn => '我的 PSN 帳號主機 · 隨處連線';

  @override
  String get homePsnLoading => '正在從 PSN 載入主機…';

  @override
  String get homePsnEmpty => 'PSN 帳號下沒有連結的主機。';

  @override
  String get statusPsnAvailable => '可透過 PSN 連線';

  @override
  String get statusRemotePlayOff => '遙控遊玩已關閉';

  @override
  String get homeSectionLan => '同一 Wi-Fi 的主機';

  @override
  String get homeLanNoPermission =>
      '沒有鄰近裝置（區域網路）權限，無法搜尋同一 Wi-Fi 的主機。請在 設定 > 應用程式 > KZ remote > 權限 中允許。在外面時可透過上方的 PSN 列表連線。';

  @override
  String get homeLanSearching => '正在搜尋主機。手機和主機需要連接同一 Wi-Fi。';

  @override
  String get homeLanNotFoundHint => '在同一 Wi-Fi 中沒有找到主機。如果不在家，請從上方的 PSN 列表連線。';

  @override
  String get statusOn => '已開機';

  @override
  String get statusStandby => '待機模式';

  @override
  String get statusChecking => '確認中';

  @override
  String get homeSectionRegistered => '已登錄的主機';

  @override
  String get statusNotFound => '找不到';

  @override
  String get accountCardTitle => '連結 PSN 帳號';

  @override
  String get accountCardBody => '登錄主機需要使用主機上已登入的 PSN 帳號。';

  @override
  String get psnLogin => '登入 PSN';

  @override
  String get psnLoginBrowserHint =>
      '在瀏覽器中登入後會出現「redirect」頁面。在那裡點 分享 → KZ remote，或複製網址後返回。';

  @override
  String get psnLoginPasskey => '使用密碼金鑰登入（瀏覽器）';

  @override
  String get padTestPrompt => '請按下控制器上的任意按鍵。';

  @override
  String padTestConnected(String device) {
    return '已連接的控制器：$device';
  }

  @override
  String get padTestSwapped => '正在交換 A↔B、X↔Y 後傳送';

  @override
  String get padTestStraight => '按原樣傳送按鍵';

  @override
  String get padStickLeftL3 => '左類比搖桿（L3）';

  @override
  String get padStickRightR3 => '右類比搖桿（R3）';

  @override
  String get padTestRaw => '控制器傳送的原始訊號';

  @override
  String get padShare => '分享';

  @override
  String get padOptions => '選項';

  @override
  String get padTouchpad => '觸控板';

  @override
  String get padDpad => '方向按鈕';

  @override
  String get padLeftStick => '左類比搖桿';

  @override
  String get padRightStick => '右類比搖桿';

  @override
  String get registPinRequired => '請輸入 8 位 PIN 碼';

  @override
  String registFailed(String error) {
    return '登錄失敗：$error';
  }

  @override
  String get registPathPs5 => '設定 > 系統 > 遙控遊玩 > 連結裝置';

  @override
  String get registPathPs4 => '設定 > 遙控遊玩連線設定 > 新增裝置';

  @override
  String get registTitle => '登錄主機';

  @override
  String registPrompt(String path) {
    return '請在主機上進入 $path，輸入顯示的 8 位數字。';
  }

  @override
  String get streamConnecting => '連線中';

  @override
  String get replaySaving => '正在將剛才的 30 秒儲存到相簿';

  @override
  String get replayEmpty => '還沒有錄到畫面，請稍後再試';

  @override
  String get replayBusy => '正在儲存上一段影片';

  @override
  String get saveDenied => '沒有相簿儲存權限，無法儲存';

  @override
  String get saveFailed => '儲存失敗';

  @override
  String get recordingSavingOnLeave => '正在將錄影儲存到相簿';

  @override
  String reconnecting(String attempt, String max) {
    return '連線中斷，正在重新連線（$attempt/$max）';
  }

  @override
  String get connectingPsn => '正在透過 PSN 連線主機';

  @override
  String get connectingConsole => '正在連線主機';

  @override
  String get consoleNoResponse => '主機沒有回應。請確認主機已開機，1～2 分鐘後再連線。';

  @override
  String get reconnected => '已重新連線';

  @override
  String disconnected(String reason) {
    return '連線已中斷（$reason）';
  }

  @override
  String get openingVideo => '正在建立影像通道';

  @override
  String get loginPinWrong => '登入密碼錯誤';

  @override
  String get loginPin => '登入密碼';

  @override
  String get screenshotSaved => '截圖已儲存到相簿（KZ remote）';

  @override
  String get screenshotFailed => '截圖儲存失敗';

  @override
  String get recordDenied => '沒有相簿儲存權限，無法錄影';

  @override
  String get recordStartFailed => '無法開始錄影';

  @override
  String get recordNothing => '沒有錄到畫面，未儲存';

  @override
  String recordSaving(String time) {
    return '正在將錄影（$time）儲存到相簿';
  }

  @override
  String get recordSavingShort => '正在將錄影儲存到相簿';

  @override
  String withRecordSaving(String message) {
    return '$message · 正在儲存錄影';
  }

  @override
  String get quitting => '正在結束';

  @override
  String get quitConfirm => '要結束遙控遊玩嗎？';

  @override
  String get continuePlay => '繼續';

  @override
  String get quit => '結束';

  @override
  String get padLayoutSaved => '已儲存螢幕手把配置';

  @override
  String get padEditHint => '拖曳要移動的按鍵';

  @override
  String get padSmaller => '縮小';

  @override
  String get padBigger => '放大';

  @override
  String get padOpacity => '透明度';

  @override
  String get padReset => '恢復預設';

  @override
  String get sectionScreen => '畫面';

  @override
  String get showStats => '顯示連線狀態';

  @override
  String get showStatsSub => '在角落小字顯示延遲、影格率、位元率和封包遺失';

  @override
  String get videoFit => '畫面適配';

  @override
  String get fitContain => '適應';

  @override
  String get fitCover => '填滿';

  @override
  String get fitFill => '拉伸';

  @override
  String get sectionConnection => '連線';

  @override
  String get autoReconnect => '斷線後自動重新連線';

  @override
  String get autoReconnectSub => 'Wi-Fi 短暫中斷時最多重新連線 3 次';

  @override
  String get sectionSave => '儲存';

  @override
  String get replayBuffer => '儲存剛才的 30 秒';

  @override
  String get replayBufferSub => '隨時保留最近 30 秒，可在選單的「剛才 30 秒」中儲存';

  @override
  String get sectionControls => '操作';

  @override
  String get padEdit => '調整螢幕手把配置';

  @override
  String get padEditSub => '依自己的習慣調整按鍵位置、大小和透明度';

  @override
  String get gyroAim => '傾斜手機瞄準';

  @override
  String get gyroAimSub => '轉動或傾斜手機即可移動右類比搖桿';

  @override
  String get sensitivity => '靈敏度';

  @override
  String get invertY => '上下反轉';

  @override
  String get turbo => '連發按鍵';

  @override
  String get turboSub => '選取的按鍵按住後每秒觸發 10 次';

  @override
  String get swapAB => '交換控制器 A↔B、X↔Y';

  @override
  String get swapABSub => '適用於 Switch / Xbox 配置控制器';

  @override
  String get swapOnToast => '將交換控制器 A↔B、X↔Y 後傳送';

  @override
  String get swapOffToast => '按原樣傳送控制器按鍵';

  @override
  String get cantDisplayTitle => '主機目前畫面無法透過遙控遊玩顯示';

  @override
  String get cantDisplayBody => '影音應用（Netflix、YouTube 等）和部分遊戲畫面被索尼限制。';

  @override
  String get goConsoleHome => '前往主機主畫面';

  @override
  String recordingClock(String time) {
    return '錄影 $time';
  }

  @override
  String get hidePad => '隱藏手把';

  @override
  String get showPad => '顯示手把';

  @override
  String get unmute => '開啟聲音';

  @override
  String get mute => '關閉聲音';

  @override
  String get screenshot => '截圖';

  @override
  String get stopRecording => '停止錄影';

  @override
  String get record => '錄影';

  @override
  String get replay30 => '剛才 30 秒';

  @override
  String get statsChecking => '正在檢查狀態';

  @override
  String stats(String rtt, String fps, String mbps, String loss) {
    return '延遲 ${rtt}ms · ${fps}fps · ${mbps}Mbps · 遺失 $loss%';
  }

  @override
  String get sectionGeneral => '一般';

  @override
  String get language => '語言';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get sectionSupport => '支援';

  @override
  String get feedback => '建議與詢問';

  @override
  String get feedbackSub => '告訴我們不便之處或想要的功能';

  @override
  String get fbCategory => '類型';

  @override
  String get fbSuggestion => '建議';

  @override
  String get fbQuestion => '詢問';

  @override
  String get fbBug => '回報錯誤';

  @override
  String get fbBody => '內容';

  @override
  String get fbBodyHint => '描述越詳細，我們越能盡快協助您';

  @override
  String get fbBodyRequired => '請輸入內容';

  @override
  String get fbContact => '接收回覆的電子郵件（選填）';

  @override
  String get fbContactInvalid => '請檢查電子郵件格式';

  @override
  String get fbDeviceNote => '應用程式版本和裝置型號會一併傳送。';

  @override
  String get fbSend => '傳送';

  @override
  String get fbSending => '傳送中…';

  @override
  String get fbSent => '感謝您的回饋，我們會仔細閱讀';

  @override
  String get fbFailed => '傳送失敗。請檢查網路連線後重試';

  @override
  String get sectionInfo => '關於應用程式';

  @override
  String get version => '版本';

  @override
  String get appInfo => '應用程式資訊';

  @override
  String get appInfoSub => '版本、開發者、開放原始碼授權';

  @override
  String get changelog => '更新記錄';

  @override
  String get changelogSub => '查看每個版本的變更';

  @override
  String get appTagline => '在手機上暢玩 PS5·PS4 的遙控遊戲應用程式';

  @override
  String get developer => '開發者';

  @override
  String get openSource => '開放原始碼授權';

  @override
  String get currentVersionTag => '目前版本';

  @override
  String get newBadge => '新';

  @override
  String get coachNext => '下一步';

  @override
  String get coachSkip => '略過';

  @override
  String get coachDone => '開始使用';

  @override
  String get coachHomePsnTitle => '連結 PSN 帳號';

  @override
  String get coachHomePsnBody => '登入 PSN 後即可註冊主機,在外面也能遊玩。';

  @override
  String get coachHomeLanTitle => '同一 Wi-Fi 下的主機';

  @override
  String get coachHomeLanBody => '手機和主機連上同一 Wi-Fi 時,主機會自動出現在這裡。註冊一次後,下次即可直接遊玩。';

  @override
  String get coachHomePadTitle => '控制器測試';

  @override
  String get coachHomePadBody => '連接了藍牙控制器?可以在這裡確認按鍵是否正常。';

  @override
  String get coachHomeSettingsTitle => '設定';

  @override
  String get coachHomeSettingsBody => '可以變更語言、重新查看使用方法,或傳送建議和詢問。';

  @override
  String get coachStreamMenuTitle => '選單';

  @override
  String get coachStreamMenuBody => '點一下頂部中間的把手即可開啟選單。隱藏按鍵、錄影、設定和結束都在這裡。';

  @override
  String get coachStreamTouchTitle => '觸碰螢幕 = 觸控板';

  @override
  String get coachStreamTouchBody => '隱藏螢幕手把後,點一下螢幕任何位置即可按下觸控板。';

  @override
  String get coachStreamTapTitle => '點兩下 = 截圖';

  @override
  String get coachStreamTapBody => '快速在畫面空白處點兩下即可儲存截圖。';

  @override
  String get coachStreamHoldTitle => '長按 = 錄影';

  @override
  String get coachStreamHoldBody => '長按畫面空白處 1 秒開始錄影,再長按一次即可結束。';

  @override
  String get gestureShortcuts => '用螢幕手勢儲存';

  @override
  String get gestureShortcutsSub => '點兩下截圖,長按開始或結束錄影';

  @override
  String get guide => '使用方法';

  @override
  String get guideSub => '從連線到遊玩中的操作';

  @override
  String get guideReplay => '重新查看新手導覽';

  @override
  String get guideReplayDone => '將在主頁和遊玩畫面再次顯示導覽';

  @override
  String get guideConnectTitle => '連線主機';

  @override
  String get guideConnectBody =>
      '• 請在主機設定中開啟遙控遊戲。\n• 同一 Wi-Fi:點一下主頁上出現的主機並註冊一次,之後即可直接遊玩。\n• 在外面:登入 PSN 即可透過網際網路連線主機。\n• 主機處於待命模式時,應用程式會喚醒並連線。';

  @override
  String get guidePlayTitle => '遊玩中的操作';

  @override
  String get guidePlayBody =>
      '• 頂部中間的把手:開啟選單\n• 隱藏螢幕手把後點螢幕:觸控板\n• 在空白處點兩下:截圖\n• 長按空白處 1 秒:開始或結束錄影\n• 在螢幕搖桿上點兩下:L3·R3\n• 返回:結束遊玩';

  @override
  String get guidePadTitle => '螢幕手把與控制器';

  @override
  String get guidePadBody =>
      '• 遊玩中可在選單 → 設定 → 「調整螢幕手把配置」中調整按鍵位置、大小和透明度。\n• 連接藍牙控制器後,螢幕手把會自動隱藏。\n• 可在主頁右上角的控制器圖示中確認按鍵是否正常。';

  @override
  String get guideExtrasTitle => '實用功能';

  @override
  String get guideExtrasBody =>
      '• 剛才 30 秒:在選單中點一下即可把剛才 30 秒存成影片。\n• 連線狀態顯示、畫面符合方式、自動重新連線、連發、傾斜瞄準可在遊玩中的選單 → 設定中開啟。\n• 使用主畫面小工具可直接開啟並連線上次使用的主機。';

  @override
  String get guideTroubleTitle => '遇到問題時';

  @override
  String get guideTroubleBody =>
      '• 找不到主機時,請確認手機和主機在同一 Wi-Fi,然後往下拉重新整理。\n• 畫面被遮住時,是遊戲限制了遙控遊戲畫面。請點「前往主機主畫面」。\n• 經常斷線時,請試著使用 5GHz Wi-Fi 或讓主機使用有線網路。\n• 仍無法解決時,請透過設定 → 建議與詢問告訴我們。';

  @override
  String get privacyPolicy => '隱私權政策';

  @override
  String get adPrivacy => '廣告隱私選項';

  @override
  String get adPrivacySub => '可變更個人化廣告的同意設定';
}
