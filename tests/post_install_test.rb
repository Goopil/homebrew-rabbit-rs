require "fileutils"
require "minitest/autorun"
require "open3"
require "tmpdir"

class Formula
  class << self
    attr_reader :install_steps, :dependencies

    def depends_on(name)
      (@dependencies ||= []) << name
    end

    def post_install_steps(&block)
      @install_steps = []
      instance_eval(&block)
    end

    def run(command, args:, **)
      @install_steps << [command, args]
    end

    def test(&block)
    end

    def method_missing(*)
    end

    def respond_to_missing?(*); true; end
  end
end

load File.expand_path("../Formula/rabbit-rs.rb", __dir__)

class PostInstallTest < Minitest::Test
  def test_configures_each_supported_php_without_touching_system_php
    refute_nil RabbitRs.install_steps, "Homebrew must discover post_install_steps"
    assert_equal 1, RabbitRs.install_steps.length
    assert_includes RabbitRs.dependencies, "php@8.5"

    %w[8.4 8.5].each do |version|
      Dir.mktmpdir("rabbit-rs-formula-test") do |root|
        libexec = "#{root}/cellar/rabbit-rs/libexec"
        extension_dir = "#{root}/php/extensions"
        php_config = "#{root}/opt/php@8.5/bin/php-config"
        FileUtils.mkdir_p([libexec, extension_dir, File.dirname(php_config)])
        File.write("#{libexec}/rabbit_rs.so", "extension")
        File.write(php_config, "#!/bin/sh\ncase \"$1\" in\n--version) echo #{version}.1;;\n--extension-dir) echo '#{extension_dir}';;\nesac\n")
        FileUtils.chmod(0o755, php_config)

        command, args = RabbitRs.install_steps.first
        expanded = args.map do |arg|
          arg.gsub("{{HOMEBREW_PREFIX}}", root).gsub("{{libexec}}", libexec).gsub("{{etc}}", "#{root}/etc")
        end
        2.times do
          stdout, stderr, status = Open3.capture3(command, *expanded)
          assert status.success?, "post-install failed: #{stdout} #{stderr}"
          assert_equal "#{libexec}/rabbit_rs.so", File.readlink("#{extension_dir}/rabbit_rs.so")
          assert_equal "extension=rabbit_rs.so\n", File.read("#{root}/etc/php/#{version}/conf.d/ext-rabbit_rs.ini")
        end
      end
    end
  end
end
