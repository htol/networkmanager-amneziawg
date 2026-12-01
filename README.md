# networkmanager-amneziawg

NetworkManager VPN plugin for [AmneziaWG](https://docs.amnezia.org/documentation/amnezia-wg/).
It lets you switch an AmneziaWG tunnel on and off from nm-applet or `nmcli`, like any other VPN.

NetworkManager's built-in WireGuard type cannot be used instead: it does not know the AmneziaWG
obfuscation parameters (`Jc`, `Jmin`, `S1`, `H1`, ...).

## How it works

The plugin creates the interface, loads keys and AWG parameters from the config
(`awg-quick strip` + `awg setconf`), and hands addresses, routes, DNS and the route to the
endpoint over to NetworkManager. `PreUp`/`PostUp`/`PreDown`/`PostDown` are ignored; for extra
routes see [Routing](#routing).

## Requirements

- Arch Linux: `make install` builds and installs a pacman package
- `amneziawg-tools` and the kernel module (`amneziawg-dkms` or a prebuilt one), both from the AUR
- `networkmanager`, `python-gobject`

## Install

```sh
make install
sudo systemctl restart NetworkManager   # once, after the first install
```

`make install` builds the Arch package and installs it with `pacman -U`.
`make package` only builds it, `make clean` removes built packages.

## Add a connection

1. Put the config into `/etc/amnezia/amneziawg/`, owned by root:

   ```sh
   sudo install -Dm600 myvpn.conf /etc/amnezia/amneziawg/myvpn.conf
   ```

   The file name without `.conf` becomes the interface name: at most 15 characters,
   only `a-z A-Z 0-9 _ = + . -`. Other locations are not accepted, because the plugin runs as root.

2. Create the connection. The `interface` value is the file name without `.conf`:

   ```sh
   nmcli connection add type vpn vpn-type amneziawg con-name awg-myvpn vpn.data "interface=myvpn"
   ```

   The "Add VPN connection" dialog in nm-applet / nm-connection-editor will not list AmneziaWG:
   the plugin has no GUI editor, so connections are created with `nmcli` only.

3. Turn it on and off from the applet's VPN menu, or:

   ```sh
   nmcli connection up awg-myvpn
   nmcli connection down awg-myvpn
   ```

## Routing

Every peer's `AllowedIPs` becomes a route through the tunnel; `0.0.0.0/0` or `::/0` makes the
tunnel the default route. Add anything else with NetworkManager instead of `PostUp`:

```sh
# extra route through the tunnel
nmcli connection modify awg-myvpn +ipv4.routes "10.20.0.0/16"
# policy routing: put the tunnel's routes into table 100, send one host through it
nmcli connection modify awg-myvpn ipv4.route-table 100 +ipv4.routing-rules "priority 100 from 192.168.1.50 table 100"
# never use the tunnel as the default route, even with 0.0.0.0/0 in AllowedIPs
nmcli connection modify awg-myvpn ipv4.never-default yes
```

A network routed into the tunnel must also be in the peer's `AllowedIPs`, otherwise awg drops
the packets. Changes apply on the next `nmcli connection up`.

## Troubleshooting

See what the plugin reported:

```sh
journalctl -u NetworkManager -b --since -5min | rg -i 'awg|vpn'
```

| Log message | Fix |
|---|---|
| `No such file or directory: '/etc/amnezia/amneziawg/<name>.conf'` | `interface=` does not match the file name. Check with `nmcli -g vpn.data connection show <conn>` and fix with `nmcli connection modify <conn> vpn.data "interface=<name>"`. |
| `ip link add ...: RTNETLINK answers: File exists` | An interface with that name is already up outside NetworkManager, e.g. via `awg-quick up`. Bring it down: `sudo awg-quick down <name>` or `sudo ip link del <name>`. |
| `invalid vpn.data interface` | The name breaks the rules from step 1. |
| `no Address in [Interface]` | The config has no `Address =` line. |
| `no peer endpoint` | No `[Peer]` has an `Endpoint =`. |

`vpn-type amneziawg` unknown to `nmcli`: NetworkManager was not restarted after the first install.

Check that traffic goes through the tunnel:

```sh
ip route get 1.1.1.1    # should show "dev <name>"
```

## Changing the plugin

After editing any source file, update `sha256sums` in `PKGBUILD` with the output of
`makepkg -g`, bump `pkgrel`, then `make install`.
