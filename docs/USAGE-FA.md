# راهنمای استفاده از Custom Debian OS

## وضعیت فعلی شما
- سیستم: ویندوز
- پروژه: در مسیر `C:\Users\farbod\Desktop\New folder\os`
- WSL: نصب نیست

---

## راه ۱: نصب WSL + Ubuntu (پیشنهادی — روی خود ویندوز)

### مرحله ۱: نصب WSL
PowerShell را به صورت **Run as Administrator** باز کنید و اجرا کنید:
```powershell
wsl --install -d Ubuntu-22.04
```
سیستم ری‌استارت می‌شود. بعد از ری‌استارت، Ubuntu اجرا می‌شود و از شما username و password می‌خواهد.

### مرحله ۲: کپی پروژه به WSL
داخل Ubuntu terminal:
```bash
# پوشه home را آماده کنید
mkdir -p ~/projects
# کپی پروژه از ویندوز به WSL
cp -r /mnt/c/Users/farbod/Desktop/New\ folder/os ~/projects/custom-os
cd ~/projects/custom-os
```

### مرحله ۳: نصب وابستگی‌ها
```bash
sudo apt update
sudo apt install -y live-build debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin
```

### مرحله ۴: بیلد ISO
```bash
sudo ./build.sh
```
این مرحله **۳۰ دقیقه تا ۲ ساعت** طول می‌کشد (بسته به سرعت اینترنت و سیستم).

### مرحله ۵: پیدا کردن ISO
```bash
ls -lh output/
# فایل ISO اینجا خواهد بود:
# output/custom-os-bookworm-YYYYMMDD.iso
```

### مرحله ۶: کپی ISO به ویندوز
```bash
cp output/*.iso /mnt/c/Users/farbod/Desktop/
```

---

## راه ۲: ماشین مجازی (VirtualBox / VMware)

### مرحله ۱: دانلود Ubuntu
از سایت https://ubuntu.com/download/desktop اوبونتو را دانلود کنید.

### مرحله ۲: ساخت ماشین مجازی
- VirtualBox یا VMware را نصب کنید
- یک ماشین مجازی Ubuntu بسازید (حداقل ۴GB RAM، ۳۰GB دیسک)
- اوبونتو را نصب کنید

### مرحله ۳: کپی پروژه
پروژه را با USB یا shared folder به ماشین مجازی منتقل کنید.

### مرحله ۴: بیلد
```bash
sudo apt install -y live-build debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin
sudo ./build.sh
```

---

## راه ۳: استفاده از Docker (سریع‌ترین)

### مرحله ۱: نصب Docker Desktop
از https://www.docker.com/products/docker-desktop دانلود و نصب کنید.

### مرحله ۲: ساخت Dockerfile
```dockerfile
FROM debian:bookworm
RUN apt-get update && apt-get install -y \
    live-build debootstrap squashfs-tools xorriso \
    grub-pc-bin grub-efi-amd64-bin sudo
WORKDIR /build
```

### مرحله ۳: بیلد با Docker
```bash
# ساخت ایمیج
docker build -t debian-builder .

# اجرای بیلد
docker run --rm -v "C:\Users\farbod\Desktop\New folder\os:/build" -w /build debian-builder ./build.sh
```

---

## بعد از ساخت ISO — تست

### تست با QEMU (روی ویندوز)
1. QEMU را از https://qemu.weilnetz.de/ دانلود و نصب کنید
2. اجرا کنید:
```bash
qemu-system-x86_64.exe -m 4096 -enable-kvm -cdrom output\custom-os-*.iso -boot d
```

### تست با VirtualBox
1. VirtualBox را نصب کنید
2. New VM → Linux → Debian (64-bit)
3. ISO را به عنوان CD mount کنید
4. VM را اجرا کنید

### نوشتن روی USB
1. balenaEtcher را از https://etcher.balena.io/ دانلود کنید
2. ISO را انتخاب کنید
3. USB را انتخاب کنید
4. Flash را بزنید

---

## خلاصه سریع

| مرحله | دستور | زمان |
|-------|-------|------|
| نصب WSL | `wsl --install -d Ubuntu-22.04` (PowerShell Admin) | ۱۰ دقیقه |
| نصب ابزارها | `sudo apt install -y live-build debootstrap ...` | ۲ دقیقه |
| بیلد ISO | `sudo ./build.sh` | ۳۰-۱۲۰ دقیقه |
| تست | QEMU یا VirtualBox یا USB | ۵ دقیقه |

---

## مشکلات احتمالی

### خطای apt update
```bash
sudo apt update --fix-missing
```

### خطای کمبود فضا
حداقل **۱۰GB** فضای آزاد نیاز دارید.

### خطای live-build
```bash
sudo lb clean --purge
sudo ./build.sh
```

### بیلد سریع‌تر
برای تست سریع، لیست پکیج‌ها را کم کنید:
```bash
# فایل config/package-lists/custom-os.list.chroot را ویرایش کنید
# و پکیج‌های غیرضروری را کامنت کنید (#)
```
