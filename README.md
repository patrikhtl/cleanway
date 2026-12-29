# cleanway

Uninstall a program **and** the folders it left behind.

> **This project is vibe coded.** The code was written by an AI (Claude). The idea, the feedback and the
> testing on a real Arch system came from me. It has an automated test suite, but please read the
> script before you trust it with your files.

Package managers never touch your home folder, so `~/.config`, `~/.cache` and friends keep filling up
with leftovers. `cleanway` finds them, shows you a list, and moves what you pick to the trash.

```
$ cleanway vlc
'vlc' is installed (pacman). Uninstall now? [y/N] y
...
Found:
  1)          4.0K  2026-12-29  ~/.config/vlc
  2) SYSTEM   4.0K  2026-12-29  /var/lib/vlc

Which ones should go? (e.g. 1 3 5-8 | a = all except similar | h = home only | Enter = none)
```

The interface is English or German, depending on your locale. But i wanna add more languages in the future

## Install

```bash
sudo install -m 755 cleanway /usr/local/bin/cleanway
```

Needs bash 4.4+, GNU findutils, and `gio` (glib2) or `trash-cli`.

## Usage

| Command | What it does |
|---|---|
| `cleanway vlc` | uninstall and clean up, also works if it is already uninstalled |
| `cleanway firefox mozilla` | extra search terms, for folders named after the vendor |
| `cleanway --orphans` | find folders that no longer match any installed program |
| `cleanway --old` | leftovers of programs uninstalled according to the package manager's log |
| `cleanway --keep NAME` / `--unkeep NAME` | never offer / offer again in `--orphans` and `--old` |
| `cleanway --dry-run ...` | only show, change nothing |
| `cleanway --empty` | permanently delete the system trash |

## Safety

- System files are only offered if **no installed package owns them**.
- If the package manager's file list looks incomplete, the system is left alone.
- Nothing is deleted directly. Home folders go to your normal trash, system files to
  `/var/cleanway-trash` until you run `cleanway --empty`.
- Names that are only similar are marked and never included in "all".

It matches by **name**, because nothing records which program created which folder. So it can miss
folders with unrelated names, and it cannot know about programs you installed by hand.
**Read the list before you confirm**, especially `SYSTEM` entries.

## Supported systems

`cleanway` is currently meant for these distributions:

| | Status |
|---|---|
| Arch Linux | works, tried by hand on a real system (the automated test does not pass yet) |
| Debian | works, tested automatically |
| Ubuntu | works, tested automatically |
| Fedora | works, tested automatically (`--old` is not available) |

**Not supported yet:** openSUSE, Void and Alpine. There is code for them, but the tests still fail, so
please do not rely on it. Other distributions are untested. Help is welcome, see
[CONTRIBUTING.md](CONTRIBUTING.md).

## Tests

`tests/test.sh` and `tests/real.sh` change the system. Run them as root in a container or VM only.

## Contributing

Contributions are welcome, whether you write code yourself or use an AI for it. See
[CONTRIBUTING.md](CONTRIBUTING.md). Reports from distributions that are not supported yet help the most.

## License

MIT, see [LICENSE](LICENSE).
