# calibre-web-termux

Unofficial installer for [Calibre-Web](https://github.com/janeczku/calibre-web) on arm64 Android with Termux. Not affiliated with the Calibre-Web project.

It installs a pinned Calibre-Web release (0.6.27) into a virtual environment and uses **prebuilt wheels** for the packages that would otherwise take 30+ minutes to compile on a phone (lxml, cryptography, nh3 and others). If the wheels can't be used, it falls back to compiling.

**Status:** tested on a Samsung Galaxy (Android, Python 3.14). Clean-install results from other phones are welcome.

## Requirements

- Android 7+ phone, **arm64**
- Termux from **F-Droid or GitHub** (not the Play Store version)
- Python 3.14 from Termux for the fast path (other Python versions compile from source)
- A Calibre library folder (the one containing `metadata.db`), for example copied from desktop Calibre

## Install

```bash
pkg install -y git
git clone https://github.com/GiJorge/calibre-web-termux
bash calibre-web-termux/install.sh
~/calibre-web-start.sh
```

Open `http://localhost:8083`. First login: `admin` / `admin123`. Change the password right away. On the first screen, enter the path to your Calibre library folder, for example `/data/data/com.termux/files/home/storage/shared/Calibre Library` after `termux-setup-storage`.

## Data

Users, settings and the app database live in `~/calibre-web-data`, outside the program folder. Your books stay in your Calibre library. Back up both.

## Keep it running

- Set Termux battery usage to **Unrestricted**.
- Run it inside `tmux`, or use Termux:Boot to start it on boot.
- On Android 12+ the phantom process killer can stop Termux; with root or adb you can disable it.

## Update

The installer is pinned to one Calibre-Web version. After a new version is published here:

```bash
rm -rf ~/calibre-web ~/calibre-web-venv
cd ~/calibre-web-termux && git pull
bash install.sh
```

Your data in `~/calibre-web-data` is kept.

## How the wheels were built

Built natively in Termux (Python 3.14, Android API 24) with `pip wheel`. `nh3` needs `RUSTFLAGS="-C link-arg=-L$PREFIX/lib -C link-arg=-lpython3.14"` and `ANDROID_API_LEVEL=24` so the module links against libpython on Android. The release asset is checked against a SHA-256 in `install.sh`.

## Known limitations

- Book **format conversion** needs Calibre's `ebook-convert`, which is not available in Termux. Browsing, reading, downloads, shelves and users should work, but not everything has been tested.
- arm64 only. The fast path needs Python 3.14.
- Optional features (Google Drive, Gmail, LDAP, OAuth, Goodreads) are not installed.

## Support

Unofficial. Report installer problems in this repository's issues, not to the Calibre-Web project.

## License

The scripts in this repository are released under the [MIT License](LICENSE). Calibre-Web is licensed by its authors (see its repository) and is cloned at install time. The wheels are unmodified builds of their upstream packages and carry their own license files.
