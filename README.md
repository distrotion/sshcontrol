# sshcontrol

Windows scripts that turn on OpenSSH Server and add the KPE Mac key, so the PC can be reached over SSH.

## Use

1. On the Windows PC, download this repo: **Code → Download ZIP**, then unzip it. Keep all files in one folder.
2. Run `1-setup-ssh.bat`. It asks for Administrator rights, turns on OpenSSH Server, opens port 22 and adds `id_ed25519.pub`. At the end it prints the user name and IP addresses.
3. Run `2-connect-tunnel.bat` only when you need a Cloudflare tunnel. It asks for the tunnel token, typed hidden and never saved to a file.
4. Run `3-remove-tunnel.bat` to remove the tunnel service again.

No file here contains a password or a token. See `README-SSH.txt` for details.
