KPE remote access setup (Windows)

1-setup-ssh.bat      Run first (it asks for Administrator). Turns on OpenSSH Server,
                     opens port 22 in the firewall, adds the Mac key (id_ed25519.pub).
                     Local network only. At the end it prints the user name and IP addresses:
                     send those back.
2-connect-tunnel.bat Run only when told to, on mobile internet. Installs cloudflared as a
                     service and asks for the tunnel token (typed hidden, never saved in a file).
3-remove-tunnel.bat  Removes the cloudflared service again.

Keep all files in the same folder. Nothing here contains a password or a token.
