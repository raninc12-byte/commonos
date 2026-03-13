#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

echo "[commonos] Installing desktop packages"
apt-get update

# XFCE gives a traditional, lightweight desktop we can shape into a "classic modern" layout.
apt-get install -y \
  xfce4 xfce4-goodies \
  lightdm \
  lightdm-gtk-greeter \
  thunar thunar-archive-plugin \
  network-manager-gnome \
  xfce4-polkit \
  zenity \
  unattended-upgrades \
  fonts-dejavu fonts-ubuntu \
  yaru-theme-gtk yaru-theme-icon

# Avoid scary crash popups; CommonOS prefers calm, friendly messaging.
if apt-cache show apport >/dev/null 2>&1; then
  apt-get purge -y apport || true
fi

echo "[commonos] Branding + wallpaper"
install -d /usr/share/backgrounds/commonos
cp -a /tmp/commonos/assets/wallpapers/. /usr/share/backgrounds/commonos/

echo "[commonos] Branding + icons"
install -d /usr/share/icons/hicolor/scalable/apps
install -d /usr/share/icons/hicolor/scalable/places
cp -a /tmp/commonos/assets/branding/commonos.svg /usr/share/icons/hicolor/scalable/apps/commonos.svg
cp -a /tmp/commonos/assets/branding/my-stuff.svg /usr/share/icons/hicolor/scalable/places/my-stuff.svg

echo "[commonos] Branding + login"
install -d /etc/lightdm
cat >/etc/lightdm/lightdm-gtk-greeter.conf <<'EOF'
[greeter]
theme-name=Yaru
icon-theme-name=Yaru
font-name=Ubuntu 11
background=/usr/share/backgrounds/commonos/slate-blue.svg
indicators=~host;~spacer;~clock;~spacer;~power
EOF

echo "[commonos] Set display manager to LightDM (non-interactive)"
echo "lightdm shared/default-x-display-manager select lightdm" | debconf-set-selections
dpkg-reconfigure -f noninteractive lightdm || true

echo "[commonos] Create CommonOS apps"
install -d /usr/local/bin
install -m 0755 /tmp/commonos/bin/commonos-settings /usr/local/bin/commonos-settings
install -m 0755 /tmp/commonos/bin/commonos-maintenance /usr/local/bin/commonos-maintenance
install -m 0755 /tmp/commonos/bin/commonos-my-stuff /usr/local/bin/commonos-my-stuff

install -d /usr/share/applications
cp -a /tmp/commonos/desktop-entries/. /usr/share/applications/

echo "[commonos] CommonOS version marker"
cat >/etc/commonos-release <<'EOF'
COMMONOS_NAME="CommonOS"
COMMONOS_PRETTY_NAME="CommonOS (based on Ubuntu LTS)"
EOF

cat >/etc/issue <<'EOF'
CommonOS (based on Ubuntu LTS)
\n \l
EOF

echo "[commonos] Default user layout (My Stuff)"
install -d /etc/skel/My\ Stuff/{Documents,Photos,Downloads}

install -d /etc/skel/.config
cp -a /tmp/commonos/skel/. /etc/skel/

echo "[commonos] Maintenance-Free Mode (systemd timer)"
cp -a /tmp/commonos/systemd/commonos-maintenance.service /etc/systemd/system/commonos-maintenance.service
cp -a /tmp/commonos/systemd/commonos-maintenance.timer /etc/systemd/system/commonos-maintenance.timer
# Enabling via symlink avoids relying on a running systemd inside the chroot.
install -d /etc/systemd/system/timers.target.wants
ln -sf /etc/systemd/system/commonos-maintenance.timer \
  /etc/systemd/system/timers.target.wants/commonos-maintenance.timer

echo "[commonos] Unattended upgrades run via CommonOS timer (avoid daytime interruptions)"
cat >/etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "0";
APT::Periodic::Unattended-Upgrade "0";
APT::Periodic::AutocleanInterval "0";
EOF

cat >/etc/apt/apt.conf.d/50unattended-upgrades-commonos <<'EOF'
Unattended-Upgrade::Allowed-Origins {
  "${distro_id}:${distro_codename}";
  "${distro_id}:${distro_codename}-security";
  "${distro_id}:${distro_codename}-updates";
};

Unattended-Upgrade::Automatic-Reboot "true";
Unattended-Upgrade::Automatic-Reboot-Time "03:30";
Unattended-Upgrade::Automatic-Reboot-WithUsers "false";
Unattended-Upgrade::Remove-Unused-Dependencies "true";
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
EOF

echo "[commonos] Cleanup"
apt-get autoremove -y
apt-get clean

echo "[commonos] Done"
