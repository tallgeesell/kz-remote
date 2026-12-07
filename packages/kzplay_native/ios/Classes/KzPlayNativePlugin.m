// SPDX-License-Identifier: AGPL-3.0-only
// KZ Play iOS platform side: same channels as the Android MainActivity
// (kzplay/video, kzplay/system, kzplay/gamepad).

#import "KzPlayNativePlugin.h"
#import "KzMediaIOS.h"

#import <AVFoundation/AVFoundation.h>
#import <GameController/GameController.h>
#import <stdatomic.h>

#include "kz_bridge.h"

// ---------------------------------------------------------------- texture

@interface KzVideoTexture : NSObject <FlutterTexture>
@property(atomic) KzMedia *media;
@end

@implementation KzVideoTexture
- (CVPixelBufferRef _Nullable)copyPixelBuffer
{
	KzMedia *m = self.media;
	return m ? kz_media_ios_copy_frame(m) : NULL;
}
@end

// ---------------------------------------------------------------- gamepad bits (ChiakiControllerButton)

enum {
	KZ_CROSS = 1 << 0, KZ_MOON = 1 << 1, KZ_BOX = 1 << 2, KZ_PYRAMID = 1 << 3,
	KZ_LEFT = 1 << 4, KZ_RIGHT = 1 << 5, KZ_UP = 1 << 6, KZ_DOWN = 1 << 7,
	KZ_L1 = 1 << 8, KZ_R1 = 1 << 9, KZ_L3 = 1 << 10, KZ_R3 = 1 << 11,
	KZ_OPTIONS = 1 << 12, KZ_SHARE = 1 << 13, KZ_TOUCHPAD = 1 << 14, KZ_PS = 1 << 15,
};

@implementation KzPlayNativePlugin
{
	NSObject<FlutterTextureRegistry> *_textures;
	KzVideoTexture *_texture;
	int64_t _textureId;
	FlutterEventSink _padSink;
	NSMutableDictionary<NSString *, NSNumber *> *_swapByController;
	NSString *_lastController;
}

+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar> *)registrar
{
	// Pull kz_bridge into the link and make sure it's alive before Dart's dlsym lookups.
	kz_free(NULL);

	KzPlayNativePlugin *p = [KzPlayNativePlugin new];
	p->_textures = [registrar textures];
	p->_textureId = -1;
	p->_swapByController = [[[NSUserDefaults standardUserDefaults] dictionaryForKey:@"kz_swap"] mutableCopy] ?: [NSMutableDictionary new];

	FlutterMethodChannel *video = [FlutterMethodChannel methodChannelWithName:@"kzplay/video" binaryMessenger:[registrar messenger]];
	[video setMethodCallHandler:^(FlutterMethodCall *call, FlutterResult result) { [p handleVideo:call result:result]; }];
	FlutterMethodChannel *sys = [FlutterMethodChannel methodChannelWithName:@"kzplay/system" binaryMessenger:[registrar messenger]];
	[sys setMethodCallHandler:^(FlutterMethodCall *call, FlutterResult result) { [p handleSystem:call result:result]; }];
	FlutterEventChannel *pad = [FlutterEventChannel eventChannelWithName:@"kzplay/gamepad" binaryMessenger:[registrar messenger]];
	[pad setStreamHandler:p];
}

// ---------------------------------------------------------------- kzplay/video

- (void)handleVideo:(FlutterMethodCall *)call result:(FlutterResult)result
{
	if([call.method isEqualToString:@"create"])
	{
		[self releaseTexture];
		_texture = [KzVideoTexture new];
		_textureId = [_textures registerTexture:_texture];
		result(@(_textureId));
	}
	else if([call.method isEqualToString:@"attach"])
	{
		void *session = (void *)(intptr_t)[call.arguments[@"session"] longLongValue];
		KzMedia *m = kz_session_get_media(session);
		_texture.media = m;
		NSObject<FlutterTextureRegistry> *reg = _textures;
		int64_t tid = _textureId;
		kz_media_ios_set_frame_callback(m, ^{ [reg textureFrameAvailable:tid]; });
		[self activateAudio];
		result(nil);
	}
	else if([call.method isEqualToString:@"detach"])
	{
		if(_texture.media)
			kz_media_ios_set_frame_callback(_texture.media, nil);
		_texture.media = NULL;
		result(nil);
	}
	else if([call.method isEqualToString:@"release"])
	{
		[self releaseTexture];
		result(nil);
	}
	else if([call.method isEqualToString:@"streaming"])
	{
		[UIApplication sharedApplication].idleTimerDisabled = [call.arguments[@"on"] boolValue];
		result(nil);
	}
	else
		result(FlutterMethodNotImplemented);
}

- (void)releaseTexture
{
	if(_texture.media)
		kz_media_ios_set_frame_callback(_texture.media, nil);
	_texture.media = NULL;
	if(_textureId >= 0)
		[_textures unregisterTexture:_textureId];
	_textureId = -1;
	_texture = nil;
}

- (void)activateAudio
{
	AVAudioSession *s = [AVAudioSession sharedInstance];
	[s setCategory:AVAudioSessionCategoryPlayback mode:AVAudioSessionModeDefault options:0 error:nil];
	[s setPreferredIOBufferDuration:0.005 error:nil];
	[s setActive:YES error:nil];
}

// ---------------------------------------------------------------- kzplay/system

- (void)handleSystem:(FlutterMethodCall *)call result:(FlutterResult)result
{
	if([call.method isEqualToString:@"caBundle"])
	{
		// Mozilla CA bundle shipped with the pod (iOS has no API to export the system roots).
		NSBundle *b = [NSBundle bundleForClass:[KzPlayNativePlugin class]];
		NSString *path = [b pathForResource:@"cacert" ofType:@"pem"];
		if(!path)
		{
			NSURL *res = [b URLForResource:@"kzplay_native_res" withExtension:@"bundle"];
			path = res ? [[NSBundle bundleWithURL:res] pathForResource:@"cacert" ofType:@"pem"] : nil;
		}
		result(path);
	}
	else if([call.method isEqualToString:@"openUrl"])
	{
		NSURL *url = [NSURL URLWithString:call.arguments[@"url"]];
		[[UIApplication sharedApplication] openURL:url options:@{} completionHandler:^(BOOL ok) { result(@(ok)); }];
	}
	else if([call.method isEqualToString:@"takeSharedText"])
		result(nil); // iOS: the login code comes back through the clipboard
	else if([call.method isEqualToString:@"localNetwork"])
		result(@YES); // iOS asks for local network access itself on first use
	else if([call.method isEqualToString:@"toggleSwapFace"])
	{
		NSString *key = _lastController ?: @"";
		BOOL v = ![_swapByController[key] boolValue];
		_swapByController[key] = @(v);
		[[NSUserDefaults standardUserDefaults] setObject:_swapByController forKey:@"kz_swap"];
		result(@(v));
	}
	else
		result(FlutterMethodNotImplemented);
}

// ---------------------------------------------------------------- kzplay/gamepad

- (FlutterError *)onListenWithArguments:(id)arguments eventSink:(FlutterEventSink)events
{
	_padSink = events;
	for(GCController *c in GCController.controllers)
		[self hook:c];
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(controllerConnected:) name:GCControllerDidConnectNotification object:nil];
	return nil;
}

- (FlutterError *)onCancelWithArguments:(id)arguments
{
	[[NSNotificationCenter defaultCenter] removeObserver:self name:GCControllerDidConnectNotification object:nil];
	for(GCController *c in GCController.controllers)
		c.extendedGamepad.valueChangedHandler = nil;
	_padSink = nil;
	return nil;
}

- (void)controllerConnected:(NSNotification *)n
{
	[self hook:n.object];
}

- (BOOL)swapFor:(GCController *)c
{
	NSString *key = c.vendorName ?: @"";
	NSNumber *saved = _swapByController[key];
	if(saved)
		return saved.boolValue;
	// Xbox-labelled pads in Nintendo mode report Nintendo positions (A<->B, X<->Y)
	return [key rangeOfString:@"Pro Controller" options:NSCaseInsensitiveSearch].location != NSNotFound
		|| [key rangeOfString:@"Nintendo" options:NSCaseInsensitiveSearch].location != NSNotFound;
}

static int16_t kz_axis(float v)
{
	if(v > 1) v = 1;
	if(v < -1) v = -1;
	return (int16_t)(v * 32767);
}

- (void)hook:(GCController *)c
{
	GCExtendedGamepad *g = c.extendedGamepad;
	if(!g)
		return;
	__weak KzPlayNativePlugin *weak = self;
	g.valueChangedHandler = ^(GCExtendedGamepad *gp, GCControllerElement *element) {
		KzPlayNativePlugin *s = weak;
		if(!s || !s->_padSink)
			return;
		GCController *ctl = gp.controller;
		s->_lastController = ctl.vendorName ?: @"";
		BOOL swap = [s swapFor:ctl];
		uint32_t b = 0;
		GCControllerButtonInput *south = swap ? gp.buttonB : gp.buttonA;
		GCControllerButtonInput *east = swap ? gp.buttonA : gp.buttonB;
		GCControllerButtonInput *west = swap ? gp.buttonY : gp.buttonX;
		GCControllerButtonInput *north = swap ? gp.buttonX : gp.buttonY;
		if(south.pressed) b |= KZ_CROSS;
		if(east.pressed) b |= KZ_MOON;
		if(west.pressed) b |= KZ_BOX;
		if(north.pressed) b |= KZ_PYRAMID;
		if(gp.dpad.left.pressed) b |= KZ_LEFT;
		if(gp.dpad.right.pressed) b |= KZ_RIGHT;
		if(gp.dpad.up.pressed) b |= KZ_UP;
		if(gp.dpad.down.pressed) b |= KZ_DOWN;
		if(gp.leftShoulder.pressed) b |= KZ_L1;
		if(gp.rightShoulder.pressed) b |= KZ_R1;
		if(gp.leftThumbstickButton.pressed) b |= KZ_L3;
		if(gp.rightThumbstickButton.pressed) b |= KZ_R3;
		if(gp.buttonMenu.pressed) b |= KZ_OPTIONS;
		if(gp.buttonOptions.pressed) b |= KZ_SHARE;
		if(@available(iOS 14.0, *)) {
			if(gp.buttonHome.pressed) b |= KZ_PS;
			if([gp isKindOfClass:[GCDualSenseGamepad class]] && ((GCDualSenseGamepad *)gp).touchpadButton.pressed) b |= KZ_TOUCHPAD;
			if([gp isKindOfClass:[GCDualShockGamepad class]] && ((GCDualShockGamepad *)gp).touchpadButton.pressed) b |= KZ_TOUCHPAD;
		}
		NSString *raw = element.localizedName ?: element.description;
		s->_padSink(@{
			@"buttons": @(b),
			@"l2": @((int)(gp.leftTrigger.value * 255)),
			@"r2": @((int)(gp.rightTrigger.value * 255)),
			@"lx": @(kz_axis(gp.leftThumbstick.xAxis.value)),
			@"ly": @(kz_axis(-gp.leftThumbstick.yAxis.value)), // GC: up = +1, PlayStation: up = negative
			@"rx": @(kz_axis(gp.rightThumbstick.xAxis.value)),
			@"ry": @(kz_axis(-gp.rightThumbstick.yAxis.value)),
			@"raw": raw ?: [NSNull null],
			@"device": ctl.vendorName ?: [NSNull null],
			@"swap": @(swap),
		});
	};
}

@end
