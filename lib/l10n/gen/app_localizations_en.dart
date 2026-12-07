// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Try again';

  @override
  String get delete => 'Remove';

  @override
  String get register => 'Register';

  @override
  String get play => 'Play';

  @override
  String get settings => 'Settings';

  @override
  String get gateMaintenanceTitle => 'Under maintenance';

  @override
  String get gateMaintenanceBody =>
      'We\'re doing some maintenance to improve the service.\nPlease try again in a little while.';

  @override
  String get gateUpdateTitle => 'A new version is available';

  @override
  String get gateUpdateBody =>
      'Please update to the latest version to keep using the app.';

  @override
  String get gateUpdateAction => 'Go to update';

  @override
  String errPsnToken(String code) {
    return 'PSN token request failed ($code)';
  }

  @override
  String get errPsnNoToken => 'The PSN response has no token';

  @override
  String errPsnAccount(String code) {
    return 'PSN account info request failed ($code)';
  }

  @override
  String get errPsnNoAccountId => 'The PSN response has no account ID';

  @override
  String get registNoResponse => 'The console isn\'t responding';

  @override
  String get registCheckPin =>
      'Registration failed. Please check the PIN and your PSN account';

  @override
  String get controllerTest => 'Controller test';

  @override
  String get psnUnlink => 'Disconnect PSN account';

  @override
  String get homeWakePsnHint =>
      'Consoles connected over the internet (PSN) turn on and connect when you tap \"Connect\"';

  @override
  String get homePsnConsoleNotFound =>
      'Couldn\'t find that console in your PSN console list';

  @override
  String get homeRegisteredNotFound => 'Couldn\'t find the registered console';

  @override
  String get homeAlreadyOn => 'The console is already on';

  @override
  String get homeLanNotFound => 'Couldn\'t find the console on the same Wi-Fi';

  @override
  String homeWaking(String name) {
    return 'Turning on $name…';
  }

  @override
  String get homeWakeFailedLan =>
      'The console didn\'t turn on. Please make sure you\'re on the same Wi-Fi';

  @override
  String homePsnListFailed(String error) {
    return 'Couldn\'t load your PSN consoles ($error)';
  }

  @override
  String homeLanSearchFailed(String error) {
    return 'Couldn\'t search for consoles on this Wi-Fi ($error)';
  }

  @override
  String get homePsnExpired =>
      'Your PSN sign-in has expired. Please sign in again';

  @override
  String connectFailed(String error) {
    return 'Couldn\'t connect: $error';
  }

  @override
  String get homeWakeFailedRemote =>
      'The console didn\'t turn on. Please check the console\'s Remote Play settings';

  @override
  String get homeSectionPsn =>
      'Consoles on my PSN account · connect from anywhere';

  @override
  String get homePsnLoading => 'Loading consoles from PSN…';

  @override
  String get homePsnEmpty => 'No consoles are linked to your PSN account.';

  @override
  String get statusPsnAvailable => 'Available via PSN';

  @override
  String get statusRemotePlayOff => 'Remote Play off';

  @override
  String get homeSectionLan => 'Consoles on this Wi-Fi';

  @override
  String get homeLanNoPermission =>
      'Without the Nearby devices (local network) permission, consoles on this Wi-Fi can\'t be found. Allow it in Settings > Apps > KZ remote > Permissions. Away from home, use the PSN list above.';

  @override
  String get homeLanSearching =>
      'Searching for consoles. Your phone and console need to be on the same Wi-Fi.';

  @override
  String get homeLanNotFoundHint =>
      'No console found on this Wi-Fi. If you\'re away from home, connect from the PSN list above.';

  @override
  String get statusOn => 'On';

  @override
  String get statusStandby => 'Rest mode';

  @override
  String get statusChecking => 'Checking';

  @override
  String get homeSectionRegistered => 'Registered consoles';

  @override
  String get statusNotFound => 'Not found';

  @override
  String get accountCardTitle => 'Connect your PSN account';

  @override
  String get accountCardBody =>
      'To register a console, you need the PSN account signed in on that console.';

  @override
  String get psnLogin => 'Sign in to PSN';

  @override
  String get psnLoginBrowserHint =>
      'After signing in in the browser, a \"redirect\" page appears. Tap Share → KZ remote there, or copy the address and come back.';

  @override
  String get psnLoginPasskey => 'Sign in with a passkey (browser)';

  @override
  String get padTestPrompt => 'Press any button on your controller.';

  @override
  String padTestConnected(String device) {
    return 'Connected controller: $device';
  }

  @override
  String get padTestSwapped => 'Sending with A↔B, X↔Y swapped';

  @override
  String get padTestStraight => 'Sending buttons as-is';

  @override
  String get padStickLeftL3 => 'Left stick (L3)';

  @override
  String get padStickRightR3 => 'Right stick (R3)';

  @override
  String get padTestRaw => 'Raw input from the controller';

  @override
  String get padShare => 'Share';

  @override
  String get padOptions => 'Options';

  @override
  String get padTouchpad => 'Touchpad';

  @override
  String get padDpad => 'D-pad';

  @override
  String get padLeftStick => 'Left stick';

  @override
  String get padRightStick => 'Right stick';

  @override
  String get registPinRequired => 'Please enter the 8-digit PIN';

  @override
  String registFailed(String error) {
    return 'Registration failed: $error';
  }

  @override
  String get registPathPs5 => 'Settings > System > Remote Play > Link Device';

  @override
  String get registPathPs4 =>
      'Settings > Remote Play Connection Settings > Add Device';

  @override
  String get registTitle => 'Register console';

  @override
  String registPrompt(String path) {
    return 'On the console, go to $path and enter the 8-digit number shown.';
  }

  @override
  String get streamConnecting => 'Connecting';

  @override
  String get replaySaving => 'Saving the last 30 seconds to your gallery…';

  @override
  String get replayEmpty => 'Nothing captured yet. Try again in a moment';

  @override
  String get replayBusy => 'Still saving the previous clip';

  @override
  String get saveDenied =>
      'Couldn\'t save: no permission to access the gallery';

  @override
  String get saveFailed => 'Couldn\'t save';

  @override
  String get recordingSavingOnLeave => 'Saving the recording to your gallery…';

  @override
  String reconnecting(String attempt, String max) {
    return 'Connection lost, reconnecting ($attempt/$max)';
  }

  @override
  String get connectingPsn => 'Connecting to the console via PSN';

  @override
  String get connectingConsole => 'Connecting to the console';

  @override
  String get consoleNoResponse =>
      'The console didn\'t respond. Make sure it\'s on, then try again in a minute or two.';

  @override
  String get reconnected => 'Reconnected';

  @override
  String disconnected(String reason) {
    return 'Disconnected ($reason)';
  }

  @override
  String get openingVideo => 'Opening the video stream';

  @override
  String get loginPinWrong => 'Wrong sign-in PIN';

  @override
  String get loginPin => 'Sign-in PIN';

  @override
  String get screenshotSaved => 'Screenshot saved to your gallery (KZ remote)';

  @override
  String get screenshotFailed => 'Couldn\'t save the screenshot';

  @override
  String get recordDenied =>
      'Can\'t record: no permission to save to the gallery';

  @override
  String get recordStartFailed => 'Couldn\'t start recording';

  @override
  String get recordNothing => 'Nothing was recorded, so nothing was saved';

  @override
  String recordSaving(String time) {
    return 'Saving the recording ($time) to your gallery…';
  }

  @override
  String get recordSavingShort => 'Saving the recording to your gallery…';

  @override
  String withRecordSaving(String message) {
    return '$message · saving the recording';
  }

  @override
  String get quitting => 'Ending';

  @override
  String get quitConfirm => 'End Remote Play?';

  @override
  String get continuePlay => 'Keep playing';

  @override
  String get quit => 'End';

  @override
  String get padLayoutSaved => 'On-screen pad layout saved';

  @override
  String get padEditHint => 'Drag a button to move it';

  @override
  String get padSmaller => 'Smaller';

  @override
  String get padBigger => 'Bigger';

  @override
  String get padOpacity => 'Opacity';

  @override
  String get padReset => 'Reset';

  @override
  String get sectionScreen => 'Display';

  @override
  String get showStats => 'Show connection stats';

  @override
  String get showStatsSub =>
      'Ping, frame rate, bitrate and packet loss in a corner';

  @override
  String get videoFit => 'Fit to screen';

  @override
  String get fitContain => 'Fit';

  @override
  String get fitCover => 'Fill';

  @override
  String get fitFill => 'Stretch';

  @override
  String get sectionConnection => 'Connection';

  @override
  String get autoReconnect => 'Reconnect automatically';

  @override
  String get autoReconnectSub =>
      'Retries up to 3 times if your Wi-Fi drops briefly';

  @override
  String get sectionSave => 'Saving';

  @override
  String get replayBuffer => 'Save the last 30 seconds';

  @override
  String get replayBufferSub =>
      'Always keeps the last 30 seconds so you can save them with \"Last 30s\" in the menu';

  @override
  String get sectionControls => 'Controls';

  @override
  String get padEdit => 'Customize on-screen pad';

  @override
  String get padEditSub =>
      'Adjust button position, size and opacity to fit your hands';

  @override
  String get gyroAim => 'Tilt-to-aim';

  @override
  String get gyroAimSub =>
      'Turning and tilting your phone moves the right stick';

  @override
  String get sensitivity => 'Sensitivity';

  @override
  String get invertY => 'Invert vertical';

  @override
  String get turbo => 'Turbo buttons';

  @override
  String get turboSub =>
      'Selected buttons repeat 10 times per second while held';

  @override
  String get swapAB => 'Swap controller A↔B, X↔Y';

  @override
  String get swapABSub => 'For Switch / Xbox-layout controllers';

  @override
  String get swapOnToast => 'Sending controller buttons with A↔B, X↔Y swapped';

  @override
  String get swapOffToast => 'Sending controller buttons as-is';

  @override
  String get cantDisplayTitle => 'This screen can\'t be shown over Remote Play';

  @override
  String get cantDisplayBody =>
      'Sony blocks video apps (Netflix, YouTube, etc.) and some game scenes.';

  @override
  String get goConsoleHome => 'Go to console home';

  @override
  String recordingClock(String time) {
    return 'REC $time';
  }

  @override
  String get hidePad => 'Hide pad';

  @override
  String get showPad => 'Show pad';

  @override
  String get unmute => 'Sound on';

  @override
  String get mute => 'Sound off';

  @override
  String get screenshot => 'Screenshot';

  @override
  String get stopRecording => 'Stop recording';

  @override
  String get record => 'Record';

  @override
  String get replay30 => 'Last 30s';

  @override
  String get statsChecking => 'Checking status';

  @override
  String stats(String rtt, String fps, String mbps, String loss) {
    return 'Ping ${rtt}ms · ${fps}fps · ${mbps}Mbps · Loss $loss%';
  }

  @override
  String get sectionGeneral => 'General';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get sectionSupport => 'Support';

  @override
  String get feedback => 'Feedback & questions';

  @override
  String get feedbackSub =>
      'Tell us what bothers you or what you\'d like to see';

  @override
  String get fbCategory => 'Type';

  @override
  String get fbSuggestion => 'Suggestion';

  @override
  String get fbQuestion => 'Question';

  @override
  String get fbBug => 'Bug report';

  @override
  String get fbBody => 'Message';

  @override
  String get fbBodyHint => 'The more detail you give, the faster we can help';

  @override
  String get fbBodyRequired => 'Please enter a message';

  @override
  String get fbContact => 'Email for a reply (optional)';

  @override
  String get fbContactInvalid => 'Please check the email address';

  @override
  String get fbDeviceNote =>
      'Your app version and device model are sent along.';

  @override
  String get fbSend => 'Send';

  @override
  String get fbSending => 'Sending…';

  @override
  String get fbSent => 'Thanks for your message. We\'ll read it carefully';

  @override
  String get fbFailed =>
      'Couldn\'t send. Check your internet connection and try again';

  @override
  String get sectionInfo => 'About';

  @override
  String get version => 'Version';

  @override
  String get appInfo => 'App info';

  @override
  String get appInfoSub => 'Version, developer, open-source licenses';

  @override
  String get changelog => 'What\'s new';

  @override
  String get changelogSub => 'See what changed in each version';

  @override
  String get appTagline => 'Remote Play for your PS5 and PS4, on your phone';

  @override
  String get developer => 'Developer';

  @override
  String get openSource => 'Open-source licenses';

  @override
  String get currentVersionTag => 'Current';

  @override
  String get newBadge => 'New';

  @override
  String get coachNext => 'Next';

  @override
  String get coachSkip => 'Skip';

  @override
  String get coachDone => 'Get started';

  @override
  String get coachHomePsnTitle => 'Link your PSN account';

  @override
  String get coachHomePsnBody =>
      'Sign in to PSN to register your console and play even when you\'re away from home.';

  @override
  String get coachHomeLanTitle => 'Consoles on your Wi-Fi';

  @override
  String get coachHomeLanBody =>
      'When your phone and console are on the same Wi-Fi, the console shows up here. Register it once and play right away next time.';

  @override
  String get coachHomePadTitle => 'Controller test';

  @override
  String get coachHomePadBody =>
      'Connected a Bluetooth controller? Check here that every button works.';

  @override
  String get coachHomeSettingsTitle => 'Settings';

  @override
  String get coachHomeSettingsBody =>
      'Change the language, see how to use the app again, or send us feedback.';

  @override
  String get coachStreamMenuTitle => 'Menu';

  @override
  String get coachStreamMenuBody =>
      'Tap the handle at the top center to open the menu: hide controls, record, settings and quit are here.';

  @override
  String get coachStreamTouchTitle => 'Touch the screen = touch pad';

  @override
  String get coachStreamTouchBody =>
      'With the on-screen controls hidden, tap anywhere to press the touch pad.';

  @override
  String get coachStreamTapTitle => 'Double-tap = screenshot';

  @override
  String get coachStreamTapBody =>
      'Quickly tap an empty spot twice to save a screenshot.';

  @override
  String get coachStreamHoldTitle => 'Press and hold = record';

  @override
  String get coachStreamHoldBody =>
      'Hold an empty spot for 1 second to start recording. Hold again to stop.';

  @override
  String get gestureShortcuts => 'Screen gestures for capture';

  @override
  String get gestureShortcutsSub =>
      'Double-tap for a screenshot, press and hold to start or stop recording';

  @override
  String get guide => 'How to use';

  @override
  String get guideSub => 'From connecting to playing';

  @override
  String get guideReplay => 'Show the intro tips again';

  @override
  String get guideReplayDone =>
      'You\'ll see the tips again on the home and play screens';

  @override
  String get guideConnectTitle => 'Connecting your console';

  @override
  String get guideConnectBody =>
      '• Turn on Remote Play in your console\'s settings.\n• Same Wi-Fi: tap the console on the home screen and register it once — next time you can play right away.\n• Away from home: sign in to PSN to connect over the internet.\n• If the console is in rest mode, the app wakes it up and connects.';

  @override
  String get guidePlayTitle => 'Controls while playing';

  @override
  String get guidePlayBody =>
      '• Handle at the top center: open the menu\n• Tap the screen with on-screen controls hidden: touch pad\n• Double-tap an empty spot: screenshot\n• Hold an empty spot for 1 second: start or stop recording\n• Double-tap an on-screen stick: L3 / R3\n• Back: quit playing';

  @override
  String get guidePadTitle => 'On-screen controls and controllers';

  @override
  String get guidePadBody =>
      '• While playing, go to Menu → Settings → Customize on-screen pad to change button position, size and opacity.\n• On-screen controls hide automatically when a Bluetooth controller connects.\n• Check your controller\'s buttons with the controller icon at the top right of the home screen.';

  @override
  String get guideExtrasTitle => 'Handy features';

  @override
  String get guideExtrasBody =>
      '• Last 30s: tap it in the menu to save the last 30 seconds as a video.\n• Connection stats, picture fit, auto-reconnect, turbo and tilt aiming are in Menu → Settings while playing.\n• Use the home screen widget to turn on and connect to your last console.';

  @override
  String get guideTroubleTitle => 'Having trouble?';

  @override
  String get guideTroubleBody =>
      '• Can\'t see your console? Make sure your phone and console are on the same Wi-Fi, then pull down to refresh.\n• Screen blocked? The game is blocking Remote Play. Tap \"Go to console home\".\n• Frequent drops? Try 5 GHz Wi-Fi or a wired connection for the console.\n• Still stuck? Tell us in Settings → Feedback & questions.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get adPrivacy => 'Ad privacy choices';

  @override
  String get adPrivacySub => 'Change your consent for personalized ads';
}
