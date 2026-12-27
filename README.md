# DockShredder

DockShredder is a macOS app that shreds selected files using the `dd` command-line utility. It targets the Apple Silicon `arm64` architecture and requires macOS 27 or later.

## Download and install

Download the latest `DockShredder-*-arm64.pkg` from the [GitHub Releases page](https://github.com/w5wa/dockshredder/releases/latest). The installer places DockShredder in `/Applications`.

Release packages are currently unsigned. macOS Gatekeeper may warn before allowing installation.

## Build a package

On a Mac with Xcode installed, run:

```sh
bash scripts/build-pkg.sh 3.0.0
```

The arm64 installer package is written to `build/`.

## Data safety

DockShredder is a software shredder; it can only make data more difficult to recover. It cannot guarantee secure erasure on modern storage, including SSDs and APFS volumes. Physically destroying the storage device is the only dependable way to prevent recovery.

## License

DockShredder is distributed under the [MIT License](LICENSE).
