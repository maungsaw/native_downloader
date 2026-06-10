Pod::Spec.new do |s|
  s.name             = 'native_downloader'
  s.version          = '1.0.0'
  s.summary          = 'A dynamic native file downloader plugin for Android and iOS.'
  s.description      = <<-DESC
A high-performance dynamic native file downloader plugin for Android and iOS.
                       DESC
  s.homepage         = 'https://github.com/maungsaw/native_downloader'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '12.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end