Pod::Spec.new do |s|
  s.name             = 'kzplay_native'
  s.version          = '0.1.0'
  s.summary          = 'KZ Play iOS native backend'
  s.homepage         = 'https://kollectorz.com'
  s.license          = { :type => 'AGPL-3.0-only' }
  s.author           = 'Kollectorz'
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*.{h,m}'
  s.public_header_files = 'Classes/KzPlayNativePlugin.h'
  s.dependency 'Flutter'
  s.platform         = :ios, '13.0'
  s.vendored_frameworks = 'KzPlayCore.xcframework'
  s.resource_bundles = { 'kzplay_native_res' => ['Resources/cacert.pem'] }
  s.frameworks       = 'VideoToolbox', 'AudioToolbox', 'AVFoundation', 'CoreMedia', 'CoreVideo', 'GameController', 'Security'
  s.libraries        = 'z'
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'x86_64',
  }
  # dart:ffi looks the kz_* symbols up with DynamicLibrary.process(): the plugin references
  # kz_bridge (pulls it into the link; KZ_EXPORT marks the API `used`) and global symbols
  # must not be stripped from the app binary.
  s.user_target_xcconfig = {
    'STRIP_STYLE' => 'non-global',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'x86_64',
  }
end
