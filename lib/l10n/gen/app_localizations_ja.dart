// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get cancel => 'キャンセル';

  @override
  String get ok => 'OK';

  @override
  String get save => '保存';

  @override
  String get close => '閉じる';

  @override
  String get retry => '再試行';

  @override
  String get delete => '削除';

  @override
  String get register => '登録';

  @override
  String get play => 'プレイ';

  @override
  String get settings => '設定';

  @override
  String get gateMaintenanceTitle => 'メンテナンス中です';

  @override
  String get gateMaintenanceBody =>
      'サービス向上のためメンテナンスを行っています。\nしばらくしてからもう一度お試しください。';

  @override
  String get gateUpdateTitle => '新しいバージョンがあります';

  @override
  String get gateUpdateBody => '引き続き使うには最新バージョンにアップデートしてください。';

  @override
  String get gateUpdateAction => 'アップデートする';

  @override
  String errPsnToken(String code) {
    return 'PSNトークンの取得に失敗しました（$code）';
  }

  @override
  String get errPsnNoToken => 'PSNの応答にトークンがありません';

  @override
  String errPsnAccount(String code) {
    return 'PSNアカウント情報の取得に失敗しました（$code）';
  }

  @override
  String get errPsnNoAccountId => 'PSNの応答にアカウントIDがありません';

  @override
  String get registNoResponse => '本体が応答しません';

  @override
  String get registCheckPin => '登録に失敗しました。PINとPSNアカウントを確認してください';

  @override
  String get controllerTest => 'コントローラーテスト';

  @override
  String get psnUnlink => 'PSNアカウントの連携を解除';

  @override
  String get homeWakePsnHint => 'インターネット（PSN）経由の本体は「接続」を押すと電源が入り、そのまま接続されます';

  @override
  String get homePsnConsoleNotFound => 'PSNの本体一覧にその本体が見つかりませんでした';

  @override
  String get homeRegisteredNotFound => '登録した本体が見つかりませんでした';

  @override
  String get homeAlreadyOn => '本体はすでに起動しています';

  @override
  String get homeLanNotFound => '同じWi-Fiで本体が見つかりませんでした';

  @override
  String homeWaking(String name) {
    return '$nameを起動しています';
  }

  @override
  String get homeWakeFailedLan => '本体が起動しませんでした。同じWi-Fiにつながっているか確認してください';

  @override
  String homePsnListFailed(String error) {
    return 'PSNの本体一覧を読み込めませんでした（$error）';
  }

  @override
  String homeLanSearchFailed(String error) {
    return '同じWi-Fiの本体を探せませんでした（$error）';
  }

  @override
  String get homePsnExpired => 'PSNのサインインの有効期限が切れました。もう一度サインインしてください';

  @override
  String connectFailed(String error) {
    return '接続できませんでした：$error';
  }

  @override
  String get homeWakeFailedRemote => '本体が起動しませんでした。本体のリモートプレイ設定を確認してください';

  @override
  String get homeSectionPsn => '自分のPSNアカウントの本体 · どこからでも接続';

  @override
  String get homePsnLoading => 'PSNから本体を読み込んでいます。';

  @override
  String get homePsnEmpty => 'PSNアカウントに連携された本体はありません。';

  @override
  String get statusPsnAvailable => 'PSNで接続可能';

  @override
  String get statusRemotePlayOff => 'リモートプレイ オフ';

  @override
  String get homeSectionLan => '同じWi-Fiの本体';

  @override
  String get homeLanNoPermission =>
      '付近のデバイス（ローカルネットワーク）の権限がないため、同じWi-Fiの本体を探せません。設定 > アプリ > KZ remote > 権限で許可してください。外出先からは上のPSN一覧で接続できます。';

  @override
  String get homeLanSearching => '本体を探しています。スマートフォンと本体が同じWi-Fiにつながっている必要があります。';

  @override
  String get homeLanNotFoundHint =>
      '同じWi-Fiで本体が見つかりませんでした。外出先なら上のPSN一覧から接続してください。';

  @override
  String get statusOn => '起動中';

  @override
  String get statusStandby => 'スタンバイ';

  @override
  String get statusChecking => '確認中';

  @override
  String get homeSectionRegistered => '登録した本体';

  @override
  String get statusNotFound => '見つかりません';

  @override
  String get accountCardTitle => 'PSNアカウントと連携';

  @override
  String get accountCardBody => '本体を登録するには、本体にサインインしているPSNアカウントが必要です。';

  @override
  String get psnLogin => 'PSNにサインイン';

  @override
  String get psnLoginBrowserHint =>
      'ブラウザでサインインすると「redirect」ページが表示されます。そこで 共有 → KZ remote を押すか、アドレスをコピーして戻ってください。';

  @override
  String get psnLoginPasskey => 'パスキーでサインイン（ブラウザ）';

  @override
  String get padTestPrompt => 'コントローラーのボタンをどれか押してみてください。';

  @override
  String padTestConnected(String device) {
    return '接続中のコントローラー：$device';
  }

  @override
  String get padTestSwapped => 'A↔B、X↔Y を入れ替えて送信中';

  @override
  String get padTestStraight => 'ボタンをそのまま送信中';

  @override
  String get padStickLeftL3 => '左スティック（L3）';

  @override
  String get padStickRightR3 => '右スティック（R3）';

  @override
  String get padTestRaw => 'コントローラーからの生の入力';

  @override
  String get padShare => 'シェア';

  @override
  String get padOptions => 'オプション';

  @override
  String get padTouchpad => 'タッチパッド';

  @override
  String get padDpad => '方向キー';

  @override
  String get padLeftStick => '左スティック';

  @override
  String get padRightStick => '右スティック';

  @override
  String get registPinRequired => '8桁のPINを入力してください';

  @override
  String registFailed(String error) {
    return '登録に失敗しました：$error';
  }

  @override
  String get registPathPs5 => '設定 > システム > リモートプレイ > 機器を登録する';

  @override
  String get registPathPs4 => '設定 > リモートプレイ接続設定 > 機器を登録する';

  @override
  String get registTitle => '本体を登録';

  @override
  String registPrompt(String path) {
    return '本体で $path を開くと表示される8桁の数字を入力してください。';
  }

  @override
  String get streamConnecting => '接続中';

  @override
  String get replaySaving => '直前の30秒をギャラリーに保存しています';

  @override
  String get replayEmpty => 'まだ記録された場面がありません。少ししてからもう一度押してください';

  @override
  String get replayBusy => '前の動画を保存中です';

  @override
  String get saveDenied => 'ギャラリーへの保存権限がないため保存できませんでした';

  @override
  String get saveFailed => '保存できませんでした';

  @override
  String get recordingSavingOnLeave => '録画をギャラリーに保存しています';

  @override
  String reconnecting(String attempt, String max) {
    return '接続が切れたため再接続しています（$attempt/$max）';
  }

  @override
  String get connectingPsn => 'PSN経由で本体に接続中';

  @override
  String get connectingConsole => '本体に接続中';

  @override
  String get consoleNoResponse =>
      '本体が応答しませんでした。本体の電源が入っているか確認して、1〜2分後にもう一度接続してください。';

  @override
  String get reconnected => '再接続しました';

  @override
  String disconnected(String reason) {
    return '接続が切れました（$reason）';
  }

  @override
  String get openingVideo => '映像の通信経路を開いています';

  @override
  String get loginPinWrong => 'ログインパスコードが違います';

  @override
  String get loginPin => 'ログインパスコード';

  @override
  String get screenshotSaved => 'スクリーンショットをギャラリー（KZ remote）に保存しました';

  @override
  String get screenshotFailed => 'スクリーンショットを保存できませんでした';

  @override
  String get recordDenied => 'ギャラリーへの保存権限がないため録画できません';

  @override
  String get recordStartFailed => '録画を開始できませんでした';

  @override
  String get recordNothing => '録画された映像がないため保存しませんでした';

  @override
  String recordSaving(String time) {
    return '録画（$time）をギャラリーに保存しています';
  }

  @override
  String get recordSavingShort => '録画をギャラリーに保存しています';

  @override
  String withRecordSaving(String message) {
    return '$message · 録画を保存しています';
  }

  @override
  String get quitting => '終了中';

  @override
  String get quitConfirm => 'リモートプレイを終了しますか？';

  @override
  String get continuePlay => '続ける';

  @override
  String get quit => '終了';

  @override
  String get padLayoutSaved => '画面パッドの配置を保存しました';

  @override
  String get padEditHint => '動かしたいボタンをドラッグしてください';

  @override
  String get padSmaller => '小さく';

  @override
  String get padBigger => '大きく';

  @override
  String get padOpacity => '透明度';

  @override
  String get padReset => '元に戻す';

  @override
  String get sectionScreen => '画面';

  @override
  String get showStats => '接続状態を表示';

  @override
  String get showStatsSub => 'Ping・フレームレート・ビットレート・パケットロスを隅に小さく表示';

  @override
  String get videoFit => '画面のフィット';

  @override
  String get fitContain => 'フィット';

  @override
  String get fitCover => '全体表示';

  @override
  String get fitFill => '引き伸ばし';

  @override
  String get sectionConnection => '接続';

  @override
  String get autoReconnect => '切断時に自動で再接続';

  @override
  String get autoReconnectSub => 'Wi-Fiが一瞬切れても最大3回まで再接続します';

  @override
  String get sectionSave => '保存';

  @override
  String get replayBuffer => '直前の30秒を保存';

  @override
  String get replayBufferSub => '常に直前の30秒を記録し、メニューの「直前30秒」で保存できます';

  @override
  String get sectionControls => '操作';

  @override
  String get padEdit => '画面パッドの配置を変更';

  @override
  String get padEditSub => 'ボタンの位置・サイズ・透明度を手に合わせて調整';

  @override
  String get gyroAim => 'スマホを傾けてエイム';

  @override
  String get gyroAimSub => 'スマホを回したり傾けたりすると右スティックが動きます';

  @override
  String get sensitivity => '感度';

  @override
  String get invertY => '上下を反転';

  @override
  String get turbo => '連射ボタン';

  @override
  String get turboSub => '選んだボタンは押し続けると1秒に10回押されます';

  @override
  String get swapAB => 'コントローラーの A↔B、X↔Y を入れ替え';

  @override
  String get swapABSub => 'Switch・Xbox配置のコントローラー向け';

  @override
  String get swapOnToast => 'コントローラーの A↔B、X↔Y を入れ替えて送信します';

  @override
  String get swapOffToast => 'コントローラーのボタンをそのまま送信します';

  @override
  String get cantDisplayTitle => '本体の現在の画面はリモートプレイでは表示できません';

  @override
  String get cantDisplayBody =>
      '動画アプリ（Netflix・YouTubeなど）や一部のゲーム場面はソニーによって制限されています。';

  @override
  String get goConsoleHome => '本体のホーム画面へ';

  @override
  String recordingClock(String time) {
    return '録画 $time';
  }

  @override
  String get hidePad => 'パッドを隠す';

  @override
  String get showPad => 'パッドを表示';

  @override
  String get unmute => 'サウンドオン';

  @override
  String get mute => 'サウンドオフ';

  @override
  String get screenshot => 'スクリーンショット';

  @override
  String get stopRecording => '録画を終了';

  @override
  String get record => '録画';

  @override
  String get replay30 => '直前30秒';

  @override
  String get statsChecking => '状態を確認中';

  @override
  String stats(String rtt, String fps, String mbps, String loss) {
    return 'Ping ${rtt}ms · ${fps}fps · ${mbps}Mbps · ロス $loss%';
  }

  @override
  String get sectionGeneral => '一般';

  @override
  String get language => '言語';

  @override
  String get languageSystem => 'システムのデフォルト';

  @override
  String get sectionSupport => 'サポート';

  @override
  String get feedback => 'ご意見・お問い合わせ';

  @override
  String get feedbackSub => '不便な点や欲しい機能を教えてください';

  @override
  String get fbCategory => '種類';

  @override
  String get fbSuggestion => 'ご意見';

  @override
  String get fbQuestion => 'お問い合わせ';

  @override
  String get fbBug => '不具合の報告';

  @override
  String get fbBody => '内容';

  @override
  String get fbBodyHint => '詳しく書いていただくほど早く対応できます';

  @override
  String get fbBodyRequired => '内容を入力してください';

  @override
  String get fbContact => '返信先メールアドレス（任意）';

  @override
  String get fbContactInvalid => 'メールアドレスの形式を確認してください';

  @override
  String get fbDeviceNote => 'アプリのバージョンと端末のモデルも一緒に送信されます。';

  @override
  String get fbSend => '送信';

  @override
  String get fbSending => '送信中…';

  @override
  String get fbSent => '送信ありがとうございます。しっかり拝見します';

  @override
  String get fbFailed => '送信できませんでした。インターネット接続を確認してもう一度お試しください';

  @override
  String get sectionInfo => '情報';

  @override
  String get version => 'バージョン';

  @override
  String get appInfo => 'アプリ情報';

  @override
  String get appInfoSub => 'バージョン、開発元、オープンソースライセンス';

  @override
  String get changelog => 'アップデート履歴';

  @override
  String get changelogSub => 'バージョンごとの変更内容を確認できます';

  @override
  String get appTagline => 'PS5・PS4をスマホで遊べるリモートプレイアプリ';

  @override
  String get developer => '開発元';

  @override
  String get openSource => 'オープンソースライセンス';

  @override
  String get currentVersionTag => '現在のバージョン';

  @override
  String get newBadge => 'NEW';

  @override
  String get coachNext => '次へ';

  @override
  String get coachSkip => 'スキップ';

  @override
  String get coachDone => 'はじめる';

  @override
  String get coachHomePsnTitle => 'PSN アカウントを連携';

  @override
  String get coachHomePsnBody => 'PSN にサインインすると本体を登録でき、外出先からも遊べます。';

  @override
  String get coachHomeLanTitle => '同じ Wi-Fi の本体';

  @override
  String get coachHomeLanBody =>
      'スマホと本体が同じ Wi-Fi にあると、ここに自動で表示されます。一度登録すれば次からすぐに遊べます。';

  @override
  String get coachHomePadTitle => 'コントローラーテスト';

  @override
  String get coachHomePadBody =>
      'Bluetooth コントローラーをつないだら、ボタンが正しく反応するかここで確認できます。';

  @override
  String get coachHomeSettingsTitle => '設定';

  @override
  String get coachHomeSettingsBody => '言語の変更、使い方の確認、ご意見・お問い合わせができます。';

  @override
  String get coachStreamMenuTitle => 'メニュー';

  @override
  String get coachStreamMenuBody =>
      '上中央のつまみをタップするとメニューが開きます。パッドの非表示、録画、設定、終了はここです。';

  @override
  String get coachStreamTouchTitle => '画面タッチ = タッチパッド';

  @override
  String get coachStreamTouchBody => '画面パッドを隠すと、画面のどこをタップしてもタッチパッドを押せます。';

  @override
  String get coachStreamTapTitle => 'ダブルタップ = スクリーンショット';

  @override
  String get coachStreamTapBody => '画面の空いている所をすばやく2回タップすると、スクリーンショットを保存します。';

  @override
  String get coachStreamHoldTitle => '長押し = 録画';

  @override
  String get coachStreamHoldBody => '画面の空いている所を1秒長押しすると録画が始まり、もう一度長押しすると終わります。';

  @override
  String get gestureShortcuts => '画面ジェスチャーで保存';

  @override
  String get gestureShortcutsSub => 'ダブルタップでスクリーンショット、長押しで録画の開始・終了';

  @override
  String get guide => '使い方';

  @override
  String get guideSub => '接続からプレイ中の操作まで';

  @override
  String get guideReplay => 'はじめのガイドをもう一度見る';

  @override
  String get guideReplayDone => 'ホームとプレイ画面でガイドをもう一度表示します';

  @override
  String get guideConnectTitle => '本体に接続する';

  @override
  String get guideConnectBody =>
      '• 本体の設定でリモートプレイを有効にしてください。\n• 同じ Wi-Fi:ホーム画面に表示された本体をタップして一度登録すれば、次からすぐに遊べます。\n• 外出先:PSN にサインインするとインターネット経由で接続します。\n• 本体がレストモードなら、アプリが起動して接続します。';

  @override
  String get guidePlayTitle => 'プレイ中の操作';

  @override
  String get guidePlayBody =>
      '• 上中央のつまみ:メニューを開く\n• 画面パッドを隠して画面をタップ:タッチパッド\n• 空いている所をダブルタップ:スクリーンショット\n• 空いている所を1秒長押し:録画の開始・終了\n• 画面スティックをダブルタップ:L3・R3\n• 戻る:プレイを終了';

  @override
  String get guidePadTitle => '画面パッドとコントローラー';

  @override
  String get guidePadBody =>
      '• プレイ中にメニュー → 設定 → 「画面パッドの配置を変更」で、ボタンの位置・大きさ・透明度を変えられます。\n• Bluetooth コントローラーをつなぐと画面パッドは自動で隠れます。\n• ホーム画面右上のコントローラーアイコンからボタンの反応を確認できます。';

  @override
  String get guideExtrasTitle => '便利な機能';

  @override
  String get guideExtrasBody =>
      '• 直前30秒:メニューからタップすると直前の30秒を動画で保存します。\n• 接続状況の表示、画面の表示方法、自動再接続、連射、傾けてエイムはプレイ中のメニュー → 設定でオンにします。\n• ホーム画面のウィジェットから、最後に使った本体をすぐに起動・接続できます。';

  @override
  String get guideTroubleTitle => 'うまくいかないとき';

  @override
  String get guideTroubleBody =>
      '• 本体が見つからない場合は、スマホと本体が同じ Wi-Fi か確認し、画面を下に引いて更新してください。\n• 画面が隠れる場合は、ゲームがリモートプレイの画面を制限しています。「本体のホーム画面へ」をタップしてください。\n• よく切れる場合は、5GHz の Wi-Fi を使うか本体を有線接続してみてください。\n• それでも解決しない場合は、設定 → ご意見・お問い合わせからお知らせください。';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get adPrivacy => '広告のプライバシー設定';

  @override
  String get adPrivacySub => 'パーソナライズ広告への同意を変更できます';
}
