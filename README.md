# 🐳 Host Container Mini

![Base](https://img.shields.io/badge/Base-Ubuntu%2022.04.5%20LTS-E95420?logo=ubuntu&logoColor=white)
![Desktop](https://img.shields.io/badge/Desktop-XFCE4-2284F2?logo=xfce&logoColor=white)
![Arch](https://img.shields.io/badge/Arsitektur-x86__64-blue)
![Builder](https://img.shields.io/badge/Builder-Cubic-green)
![Tahap](https://img.shields.io/badge/Tahap%201-Selesai-brightgreen)

**Host Container Mini** adalah distribusi Linux kustom berbasis **Ubuntu 22.04.5 LTS (Jammy Jellyfish)** dengan desktop ringan **XFCE4**. Distro ini dirancang sebagai *host* mini untuk mempelajari dan menjalankan teknologi container, lengkap dengan runtime, alat jaringan, alat cgroup, dan skrip bawaan untuk melihat **namespace** serta **cgroup** suatu proses.

> Proyek Mata Kuliah Sistem Operasi, Tahap 1.

---

## 📑 Daftar Isi

1. [Identitas Kelompok](#-identitas-kelompok)
2. [Ringkasan Distro](#-ringkasan-distro)
3. [Progres Pengembangan](#-progres-pengembangan)
4. [Paket yang Dipasang dan Dihapus](#-paket-yang-dipasang-dan-dihapus)
5. [Rootfs Mini Berbasis BusyBox](#-rootfs-mini-berbasis-busybox)
6. [Fitur B3: Info Namespace dan Cgroup](#-fitur-b3-info-namespace-dan-cgroup)
7. [Kustomisasi Tampilan](#-kustomisasi-tampilan)
8. [Cara Build (Cubic)](#-cara-build-dengan-cubic)
9. [Pengujian](#-pengujian)
10. [Download ISO](#-download-iso)
11. [Struktur Repositori](#-struktur-repositori)
12. [Catatan dan Kendala](#-catatan-dan-kendala)
13. [Sumber dan Referensi](#-sumber-dan-referensi)

---

## 👥 Identitas Kelompok

| Keterangan | Isi |
|---|---|
| Nomor Kelompok | 2 |
| Mata Kuliah | Sistem Operasi |
| Dosen Pengampu | JEFFRY, S.Kom., M.T |

| No | Nama | NIM | Peran |
|---|---|---|---|
| 1 | ALIF PUTRA LATIEF | 251011022 | Ketua |
| 2 | IKRAMUL MUSLIM | 251011024 | Anggota |
| 3 | ABDUL RAHIM | 251011055 | Anggota |
| 4 | FANI RAHIM | 251011060 | Anggota |
| 5 | ANDI ASHILAH TENRIPADA | 251011153 | Anggota |
| 6 | KAYLA CHANDRA | 251011138 | Anggota |
| 7 | NUR HIKMATUL AULIA | 251011152 | Anggota |
| 8 | PUTRI MARSALIA | 251011140 | Anggota |
| 9 | ANGGUN LISSOLATI | 251011049 | Anggota |
| 10 | SUCI RAMADHANI | 251011029 | Anggota |

---

## 🧭 Ringkasan Distro

| Item | Detail |
|---|---|
| Nama distro | Host Container Mini |
| Tipe | Distro pengembang container |
| Base | Ubuntu 22.04.5 LTS (Jammy) |
| Arsitektur | x86_64 |
| Desktop | XFCE4 + LightDM |
| Kernel | 5.15.0-204-generic (ISO dan sesi Live, dipilih di tab Kernel Cubic); sistem terinstal di VM uji memakai 6.8.0-149-generic (lihat [Catatan](#-catatan-dan-kendala)) |
| Boot splash | Plymouth tema kustom `distro-splash` |
| Autologin | Ya, hanya untuk mode Live (user `ubuntu`, sesi XFCE). Sistem terinstal meminta sandi |
| Fitur khusus | **B3**: info namespace dan cgroup suatu proses |
| Lingkungan tambahan | Rootfs Mini berbasis BusyBox (pembaruan build berikutnya) |
| Editor teks tambahan | Nano (pembaruan build berikutnya) |
| Zona waktu | Asia/Makassar |
| Alat build | Cubic (Custom Ubuntu ISO Creator) |
| Ukuran ISO | 4,47 GiB (4.801.540.096 byte) |

Ringkasan konfigurasi lengkap: [`tahap 1/konfigurasi/konfigurasi-sistem.txt`](tahap%201/konfigurasi/konfigurasi-sistem.txt).

**Catatan:** Nano dan Rootfs Mini merupakan pembaruan pada skrip build berikutnya. Keduanya belum dianggap tersedia pada ISO build 28 November 2026.

---

## 📈 Progres Pengembangan

| Tahap | Fokus | Status | Dokumentasi |
|---|---|---|---|
| **Tahap 1** | Remastering Ubuntu dengan Cubic, XFCE + LightDM, autologin, wallpaper, background login, Plymouth, 10 paket container, branding, skrip B3 | ✅ Selesai | [Folder `tahap 1/`](tahap%201/) |
| **Pembaruan Tahap 1** | Penambahan Nano dan pembuatan Rootfs Mini berbasis Busybox pada skrp build berikutnya | ✅ Selesai|  [`instalasi.sh`](tahap%201/skrip/instalasi.sh) |
| **Tahap 2** | Pengembangan lanjutan | ⏳ Dalam pengembangan dan pengujian |-|

---

## 📦 Paket yang Dipasang dan Dihapus

### Paket Distro (ISO awal: 10 Paket)

| No | Paket | Fungsi | Alasan dipilih |
|---|---|---|---|
| 1 | `runc` | Runtime container standar OCI | Inti untuk menjalankan container |
| 2 | `iproute2` | Perintah `ip` | Mengatur network namespace dan veth |
| 3 | `cgroup-tools` | `cgcreate`, `cgexec`, dll. | Membuat dan mengelola cgroup |
| 4 | `containerd` | Manajer siklus hidup container | Memakai `runc` di bawahnya |
| 5 | `iptables` | Firewall dan NAT | Aturan jaringan untuk container |
| 6 | `bridge-utils` | Perintah `brctl` | Membuat bridge jaringan container |
| 7 | `busybox` | Kumpulan utilitas mini | Rootfs mini untuk container uji |
| 8 | `curl` | Klien HTTP | Uji koneksi dan unduh rootfs |
| 9 | `htop` | Monitor proses | Memantau penggunaan sumber daya |
| 10 | `vim` | Editor teks | Menyunting konfigurasi |

### Tambahan Paket untuk Build Berikutnya

| No | Paket | Fungsi | Alasan dipilih |
|---|---|---|---|
| 11 | `nano` | Editor teks terminal | Memudahkan penyuntingan berkas di dalam Rootfs Mini |

Perintah pemasangan untuk build berikutnya:

```bash
apt install -y runc iproute2 cgroup-tools containerd iptables \
  bridge-utils busybox curl htop vim nano
```

**Catatan:** ISO build 28 November 2026 masih menggunakan 10 paket utama. Nano merupakan tambahan pada skrip build berikutnya sehingga jumlah paket utama pada konfigurasi baru menjadi 11.

### Paket yang Dihapus

GNOME dan aplikasi berat dihapus agar sistem lebih ringan dan tidak bentrok dengan XFCE + LightDM.

| No | Paket | Jenis | Alasan dihapus |
|---|---|---|---|
| 1 | `ubuntu-desktop` | Metapaket desktop GNOME | Diganti XFCE |
| 2 | `gnome-shell` | Shell desktop GNOME | Diganti XFCE |
| 3 | `gdm3` | Display manager GNOME | Diganti LightDM |
| 4 | `libreoffice*` | Paket office | Berat dan tidak relevan dengan tema container |
| 5 | `rhythmbox*` | Pemutar musik | Tidak relevan dengan tema |
| 6 | `thunderbird*` | Klien email | Tidak relevan dengan tema |
| 7 | `aisleriot` | Permainan kartu | Tidak relevan dengan tema |
| 8 | `gnome-mahjongg` | Permainan | Tidak relevan dengan tema |
| 9 | `gnome-mines` | Permainan | Tidak relevan dengan tema |
| 10 | `gnome-sudoku` | Permainan | Tidak relevan dengan tema |
| 11 | `pulseaudio-module-bluetooth` | Modul Bluetooth PulseAudio | Menyebabkan timeout 25 detik saat login bila tidak ada adaptor Bluetooth* |
| 12 | `xdg-desktop-portal-gnome` | Portal desktop GNOME | Sisa GNOME yang error di XFCE; digantikan `xdg-desktop-portal-gtk`* |

\* Ditambahkan dari hasil pengujian 29 November 2026. Sudah diterapkan di VM uji dan dimasukkan ke `instalasi.sh` untuk build berikutnya, tetapi belum ada di ISO build 28 November 2026.

Perintah penghapusan:

```bash
apt purge -y ubuntu-desktop gnome-shell gdm3 \
  libreoffice* rhythmbox* thunderbird* \
  aisleriot gnome-mahjongg gnome-mines gnome-sudoku

apt autoremove -y
```

Setelah itu `ubiquity`, `ubiquity-frontend-gtk`, dan `casper` dipasang ulang agar installer dan mode Live tetap utuh.

Daftar lengkap (termasuk paket dasar sistem): [`tahap 1/daftar-paket.txt`](tahap%201/daftar-paket.txt).

---

## 🐳 Rootfs Mini Berbasis BusyBox

Rootfs Mini merupakan lingkungan filesystem sederhana berbasis BusyBox yang dikembangkan untuk mempelajari konsep dasar container pada Linux.

Lingkungan ini dibuat secara terpisah dari filesystem utama Ubuntu dan ditempatkan pada direktori:

```bash
/opt/container-mini/rootfs
```

### A. Struktur Rootfs Mini

```text
rootfs/
├── bin/
│   ├── busybox
│   ├── sh
│   ├── ls
│   ├── pwd
│   ├── cd
│   ├── mkdir
│   ├── touch
│   ├── cp
│   ├── mv
│   ├── cat
│   ├── rm
│   └── nano
├── etc/
│   └── passwd
├── lib/
│   ├── libc.so.6
│   ├── libncursesw.so.6
│   ├── libtinfo.so.6
│   └── terminfo/
├── lib64/
│   └── ld-linux-x86-64.so.2
├── proc/
├── root/
└── kelompok_2/
```

Struktur aktual dapat bertambah sesuai kebutuhan library dan pengujian.

### B. Komponen Rootfs Mini

| Komponen | Fungsi |
|---|---|
| `bin/busybox` | Menyediakan berbagai perintah dasar Linux |
| `bin/` | Menyimpan BusyBox dan tautan perintahnya |
| `bin/nano` | Editor teks terminal |
| `etc/passwd` | Informasi akun root |
| `lib/` | Library yang dibutuhkan program |
| `lib64/` | Dynamic linker |
| `lib/terminfo/` | Informasi terminal yang dibutuhkan Nano |
| `proc/` | Titik pemasangan procfs |
| `root/` | Direktori home root |
| `kelompok_2/` | Direktori kerja pengujian |

### C. Menjalankan Rootfs Mini

Rootfs Mini dijalankan menggunakan kombinasi `unshare` dan `chroot`.

```bash
sudo unshare --pid --fork --mount-proc --uts --net --ipc --mount \
  chroot /opt/container-mini/rootfs /bin/busybox sh
```

Fungsi masing-masing opsi:

| Opsi | Fungsi |
|---|---|
| `unshare` | Membuat namespace baru |
| `--pid` | Membuat PID namespace baru |
| `--fork` | Membuat proses anak |
| `--mount-proc` | Memasang procfs pada namespace baru |
| `--uts` | Mengisolasi hostname dan domain name |
| `--net` | Membuat network namespace baru |
| `--ipc` | Membuat IPC namespace baru |
| `--mount` | Membuat mount namespace baru |
| `chroot` | Mengubah direktori root yang terlihat oleh proses |
| `/bin/busybox sh` | Menjalankan shell BusyBox |

Ketika berhasil masuk, prompt terminal akan berubah menjadi:

```text
/ #
```

Hal tersebut menunjukkan bahwa shell BusyBox sedang berjalan di lingkungan Rootfs Mini.

### D. Pengujian Perintah Dasar Linux

Pengujian dilakukan di dalam shell BusyBox untuk membuktikan bahwa perintah dasar Linux dapat digunakan.

Contoh pengujian:

```bash
pwd
ls

mkdir latihan
cd latihan

touch catatan.txt
echo "Pengujian Rootfs Mini" > catatan.txt

cat catatan.txt

cp catatan.txt salinan.txt
mv salinan.txt hasil.txt

ls

rm hasil.txt

cd /
```

Perintah tersebut digunakan untuk membuktikan fungsi dasar pengelolaan berkas dan direktori di dalam Rootfs Mini.

### E. Pengujian Nano

Nano digunakan untuk menyunting berkas teks di dalam Rootfs Mini.

Sebelum menjalankan Nano, variabel terminal perlu disesuaikan:

```bash
export TERM=xterm-256color
```

Kemudian jalankan:

```bash
cd /kelompok_2
nano distro.txt
```

Untuk menyimpan berkas:

1. Tekan `Ctrl + O`.
2. Tekan `Enter`.
3. Tekan `Ctrl + X` untuk keluar.

Verifikasi isi berkas:

```bash
cat distro.txt
```

Pengujian Nano dinyatakan berhasil apabila editor dapat dibuka, berkas dapat disimpan, dan isinya dapat dibaca kembali.

### F. Hubungan Rootfs, Namespace, dan Chroot

Ketiga komponen tersebut memiliki fungsi berbeda:

- **Rootfs:** menyediakan struktur filesystem yang digunakan oleh proses di dalam lingkungan.
- **Namespace:** memberikan isolasi terhadap sumber daya tertentu, seperti proses, jaringan, hostname, IPC, dan mount.
- **Chroot:** mengubah direktori root yang terlihat oleh proses dan turunannya.

Kombinasi tersebut digunakan sebagai demonstrasi konsep dasar container Linux. `chroot` sendiri bukan mekanisme keamanan container yang lengkap.

**Catatan:** Rootfs Mini bukan pengganti init system utama Ubuntu. Host Container Mini tetap menggunakan systemd sebagai init system.

---

## 🔍 Fitur B3: Info Namespace dan Cgroup

Distro ini membawa tiga komponen untuk fitur B3:

| Komponen | Lokasi | Fungsi |
|---|---|---|
| `first-login.sh` | `/usr/local/bin/first-login.sh` | Saat login pertama, menampilkan sambutan, `uname -a`, namespace, dan cgroup proses saat ini |
| `container-info` | `/usr/local/bin/container-info` | Menampilkan namespace dan cgroup untuk PID tertentu |
| `first-login.desktop` | `/etc/skel/.config/autostart/` | Menjalankan `first-login.sh` otomatis saat desktop dimulai |

Cara pakai:

```bash
container-info          # untuk proses shell saat ini
container-info 1        # untuk proses init (PID 1)
container-info <PID>    # untuk proses lain
```

> Untuk memeriksa proses milik root (misalnya PID 1), jalankan dengan `sudo container-info 1`. Tanpa `sudo`, namespace PID 1 tidak bisa dibaca oleh pengguna biasa dan muncul `Permission denied`. Proses milik pengguna sendiri bisa diperiksa tanpa `sudo`.

Contoh keluaran `container-info 1`:

```text
=== Namespace PID 1 ===
lrwxrwxrwx 1 root root 0 ... cgroup -> 'cgroup:[4026532321]'
lrwxrwxrwx 1 root root 0 ... ipc    -> 'ipc:[4026532319]'
lrwxrwxrwx 1 root root 0 ... mnt    -> 'mnt:[4026532317]'
lrwxrwxrwx 1 root root 0 ... net    -> 'net:[4026531840]'
lrwxrwxrwx 1 root root 0 ... pid    -> 'pid:[4026532320]'
lrwxrwxrwx 1 root root 0 ... uts    -> 'uts:[4026532318]'
...
=== Cgroup PID 1 ===
0::/init.scope
```

Awalan `0::` menandakan sistem memakai cgroup v2, dan PID 1 (systemd) berada di cgroup `init.scope`.

---

## 🎨 Kustomisasi Tampilan

Tema visual: **paus pembawa tumpukan container** (terinspirasi tema container/Docker, digambar sendiri dengan palet warna berbeda). Logo dan kedua background memakai palet yang senada (biru, cyan, tosca, coral).

| Elemen | Berkas | Cara |
|---|---|---|
| Wallpaper desktop | `/usr/share/backgrounds/distro-custom/wallpaper-distro.jpg` (1920×1080) | Diatur lewat `xfce4-desktop.xml` di `/etc/skel` |
| Background layar login | `/usr/share/backgrounds/distro-custom/login-bg.jpg` (1920×1080) | Baris `background=` dan `user-background=false` di `/etc/lightdm/lightdm-gtk-greeter.conf`; sengaja berbeda dari wallpaper desktop |
| Boot splash | `/usr/share/plymouth/themes/distro-splash/logo-distro.png` (256×256, PNG transparan) | Tema Plymouth `distro-splash` (script module), lalu `update-initramfs -u -k all` |
| Nama distro | `/etc/os-release` dan `/etc/lsb-release` | Diubah menjadi "Host Container Mini" (`ID_LIKE=debian` dan `VERSION_CODENAME=jammy` tidak diubah). `PRETTY_NAME` ditimpa Cubic saat generate ISO (lihat [Catatan](#-catatan-dan-kendala)) |
| Autologin | `/etc/lightdm/lightdm.conf.d/50-live-autologin.conf` | Autologin user live `ubuntu`. Berkas ini ikut tersalin ke sistem terinstal (lihat [Catatan](#-catatan-dan-kendala)) |

Berkas gambar ada di [`tahap 1/assets/`](tahap%201/assets/).

### Logo, Wallpaper, dan Background Login

Ketiga gambar memakai satu tema: paus pembawa tumpukan container di laut biru, dengan palet biru, cyan, tosca, dan coral.

| Logo boot splash | Background layar login | Wallpaper desktop |
|:---:|:---:|:---:|
| <img src="tahap%201/assets/logo-distro.png" width="250"> | <img src="tahap%201/assets/login-bg.jpg" width="250"> | <img src="tahap%201/assets/wallpaper-distro.jpg" width="250"> |
| `logo-distro.png` | `login-bg.jpg` | `wallpaper-distro.jpg` |

| Gambar | Ukuran | Format | Dipakai di | Keterangan |
|---|---|---|---|---|
| Logo | 256×256 px | PNG, latar transparan | Layar boot (Plymouth `distro-splash`) | Paus dan container berwarna, dengan tulisan "Host Container Mini" dan "CONTAINER • NAMESPACE • CGROUP" |
| Wallpaper | 1920×1080 px | JPG baseline | Desktop XFCE | Paus berwarna penuh di laut dalam dengan gelembung dan ombak; sisi kiri dikosongkan agar ikon desktop terbaca |
| Background login | 1920×1080 px | JPG baseline | Layar login LightDM | Versi gelap dengan paus bergaya garis tipis bercahaya di kanan bawah, supaya kotak sandi di tengah tidak tertutup |

Hasil wallpaper pada sistem terinstal dapat dilihat di [Gambar 22](tahap%201/screenshots/22.png).

Cara pemasangan ada di bagian [Cara Build](#-cara-build-dengan-cubic), pada sub-bagian "Mengganti tampilan pada proyek yang sudah ada".

---

## 🔧 Cara Build dengan Cubic

### Persiapan

- VM Ubuntu 22.04 di VirtualBox: RAM 3 GB, 2 CPU, disk 50 GB.
- Shared folder VirtualBox (Guest Additions terpasang).
- Bahan: ISO `ubuntu-22.04.5-desktop-amd64.iso`, `logo-distro.png`, `wallpaper-distro.jpg`, `login-bg.jpg`.

### Langkah singkat

1. **Salin bahan ke disk VM** (jangan jalankan Cubic langsung di shared folder):

   ```bash
   mkdir -p ~/cubic-proyek ~/assets
   rsync -ah --progress /media/sf_Proyek_5/ubuntu-22.04.5-desktop-amd64.iso ~/cubic-proyek/
   cp /media/sf_Proyek_5/logo-distro.png /media/sf_Proyek_5/wallpaper-distro.jpg /media/sf_Proyek_5/login-bg.jpg ~/assets/
   ```

2. **Pasang Cubic:**

   ```bash
   sudo apt-add-repository universe
   sudo apt-add-repository ppa:cubic-wizard/release
   sudo apt update && sudo apt install -y cubic
   ```

3. **Buat proyek di Cubic:** project directory `~/cubic-proyek`, pilih ISO lokal, isi Filename `host-container-mini.iso` dan Volume ID `HostContainerMini`.

4. **Di terminal Cubic (chroot):** jalankan langkah berikut secara manual, atau sekaligus lewat skrip [`tahap 1/skrip/instalasi.sh`](tahap%201/skrip/instalasi.sh) (*drag-and-drop* `instalasi.sh`, `wallpaper-distro.jpg`, `login-bg.jpg`, dan `logo-distro.png` ke terminal Cubic, klik **Copy**, lalu `bash instalasi.sh`).

   1. Update repo (`universe`, `multiverse`).
   2. Pasang XFCE + LightDM, hapus GNOME dan aplikasi berat, termasuk `pulseaudio-module-bluetooth` dan `xdg-desktop-portal-gnome` (penyebab login lambat, lihat [Catatan](#-catatan-dan-kendala)).
   3. Atur autologin.
   4. Pasang wallpaper desktop dan background login, lalu arahkan `lightdm-gtk-greeter.conf`.
   5. Buat tema Plymouth dengan logo baru, lalu `update-initramfs -u -k all`.
   6. Pasang paket utama, branding, zona waktu, skrip B3. ISO awal menggunakan 10 paket; skrip build berikutnya menambahkan Nano sehingga menjadi 11 paket.
   7. Pada pembaruan skrip build berikutnya, buat Rootfs Mini berbasis BusyBox di `/opt/container-mini/rootfs`.
   8. Bersihkan cache (`apt clean`).

5. **Generate:** tab Packages dibiarkan default, tab Kernel pilih `5.15.0-204-generic`, tab Compression pilih `gzip`, lalu klik **Generate**.

### Mengganti tampilan pada proyek yang sudah ada

Buka kembali proyek `~/cubic-proyek` di Cubic sampai terminal `root@cubic` muncul, lalu:

```bash
cd /usr/share/backgrounds/distro-custom
rm -f wallpaper-distro.jpg login-bg.jpg
# seret wallpaper-distro.jpg dan login-bg.jpg ke terminal Cubic, klik Copy
chmod 755 /usr/share/backgrounds/distro-custom
chmod 644 /usr/share/backgrounds/distro-custom/*.jpg
sed -i 's#^background=.*#background=/usr/share/backgrounds/distro-custom/login-bg.jpg#' /etc/lightdm/lightdm-gtk-greeter.conf
grep -q '^user-background=' /etc/lightdm/lightdm-gtk-greeter.conf || \
  sed -i '/^\[greeter\]/a user-background=false' /etc/lightdm/lightdm-gtk-greeter.conf

cd /usr/share/plymouth/themes/distro-splash
rm -f logo-distro.png
# seret logo-distro.png ke terminal Cubic, klik Copy
chmod 644 logo-distro.png
update-initramfs -u -k all
```

Lalu Generate ulang dengan kernel `5.15.0-204-generic` dan kompresi `gzip`.

---

## ✅ Pengujian

Pengujian dilakukan pada ISO hasil build ulang (`host-container-mini.iso`, tampilan baru) di VM baru VirtualBox (RAM 4 GB, disk virtual 25 GB), dimulai dari boot ISO lalu instalasi ke disk virtual. Gambar 1-14 (proses build) diambil pada build pertama tanggal 25 November 2026. Build ulang tanggal 28 November hanya mengganti wallpaper, background login, dan logo boot.

Keterangan status: ✅ sudah diuji dan ada buktinya, ⏳ belum diuji atau belum ada tangkapan layar.

| No | Yang diuji | Hasil | Bukti |
|---|---|:---:|---|
| 1 | Proses build ISO di Cubic (terminal chroot, `update-initramfs`, Generate) | ✅ | [Gambar 1](tahap%201/screenshots/1.png) sampai [Gambar 14](tahap%201/screenshots/14.png) |
| 2 | ISO baru bisa boot dan layar Welcome installer tampil | ✅ | [Gambar 15](tahap%201/screenshots/15.png) |
| 3 | Installer berjalan: pilih keyboard, jenis instalasi (Minimal), dan pembuatan akun | ✅ | [Gambar 16](tahap%201/screenshots/16.png), [Gambar 17](tahap%201/screenshots/17.png), [Gambar 18](tahap%201/screenshots/18.png) |
| 4 | Instalasi ke disk berhasil, login ke desktop XFCE dengan wallpaper kustom baru (sistem terinstal) | ✅ | [Gambar 21](tahap%201/screenshots/21.png), [Gambar 22](tahap%201/screenshots/22.png) |
| 5 | Logo Plymouth baru muncul saat boot | ✅ | [Gambar 19](tahap%201/screenshots/19.png) |
| 6 | Jendela first-login (sambutan, namespace, cgroup) | ✅ | [Gambar 26](tahap%201/screenshots/26.png) |
| 7 | `runc --version`, `ip a` | ✅ | [Gambar 23](tahap%201/screenshots/23.png) |
| 8 | `container-info 1` (dengan dan tanpa `sudo`) | ✅ | [Gambar 24](tahap%201/screenshots/24.png) |
| 9 | `cat /etc/os-release` menampilkan `NAME="Host Container Mini"` | ✅ | [Gambar 25](tahap%201/screenshots/25.png) |
| 10 | Layar login LightDM dengan background login kustom (sistem terinstal) | ✅ | [Gambar 20](tahap%201/screenshots/20.png) |
| 11 | Mode Live (Try Host): boot dari ISO, autologin user `ubuntu`, desktop dan wallpaper kustom tampil | ✅ | [Gambar 27](tahap%201/screenshots/27.png), [Gambar 28](tahap%201/screenshots/28.png), [Gambar 15](tahap%201/screenshots/15.png), [Gambar 29](tahap%201/screenshots/29.png), dan [Gambar 30](tahap%201/screenshots/30.png) |
| 12 | Perintah `container-info` dan `/etc/os-release` di mode Live | ✅ | [Gambar 31](tahap%201/screenshots/31.png) |
| 13 | Pengujian lingkungan container mini menggunakan namespace dan chroot (`sudo unshare --pid --fork --mount-proc --uts --net --ipc --mount chroot /opt/container-mini/rootfs /bin/busybox sh`) untuk menjalankan BusyBox dengan root filesystem terpisah dan namespace terisolasi | ✅ | [Gambar 32](tahap%201/screenshots/32.png) |
| 14 | Pengujian penggunaan perintah dasar Linux (`ls`, `pwd`, `cd`, `mkdir`, `touch`, `cp`, `mv`, `cat`, dan `rm`) di dalam lingkungan BusyBox | ✅ | [Gambar 33](tahap%201/screenshots/33.png) |
| 15 | Pengujian Nano di dalam Rootfs Mini, termasuk membuka, menyimpan, dan membaca kembali berkas | ✅ | [Gambar 34](tahap%201/screenshots/34.png)  |

### Galeri screenshot

Klik gambar untuk membukanya dalam ukuran penuh. Semua tangkapan layar ada di [`tahap 1/screenshots/`](tahap%201/screenshots/).

#### Pengujian ISO baru

<table>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/15.png"><img src="tahap%201/screenshots/15.png" width="250"><br><b>Gambar 15</b></a><br>Layar Welcome installer</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/16.png"><img src="tahap%201/screenshots/16.png" width="250"><br><b>Gambar 16</b></a><br>Keyboard layout</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/17.png"><img src="tahap%201/screenshots/17.png" width="250"><br><b>Gambar 17</b></a><br>Minimal installation</td>
  </tr>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/18.png"><img src="tahap%201/screenshots/18.png" width="250"><br><b>Gambar 18</b></a><br>Memasukkan username dan password</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/19.png"><img src="tahap%201/screenshots/19.png" width="250"><br><b>Gambar 19</b></a><br>Tampilan Logo</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/20.png"><img src="tahap%201/screenshots/20.png" width="250"><br><b>Gambar 20</b></a><br>Tampilan Login</td>
  </tr>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/21.png"><img src="tahap%201/screenshots/21.png" width="250"><br><b>Gambar 21</b></a><br>Tampilan Utama Sistem Operasi</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/22.png"><img src="tahap%201/screenshots/22.png" width="250"><br><b>Gambar 22</b></a><br>Terminal</td>
  </tr>
</table>

#### Pengujian fitur dan mode Live (Gambar 23-33)

<table>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/23.png"><img src="tahap%201/screenshots/23.png" width="250"><br><b>Gambar 23</b></a><br><code>runc --version</code> dan <code>ip a</code></td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/24.png"><img src="tahap%201/screenshots/24.png" width="250"><br><b>Gambar 24</b></a><br><code>container-info 1</code> dengan dan tanpa <code>sudo</code></td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/25.png"><img src="tahap%201/screenshots/25.png" width="250"><br><b>Gambar 25</b></a><br><code>cat /etc/os-release</code></td>
  </tr>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/26.png"><img src="tahap%201/screenshots/26.png" width="250"><br><b>Gambar 26</b></a><br>Jendela first-login</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/27.png"><img src="tahap%201/screenshots/27.png" width="250"><br><b>Gambar 27</b></a><br>Mode Live</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/28.png"><img src="tahap%201/screenshots/28.png" width="250"><br><b>Gambar 28</b></a><br>Mode Live</td>
  </tr>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/29.png"><img src="tahap%201/screenshots/29.png" width="250"><br><b>Gambar 29</b></a><br>Mode Live</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/30.png"><img src="tahap%201/screenshots/30.png" width="250"><br><b>Gambar 30</b></a><br>Mode Live</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/31.png"><img src="tahap%201/screenshots/31.png" width="250"><br><b>Gambar 31</b></a><br><code>container-info</code> dan <code>/etc/os-release</code> di mode Live</td>
  </tr>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/32.png"><img src="tahap%201/screenshots/32.png" width="250"><br><b>Gambar 32</b></a><br>Pengujian Rootfs Mini menggunakan BusyBox, namespace, dan chroot</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/33.png"><img src="tahap%201/screenshots/33.png" width="250"><br><b>Gambar 33</b></a><br>Pengujian perintah dasar Linux di dalam BusyBox</td>
  </tr>
</table>

#### Proses build dan persiapan (Gambar 1-14)

<details>
<summary>Tampilkan Gambar 1-14</summary>

<table>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/1.png"><img src="tahap%201/screenshots/1.png" width="250"><br><b>Gambar 1</b></a><br>Menambah repositori universe</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/2.png"><img src="tahap%201/screenshots/2.png" width="250"><br><b>Gambar 2</b></a><br>Menambah PPA Cubic</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/3.png"><img src="tahap%201/screenshots/3.png" width="250"><br><b>Gambar 3</b></a><br>apt update setelah PPA Cubic</td>
  </tr>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/4.png"><img src="tahap%201/screenshots/4.png" width="250"><br><b>Gambar 4</b></a><br>Memasang Cubic (apt install)</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/5.png"><img src="tahap%201/screenshots/5.png" width="250"><br><b>Gambar 5</b></a><br>Cubic terpasang, layar awal</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/6.png"><img src="tahap%201/screenshots/6.png" width="250"><br><b>Gambar 6</b></a><br>Pengaturan proyek: nama ISO, Volume ID, Release</td>
  </tr>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/7.png"><img src="tahap%201/screenshots/7.png" width="250"><br><b>Gambar 7</b></a><br>Cubic mengekstrak ISO induk</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/8.png"><img src="tahap%201/screenshots/8.png" width="250"><br><b>Gambar 8</b></a><br>Daftar paket snap (tidak ada yang dihapus)</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/9.png"><img src="tahap%201/screenshots/9.png" width="250"><br><b>Gambar 9</b></a><br>Terminal chroot Cubic (root@cubic)</td>
  </tr>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/10.png"><img src="tahap%201/screenshots/10.png" width="250"><br><b>Gambar 10</b></a><br>apt update di dalam chroot</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/11.png"><img src="tahap%201/screenshots/11.png" width="250"><br><b>Gambar 11</b></a><br>Isi /etc/casper.conf</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/12.png"><img src="tahap%201/screenshots/12.png" width="250"><br><b>Gambar 12</b></a><br>Pilihan paket yang dihapus saat instalasi</td>
  </tr>
  <tr>
    <td align="center" valign="top"><a href="tahap%201/screenshots/13.png"><img src="tahap%201/screenshots/13.png" width="250"><br><b>Gambar 13</b></a><br>Tab Kernel: 5.15.0-204-generic dipilih</td>
    <td align="center" valign="top"><a href="tahap%201/screenshots/14.png"><img src="tahap%201/screenshots/14.png" width="250"><br><b>Gambar 14</b></a><br>Generate ISO selesai (build pertama, 25 Nov 2026)</td>
  </tr>
</table>

</details>

---

## 💿 Download ISO

ISO berukuran 4,47 GiB sehingga tidak bisa diunggah ke GitHub (batas 100 MB per file).

| Item | Nilai |
|---|---|
| Link unduh | `https://drive.google.com/drive/folders/1eLRg6BnYWqquyWihvkxLRjotYkGPRzbk?usp=sharing` |
| Nama file | `host-container-mini.iso` |
| Ukuran | 4.801.540.096 byte |
| MD5 | `c236a36c63c9756b8faa4756cb4a407f` |

Verifikasi setelah mengunduh:

```bash
md5sum host-container-mini.iso
```

Windows (PowerShell): `Get-FileHash host-container-mini.iso -Algorithm MD5`

---

## 📂 Struktur Repositori

```text
Proyek_Sisitem_Operasi/
├── README.md
└── tahap 1/
    ├── assets/
    │   ├── logo-distro.png
    │   ├── wallpaper-distro.jpg
    │   └── login-bg.jpg
    │
    ├── konfigurasi/
    │   └── konfigurasi-sistem.txt
    │
    ├── screenshots/
    │   ├── 1.png
    │   ├── 2.png
    │   ├── ...
    │   └── 33.png
    │
    ├── skrip/
    │   └── instalasi.sh
    │
    └── daftar-paket.txt
```

| Berkas / folder | Isi |
|---|---|
| `tahap 1/assets/` | Logo boot splash, wallpaper desktop, dan background layar login |
| `tahap 1/konfigurasi/konfigurasi-sistem.txt` | Ringkasan konfigurasi sistem |
| `tahap 1/screenshots/` | Dokumentasi proses build dan pengujian (`1.png` sampai `33.png`) |
| `tahap 1/skrip/instalasi.sh` | Seluruh perintah build di chroot Cubic |
| `tahap 1/daftar-paket.txt` | Daftar paket dan alasan pemilihan |

---

## 📝 Catatan dan Kendala

| Masalah | Penyebab | Solusi |
|---|---|---|
| Shared folder tidak muncul di Ubuntu | Guest Additions belum terpasang | `apt install virtualbox-guest-utils virtualbox-guest-x11`, tambah user ke grup `vboxsf`, reboot |
| Salinan ISO terhenti di tengah | `Ctrl+C` tertekan / disk VM penuh | Perbesar disk, salin ulang dengan `rsync --progress` |
| Disk VM kurang untuk Cubic | Disk awal hanya 20 GB | Perbesar ke 50 GB (Virtual Media Manager + GParted) |
| Peringatan `cryptsetup` saat `update-initramfs` | Lingkungan chroot tidak punya `/dev/sda3` | Aman diabaikan |
| Init system | Ubuntu memakai systemd, bukan BusyBox init. Desktop XFCE, LightDM (`systemd-logind`), PulseAudio, NetworkManager, installer Ubiquity, dan mode Live (casper) bergantung pada systemd, sehingga mengganti init sistem dengan BusyBox akan merusak desktop dan installer | Init sistem tetap systemd. BusyBox dipakai di dua tempat: (1) di initramfs untuk tahap awal boot sebelum systemd mengambil alih, dan (2) sebagai shell di dalam Rootfs Mini/PID namespace menggunakan `unshare`. Pengujian Rootfs Mini menggunakan BusyBox dan chroot didokumentasikan di Gambar 32. Konfirmasi ke dosen bila BusyBox harus menjadi init sistem |
| Layar login terpotong atau melompat ukuran setelah Log In (background login tertinggal di pojok) | Guest Additions mengubah resolusi VM mengikuti jendela setelah login, sehingga layar login (resolusi bawaan) dan desktop (resolusi tersimpan) berbeda | Khusus VM uji: matikan Tilik → Otomatis Ubah Ukuran Tampilan Guest, lalu samakan resol


<!-- ===== 1. Tambahkan di bawah badge "Tahap 1" ===== -->

![Tahap 2](https://img.shields.io/badge/Tahap%202-Diuji-brightgreen)

<!-- ===== 2. Ganti baris "Tahap 2" di tabel Progres Pengembangan ===== -->

| **Tahap 2** | Container dengan runc, modul kernel B3 `nsinfo`, banner login | ✅ Use case dan B3 diuji; BusyBox init belum dipenuhi | [Folder `tahap2/`](tahap2/) |

<!-- ===== 3. Sisipkan sebagai bagian baru sebelum "Kustomisasi Tampilan" ===== -->

## 🚀 Tahap 2

Dikerjakan langsung pada sistem yang dipasang dari ISO Tahap 1 (tanpa ISO baru). VM uji kemudian diperbarui ke **Ubuntu 24.04, kernel 6.8.0-163**.

### Use case: host container mini

Container `demo1` dijalankan dengan `runc` dan rootfs BusyBox.

| Pengujian | Hasil |
|---|---|
| Isolasi proses | `sh` menjadi PID 1 |
| Jaringan veth | Host `10.10.0.1`, container `10.10.0.2`, ping 0% loss |
| `memory.max` | 52428800 byte (50 MB) |
| `pids.max` | 20 |

### Modifikasi kernel B3: modul `nsinfo`

Menampilkan namespace dan cgroup suatu proses lewat `/dev/nsinfo`.

```bash
make
sudo insmod nsinfo.ko
cat /dev/nsinfo
echo <PID> > /dev/nsinfo
cat /dev/nsinfo
```

Namespace container yang ditampilkan modul sama dengan isi `/proc/<PID>/ns`.

### Banner login

Teks `Host Container Mini - Kelompok 2 (SevenTree)` ditulis ke `/etc/issue` dan `/etc/motd`. Banner tampil pada login konsol teks, bukan layar login grafis.

### Kendala

Modul awalnya ditolak (`Invalid parameters`) pada kernel 6.8.0-149 buatan 22.04, sedangkan header berasal dari repositori 24.04. Modul berhasil dimuat setelah `apt full-upgrade`.

### Belum dipenuhi

BusyBox init. Sistem masih memakai systemd.

<!-- ===== 4. Ganti perintah di "C. Menjalankan Rootfs Mini" ===== -->

```bash
sudo unshare --pid --fork --uts --net --ipc --mount \
  --mount-proc=/opt/container-mini/rootfs/proc \
  chroot /opt/container-mini/rootfs /bin/busybox sh
```

<!-- ===== 5. Tambahkan di "Struktur Repositori", sejajar dengan "tahap 1/" ===== -->

```text
└── tahap2/
    ├── README.md
    ├── nsinfo.c
    ├── Makefile
    ├── config.json
    ├── laporan/
    └── screenshot/
```
