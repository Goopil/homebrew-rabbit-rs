# homebrew-rabbit-rs

Homebrew tap for [rabbit-rs](https://github.com/Goopil/rabbit-rs) -- a high-performance RabbitMQ transport for PHP and Laravel, powered by Rust.

## Installation

```bash
brew tap goopil/rabbit-rs
brew install rabbit-rs
```

Use `$(brew --prefix php@8.5)/bin/php` to run this PHP version if another
version is first in your `PATH`.

## Requirements

- macOS (Apple Silicon)
- PHP 8.5 (installed via Homebrew as `php@8.5`)

## Uninstall

```bash
brew uninstall rabbit-rs
```

Homebrew does not run the formula's `uninstall` method. After uninstalling,
the `ext-rabbit_rs.ini` file in PHP 8.5's `conf.d` directory and the
`rabbit_rs.so` symlink in `$(brew --prefix php@8.5)/bin/php-config --extension-dir`
may remain. Remove those files after confirming they belong to Rabbit RS;
`$(brew --prefix php@8.5)/bin/php --ini` shows the configuration directory.

## Alternative installation

For Linux, Intel Macs, PHP 8.4, or other PHP versions, use [PIE](https://github.com/pie-php):

```bash
pie install rabbit-rs/native
```
