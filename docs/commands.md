# MedOS Terminal Edition 1.0 — Command Reference

## System & Hardware Information

| Command | Description |
|---|---|
| `help` | Display categorized MedOS command list (`help --bash` for Bash builtins) |
| `about` | Show MedOS Terminal Edition info and session mode |
| `version` | Show exact MedOS version, kernel version, and Bash version |
| `fastfetch` | Show MEDOS ASCII logo and real hardware/OS telemetry |
| `sysinfo` | Compact live overview of OS, kernel, CPU, RAM, disk, and IPv4 |
| `cpuinfo` | Processor model, cores, threads, frequencies, and caches |
| `meminfo` | Real RAM and swap usage (`free -h` + `/proc/meminfo`) |
| `diskinfo` | Block devices, partitions, and mounted filesystem usage |
| `uptime` | System uptime and load averages |
| `date` / `cal` | System date/time and calendar |
| `hostname` | Display system hostname (`MEDOS`) |
| `whoami` / `users` | Current user and logged-in sessions |
| `clear` / `history` | Clear terminal / view Bash history |

## Files, Directories & Editing

| Command | Description |
|---|---|
| `ls` / `ll` / `la` | List files and directories |
| `cd` / `pwd` | Change directory / print current directory |
| `mkdir` / `touch` | Create directories / empty files |
| `cat` / `less` | Print file contents / paginate files |
| `nano` / `vim` | Terminal text editors |
| `cp` / `mv` / `rm` | Copy / move / delete files |
| `find` / `grep` | Search files / search text patterns |

## Networking

| Command | Description |
|---|---|
| `network` | Show NetworkManager status, IPs, default route, and DNS |
| `network wifi scan` | Scan nearby Wi-Fi access points |
| `network wifi connect <SSID> [PASS]` | Connect to a Wi-Fi network |
| `network test` | Test gateway, IPv4 (`1.1.1.1`), and DNS resolution |
| `ip` / `ping` | Standard Linux IP and ICMP diagnostics |
| `nmcli` / `nmtui` | Full NetworkManager CLI and interactive TUI |

## Package Management (`pacman` / `medos`)

| Command | Description |
|---|---|
| `medos install <pkg...>` or `install <pkg...>` | Safely install packages from official Arch repositories |
| `medos remove <pkg...>` | Remove packages and unused dependencies (`pacman -Rs`) |
| `medos update` or `update` | Refresh package databases and upgrade system (`pacman -Syu`) |
| `medos search <query>` or `search <query>` | Search official repositories (`pacman -Ss`) |
| `medos info <pkg>` | Show detailed package metadata |
| `medos fastfetch on\|off\|status` | Enable or disable Fastfetch auto-launch on login |

## Administration & Power

| Command | Description |
|---|---|
| `sudo <cmd>` | Run a command with root privileges |
| `sudo medos-install` | Launch the MedOS disk installer |
| `reboot` / `poweroff` | Reboot or shut down the system |
