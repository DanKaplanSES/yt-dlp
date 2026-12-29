# Firefox cookie fixes for yt-dlp

An unofficial fork of [yt-dlp](https://github.com/yt-dlp/yt-dlp) that improves `--cookies-from-browser firefox`:

- Loads session cookies, even while Firefox is open.
- Loads cookies that Firefox has saved only recently.
- Prefers your normal cookies over the ones from containers and embedded sites.

The changes were written with AI. yt-dlp does not accept AI contributions, so do not submit them there, and do not report problems with this fork to yt-dlp.

## Install or update

You need Linux (macOS is untested), Python 3.11 or newer (with `venv`), and Git 2.38 or newer. Check out this branch, then run:

```bash
fork/install.sh
```

The script:

1. Rebases this branch, and the local branches it builds on, onto the latest yt-dlp release.
2. Installs it into `.venv` and runs the cookie tests.
3. Links `~/.local/bin/yt-dlp` to it. An existing `yt-dlp` there is kept as `yt-dlp.official`.

Run the same command to update. Do not use `yt-dlp -U`.

If the changes conflict with a new release, the script stops and leaves the branches as they were. yt-dlp may have fixed the same problem, in which case the matching commit can be dropped.

`yt-dlp` runs whatever is checked out here, so stay on this branch.

## Uninstall

```bash
rm ~/.local/bin/yt-dlp
mv ~/.local/bin/yt-dlp.official ~/.local/bin/yt-dlp  # if you had one
```
