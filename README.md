# homebrew-rabbit-rs

Homebrew tap for [rabbit-rs](https://github.com/Goopil/rabbit-rs) -- a high-performance RabbitMQ transport for PHP and Laravel, powered by Rust.

## Installation

```bash
brew tap goopil/rabbit-rs
brew install rabbit-rs
```

## Requirements

- macOS (Apple Silicon)
- PHP 8.4 or 8.5 (installed via Homebrew)

## Uninstall

```bash
brew uninstall rabbit-rs
```

Homebrew does not run the formula's `uninstall` method. After uninstalling,
the `ext-rabbit_rs.ini` file in the active PHP version's `conf.d` directory
and the `rabbit_rs.so` symlink in `php-config --extension-dir` may remain.
Remove those files after confirming they belong to Rabbit RS; `php --ini`
shows the active configuration directory.

## Alternative installation

For Linux, Intel Macs, or other PHP versions, use [PIE](https://github.com/pie-php):

```bash
pie install rabbit-rs/native
```
