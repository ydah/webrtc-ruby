# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'rspec/core/rake_task'

RSpec::Core::RakeTask.new(:spec)

namespace :native do
  desc 'Build native library'
  task :build do
    ext_dir = File.join(__dir__, 'ext', 'webrtc_ruby')
    build_dir = File.join(ext_dir, 'build')

    Dir.mkdir(build_dir) unless Dir.exist?(build_dir)

    case RbConfig::CONFIG['host_os']
    when /darwin/
      lib_name = 'libwebrtc_ruby.dylib'
      flags = '-dynamiclib'
    when /mswin|mingw/
      lib_name = 'webrtc_ruby.dll'
      flags = '-shared'
    else
      lib_name = 'libwebrtc_ruby.so'
      flags = '-shared'
    end

    cmd = "cc -Wall -Wextra -fPIC -O2 -DWEBRTC_RUBY_BUILDING #{flags} " \
          "-o #{File.join(build_dir, lib_name)} " \
          "#{File.join(ext_dir, 'webrtc_ruby.c')}"

    system(cmd) || abort('Native build failed')
  end

  desc 'Clean native build'
  task :clean do
    build_dir = File.join(__dir__, 'ext', 'webrtc_ruby', 'build')
    FileUtils.rm_rf(build_dir)
  end
end

task default: %i[native:build spec]
