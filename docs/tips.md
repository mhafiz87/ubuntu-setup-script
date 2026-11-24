# Tips

General command-line tips that are not automated by `setup.sh`.

## To view IP address

- `ip addr show`: Displays all IP addresses for all interfaces.
- `ip addr show dev eth0`: Shows addresses for a specific interface (e.g. eth0, ens33).
- `ip -4 addr`: Filters output to show only IPv4 addresses.
- `ip -6 addr`: Filters output to show only IPv6 addresses.
- `ip -br addr`: Provides a brief, concise list of interfaces.

## SSH

Create a key:

```bash
ssh-keygen -f ~/ssh/<filename> -t ed25519 -C "comments usually email"
```

`~/.ssh/config` example:

```
Host <name>
  HostName <ip address of host>
  User <username of host>
  Port <ssh port of host>
  IdentityFile <path to publickey>
```

## Symlinks

- Use `ln -sf /path/to/file /path/to/symlink` to atomically swap or overwrite an existing symlink.
- Remove with `rm /path/to/symlink` or `unlink /path/to/symlink`. Do not append a trailing
  slash to the link name, or the system may treat it as a directory.

## Forcing an app to use X11

```bash
GDK_BACKEND=x11 <application-name>
# Example forcing x11 for anydesk
GDK_BACKEND=x11 anydesk
```
