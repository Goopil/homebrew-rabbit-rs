class RabbitRs < Formula
  desc "High-performance RabbitMQ transport for PHP, powered by Rust"
  homepage "https://github.com/Goopil/rabbit-rs"
  url "https://github.com/Goopil/rabbit-rs/releases/download/v0.3.15/php_rabbit_rs-v0.3.15_php8.4-arm64-darwin-bsdlibc-nts.zip"
  sha256 "c751c00bb558f2df05137fec890c03ba25353394e849a292d0ee2201084bc369"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "php@8.5"

  # PHP 8.5 macOS arm64 NTS binary.
  resource "php85" do
    url "https://github.com/Goopil/rabbit-rs/releases/download/v0.3.15/php_rabbit_rs-v0.3.15_php8.5-arm64-darwin-bsdlibc-nts.zip"
    sha256 "8dd13feeccdb02874f0457306d199236d52eed86f27a5d23c9364a4926bb097b"
  end

  def install
    php_version = Utils.safe_popen_read(formula_opt_bin("php@8.5")/"php-config", "--version").strip
    php_major_minor = php_version.split(".")[0, 2].join(".")

    supported = ["8.4", "8.5"]
    unless supported.include?(php_major_minor)
      odie "rabbit-rs requires PHP 8.4 or 8.5. Found #{php_version}. Use PIE for other versions."
    end

    if Hardware::CPU.arch != :arm64
      odie "rabbit-rs Homebrew formula supports Apple Silicon only. Use PIE on Intel Macs."
    end

    libexec.mkpath

    if php_major_minor == "8.4"
      cp "rabbit_rs.so", libexec/"rabbit_rs.so"
    else
      resource("php85").stage do
        cp "rabbit_rs.so", libexec/"rabbit_rs.so"
      end
    end
  end

  post_install_steps do
    run "/bin/sh", args: ["-c", <<~SH], writable_paths: ["{{etc}}/php", "{{HOMEBREW_PREFIX}}/lib/php"]
      set -eu
      php_config="{{HOMEBREW_PREFIX}}/opt/php@8.5/bin/php-config"
      ext_dir="$("$php_config" --extension-dir)"
      php_version="$("$php_config" --version)"
      php_minor="${php_version#*.}"
      php_major_minor="${php_version%%.*}.${php_minor%%.*}"
      ini_dir="{{etc}}/php/$php_major_minor/conf.d"
      ln -sf "{{libexec}}/rabbit_rs.so" "$ext_dir/rabbit_rs.so"
      mkdir -p "$ini_dir"
      printf 'extension=rabbit_rs.so\\n' > "$ini_dir/ext-rabbit_rs.ini"
    SH
  end

  def uninstall
    php_config = formula_opt_bin("php@8.5")/"php-config"
    php_version = Utils.safe_popen_read(php_config, "--version").strip
    php_major_minor = php_version.split(".")[0, 2].join(".")

    ini_path = etc/"php"/php_major_minor/"conf.d"/"ext-rabbit_rs.ini"
    ini_path.unlink if ini_path.exist?

    ext_dir = Utils.safe_popen_read(php_config, "--extension-dir").strip
    ext_so = Pathname.new(ext_dir)/"rabbit_rs.so"
    ext_so.unlink if ext_so.symlink? && ext_so.exist?
  end

  test do
    assert_match "rabbit_rs", shell_output("#{formula_opt_bin("php@8.5")}/php -m")
  end
end
