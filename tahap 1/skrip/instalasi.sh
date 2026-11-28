#!/bin/bash
# =====================================================================
# instalasi.sh - Skrip build "Host Container Mini" (Tahap 1)
#
# Merangkum seluruh perintah Langkah 1-7 yang dijalankan di terminal
# chroot Cubic (root@cubic:~#) agar build dapat diulang (reproducible).
#
# Cara pakai (di terminal Cubic):
#   1. Drag-and-drop 4 file ke terminal Cubic, lalu klik "Copy":
#        instalasi.sh, wallpaper-distro.jpg, login-bg.jpg, logo-distro.png
#   2. Jalankan:  bash instalasi.sh
#   3. Setelah selesai: tab Kernel pilih 5.15.0-204-generic,
#      tab Compression pilih gzip, lalu Generate.
#
# Catatan:
#   - ISO yang diserahkan dibuat lewat langkah manual yang sama.
#     Skrip ini adalah catatan build yang dirapikan dan BELUM dijalankan
#     utuh dari awal sampai akhir dalam satu kali build.
#   - Perbaikan dari hasil pengujian 28-29 Nov 2026 sudah dimasukkan:
#       * user-background=false (background login tidak berganti)
#       * purge pulseaudio-module-bluetooth dan xdg-desktop-portal-gnome
#         (menghilangkan timeout 25 detik saat login)
# =====================================================================

set -e

# Folder tempat file aset di-drag (Cubic menyalinnya ke folder kerja saat ini)
SRC_DIR="$(pwd)"
WALLPAPER="$SRC_DIR/wallpaper-distro.jpg"
LOGIN_BG="$SRC_DIR/login-bg.jpg"
LOGO="$SRC_DIR/logo-distro.png"

BG_DIR="/usr/share/backgrounds/distro-custom"
PLY_DIR="/usr/share/plymouth/themes/distro-splash"
GREETER_CONF="/etc/lightdm/lightdm-gtk-greeter.conf"

export DEBIAN_FRONTEND=noninteractive

info() { echo; echo "=== $* ==="; }

# ---------------------------------------------------------------------
# 0. Cek aset
# ---------------------------------------------------------------------
info "Langkah 0: cek file aset"
for f in "$WALLPAPER" "$LOGIN_BG" "$LOGO"; do
  if [ ! -f "$f" ]; then
    echo "GAGAL: $f tidak ditemukan."
    echo "Drag-and-drop wallpaper-distro.jpg, login-bg.jpg, dan logo-distro.png"
    echo "ke terminal Cubic (klik Copy), lalu jalankan ulang skrip ini."
    exit 1
  fi
done
echo "Ketiga aset ditemukan."

# ---------------------------------------------------------------------
# 1. Update repositori
# ---------------------------------------------------------------------
info "Langkah 1: update repositori (universe, multiverse)"
add-apt-repository -y universe
add-apt-repository -y multiverse
apt update

# ---------------------------------------------------------------------
# 2. Pasang XFCE + LightDM, hapus GNOME dan aplikasi berat
# ---------------------------------------------------------------------
info "Langkah 2: pasang XFCE + LightDM"
echo "lightdm shared/default-x-display-manager select lightdm" | debconf-set-selections
apt install -y xfce4 xfce4-goodies xfce4-terminal lightdm lightdm-gtk-greeter \
  greybird-gtk-theme elementary-xfce-icon-theme network-manager-gnome \
  linux-image-generic linux-headers-generic
echo "/usr/sbin/lightdm" > /etc/X11/default-display-manager

info "Langkah 2: hapus GNOME dan aplikasi berat"
apt purge -y ubuntu-desktop gnome-shell gdm3 \
  'libreoffice*' 'rhythmbox*' 'thunderbird*' \
  aisleriot gnome-mahjongg gnome-mines gnome-sudoku || true

# Perbaikan hasil uji: dua komponen ini membuat login XFCE lambat.
#  - pulseaudio-module-bluetooth: PulseAudio menunggu layanan org.bluez
#    sampai timeout 25 detik bila tidak ada adaptor Bluetooth (mis. di VM).
#  - xdg-desktop-portal-gnome: sisa GNOME yang ikut aktif dan error di XFCE.
#    Portal GTK (xdg-desktop-portal-gtk) tetap dipakai sebagai penggantinya.
apt purge -y pulseaudio-module-bluetooth xdg-desktop-portal-gnome || true
apt install -y xdg-desktop-portal-gtk

apt autoremove -y

# Pasang ulang installer dan mode Live agar tetap utuh setelah purge GNOME
apt install -y ubiquity ubiquity-frontend-gtk casper

# ---------------------------------------------------------------------
# 3. Sesi XFCE dan autologin
# ---------------------------------------------------------------------
info "Langkah 3: sesi XFCE dan autologin"
mkdir -p /etc/lightdm/lightdm.conf.d

cat > /etc/lightdm/lightdm.conf.d/50-xfce-default.conf <<'EOF'
[Seat:*]
user-session=xfce
greeter-session=lightdm-gtk-greeter
EOF

# Autologin untuk mode Live (user "ubuntu").
# KENDALA: berkas ini ikut tersalin ke sistem terinstal, sehingga sistem
# terinstal juga mencoba autologin. Di VM uji diatasi dengan mengganti nama
# berkas menjadi .bak (lihat README, Catatan dan Kendala).
cat > /etc/lightdm/lightdm.conf.d/50-live-autologin.conf <<'EOF'
[Seat:*]
autologin-user=ubuntu
autologin-user-timeout=0
autologin-session=xfce
EOF

# OPSIONAL, BELUM DIUJI: hook Ubiquity yang menghapus berkas autologin Live
# dari sistem terinstal setelah instalasi. Hapus tanda # untuk mencoba,
# build ulang, lalu uji instalasi ke VM baru.
# mkdir -p /usr/lib/ubiquity/target-config
# cat > /usr/lib/ubiquity/target-config/99-hapus-live-autologin <<'EOF'
# #!/bin/sh
# rm -f /target/etc/lightdm/lightdm.conf.d/50-live-autologin.conf
# exit 0
# EOF
# chmod 755 /usr/lib/ubiquity/target-config/99-hapus-live-autologin

# ---------------------------------------------------------------------
# 4. Wallpaper desktop dan background layar login
# ---------------------------------------------------------------------
info "Langkah 4: wallpaper dan background login"
mkdir -p "$BG_DIR"
rm -f "$BG_DIR/wallpaper-distro.jpg" "$BG_DIR/login-bg.jpg"
cp "$WALLPAPER" "$BG_DIR/wallpaper-distro.jpg"
cp "$LOGIN_BG"  "$BG_DIR/login-bg.jpg"
chmod 755 "$BG_DIR"
chmod 644 "$BG_DIR"/*.jpg

# Wallpaper default untuk setiap user baru (lewat /etc/skel)
SKEL_XML_DIR="/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml"
mkdir -p "$SKEL_XML_DIR"
{
  echo '<?xml version="1.0" encoding="UTF-8"?>'
  echo '<channel name="xfce4-desktop" version="1.0">'
  echo '  <property name="backdrop" type="empty">'
  echo '    <property name="screen0" type="empty">'
  for mon in monitor0 monitorVirtual-1 monitorVirtual1 monitorVGA-1 monitorDP-1 monitorHDMI-1; do
    echo "      <property name=\"$mon\" type=\"empty\">"
    echo '        <property name="workspace0" type="empty">'
    echo '          <property name="color-style" type="int" value="0"/>'
    echo '          <property name="image-style" type="int" value="5"/>'
    echo "          <property name=\"last-image\" type=\"string\" value=\"$BG_DIR/wallpaper-distro.jpg\"/>"
    echo '        </property>'
    echo '      </property>'
  done
  echo '    </property>'
  echo '  </property>'
  echo '</channel>'
} > "$SKEL_XML_DIR/xfce4-desktop.xml"

# Layar login: background sendiri, tidak diganti wallpaper user
cat > "$GREETER_CONF" <<EOF
[greeter]
user-background=false
background=$BG_DIR/login-bg.jpg
theme-name=Greybird
icon-theme-name=elementary-xfce-dark
EOF

# ---------------------------------------------------------------------
# 5. Boot splash Plymouth dengan logo baru
# ---------------------------------------------------------------------
info "Langkah 5: tema Plymouth distro-splash"
apt install -y plymouth plymouth-themes
mkdir -p "$PLY_DIR"
rm -f "$PLY_DIR/logo-distro.png"
cp "$LOGO" "$PLY_DIR/logo-distro.png"
chmod 644 "$PLY_DIR/logo-distro.png"

cat > "$PLY_DIR/distro-splash.plymouth" <<EOF
[Plymouth Theme]
Name=Host Container Mini
Description=Boot splash Host Container Mini
ModuleName=script

[script]
ImageDir=$PLY_DIR
ScriptFile=$PLY_DIR/distro-splash.script
EOF

cat > "$PLY_DIR/distro-splash.script" <<'EOF'
Window.SetBackgroundTopColor(0.08, 0.10, 0.14);
Window.SetBackgroundBottomColor(0.04, 0.05, 0.08);
logo.image = Image("logo-distro.png");
logo.sprite = Sprite(logo.image);
logo.sprite.SetX(Window.GetWidth()  / 2 - logo.image.GetWidth()  / 2);
logo.sprite.SetY(Window.GetHeight() / 2 - logo.image.GetHeight() / 2);
EOF

update-alternatives --install /usr/share/plymouth/themes/default.plymouth \
  default.plymouth "$PLY_DIR/distro-splash.plymouth" 200
update-alternatives --set default.plymouth "$PLY_DIR/distro-splash.plymouth"
update-initramfs -u -k all || echo "Peringatan update-initramfs (mis. cryptsetup) aman diabaikan."

# ---------------------------------------------------------------------
# 6. 10 paket container, branding, zona waktu, skrip B3
# ---------------------------------------------------------------------
info "Langkah 6: 10 paket container"
apt install -y runc iproute2 cgroup-tools containerd iptables \
  bridge-utils busybox curl htop vim
# Catatan init: init sistem tetap systemd (XFCE, LightDM, Ubiquity, casper
# bergantung padanya). BusyBox dipakai di initramfs (tahap awal boot) dan
# sebagai PID 1 container, mis.: unshare --pid --fork --mount-proc busybox sh

info "Langkah 6: branding"
sed -i 's/^NAME=.*/NAME="Host Container Mini"/' /etc/os-release
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Host Container Mini"/' /etc/os-release
sed -i 's/^DISTRIB_DESCRIPTION=.*/DISTRIB_DESCRIPTION="Host Container Mini"/' /etc/lsb-release
# Catatan: Cubic menimpa PRETTY_NAME saat Generate (lihat README).

info "Langkah 6: zona waktu dan locale"
ln -sf /usr/share/zoneinfo/Asia/Makassar /etc/localtime
echo "Asia/Makassar" > /etc/timezone
locale-gen en_US.UTF-8 id_ID.UTF-8
update-locale LANG=en_US.UTF-8

info "Langkah 6: skrip B3 (container-info dan first-login)"
cat > /usr/local/bin/container-info <<'EOF'
#!/bin/bash
# container-info [PID] - tampilkan namespace dan cgroup suatu proses.
# Tanpa argumen: proses shell yang memanggil.
PID="${1:-$PPID}"
if [ ! -d "/proc/$PID" ]; then
  echo "Proses dengan PID $PID tidak ditemukan."
  exit 1
fi
echo "=== Namespace PID $PID ==="
ls -l "/proc/$PID/ns"
echo
echo "=== Cgroup PID $PID ==="
cat "/proc/$PID/cgroup"
EOF
chmod 755 /usr/local/bin/container-info

cat > /usr/local/bin/first-login.sh <<'EOF'
#!/bin/bash
FLAG="$HOME/.first_login_done"
if [ ! -f "$FLAG" ]; then
  xfce4-terminal --hold -e "bash -c 'echo Selamat datang di Host Container Mini!; uname -a; echo; echo === Namespace proses ini ===; ls -l /proc/self/ns; echo; echo === Cgroup proses ini ===; cat /proc/self/cgroup; echo; echo Gunakan: container-info PID untuk proses lain'"
  touch "$FLAG"
fi
EOF
chmod 755 /usr/local/bin/first-login.sh

mkdir -p /etc/skel/.config/autostart
cat > /etc/skel/.config/autostart/first-login.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=First Login Host Container Mini
Exec=/usr/local/bin/first-login.sh
X-GNOME-Autostart-enabled=true
EOF

# ---------------------------------------------------------------------
# 7. Bersihkan cache dan verifikasi
# ---------------------------------------------------------------------
info "Langkah 7: bersihkan cache"
apt clean
rm -rf /tmp/* /var/tmp/* || true

info "Verifikasi"
echo "--- $GREETER_CONF"
cat "$GREETER_CONF"
echo "--- $BG_DIR"
ls -l "$BG_DIR"
echo "--- $PLY_DIR"
ls -l "$PLY_DIR"
echo "--- Paket yang seharusnya sudah terhapus (kosong = benar)"
dpkg -l | grep -E "pulseaudio-module-bluetooth|xdg-desktop-portal-gnome" | grep '^ii' || true
echo "--- BusyBox di initramfs (harus muncul usr/bin/busybox)"
for img in /boot/initrd.img-*; do
  echo "$img:"; lsinitramfs "$img" | grep busybox || echo "  (tidak ditemukan)"
done
echo "--- /etc/os-release"
grep -E '^(NAME|PRETTY_NAME)=' /etc/os-release

echo
echo "Selesai. Lanjut ke Cubic: Kernel 5.15.0-204-generic, Compression gzip, Generate."
