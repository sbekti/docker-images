# asterisk

Asterisk from Alpine's packages, with English prompts and music on hold, for
amd64 and arm64. UID and GID are 10001. The image ships no configuration: mount
it at `/etc/asterisk`. Asterisk keeps its database in `/var/lib/asterisk`, which
must be writable.

Alpine installs prompts and music on hold under `/usr/share/asterisk`, so set
the data directory in `asterisk.conf`:

```ini
[directories]
astdatadir => /usr/share/asterisk
```

The release tag follows the packaged Asterisk version.
