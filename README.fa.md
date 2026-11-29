<div align="center">

# 🧱 سیستم‌عامل سفارشی دبیان

**یک ISO زندهٔ دبیان ۱۲ «bookworm» به‌صورت بازتولیدپذیر، ساخته‌شده با `live-build`.**

[![Base](https://img.shields.io/badge/base-Debian%2012%20bookworm-a80030?logo=debian&logoColor=white)](https://www.debian.org/)
[![Tool](https://img.shields.io/badge/builder-live--build-2ea043)](#)
[![Arch](https://img.shields.io/badge/arch-amd64-4c8eda)](#)

[English](README.md) · [فارسی](README.fa.md)

</div>

---

یک ایمیج زندهٔ دبیان تمیز و اسکریپت‌شده: با یک دستور rootfs ساخته می‌شود، برندینگ و
هوک‌های سیستمی اعمال می‌شوند، squashfs ساخته می‌شود و یک ISO بوت‌شدنی با GRUB برای
BIOS و UEFI تولید می‌شود.

## ✨ چه می‌کند

`build.sh` یک خط تولید ۸ مرحله‌ای است:

| مرحله | کار |
|---|---|
| ۱ | نصب `live-build`، `debootstrap`، `squashfs-tools`، `xorriso` و بسته‌های GRUB |
| ۲ | آماده‌سازی پوشهٔ ساخت تمیز |
| ۳ | `lb config` — bookworm، amd64، GRUB، squashfs، `main contrib non-free non-free-firmware` |
| ۴ | کپی `config/` (لیست بسته‌ها، هوک‌ها، includeها) و اصلاح CRLF |
| ۵ | `lb bootstrap` |
| ۶ | `lb chroot` — نصب بسته‌ها و اجرای هوک‌ها |
| ۷ | `lb binary` — squashfs و ISO |
| ۸ | کپی ISO در `output/` با تاریخ |

## 🚀 ساخت

```bash
sudo apt install live-build debootstrap squashfs-tools xorriso
sudo ./build.sh
```

خروجی: `output/custom-os-bookworm-YYYYMMDD.iso`

نیازمندی‌ها: هاست دبیان/اوبونتو، دسترسی root و حدود ۱۰ گیگ فضای آزاد.

## 🗂 ساختار پروژه

```
custom-debian-os/
├── build.sh                                   # خط تولید ۸ مرحله‌ای
├── build-fast.sh                              # نسخهٔ سریع‌تر
├── setup-windows.sh                           # کمک برای هاست ویندوز
├── config/
│   ├── hooks/01-system-config.hook.chroot     # کاربر، لوکال، سرویس‌ها
│   ├── hooks/02-branding.hook.chroot          # os-release، issue، motd
│   ├── hooks/03-post-install.hook.chroot      # تنظیمات بعد از نصب
│   ├── hooks/04-installer.hook.chroot         # بخش نصب‌کننده
│   ├── package-lists/custom-os.list.chroot    # انتخاب بسته‌ها
│   ├── package-lists/custom-os-minimal.list.chroot
│   └── preseed.cfg                            # پاسخ‌های نصب خودکار
├── docs/
│   ├── BUILD.md
│   ├── ROADMAP.md
│   └── USAGE-FA.md                            # راهنمای فارسی
└── output/                                    # ISOهای ساخته‌شده (در git نیست)
```

## 🎛 سفارشی‌سازی

- **بسته‌ها:** `config/package-lists/*.list.chroot`
- **هویت:** `config/hooks/02-branding.hook.chroot`
- **پیش‌فرض‌های سیستم:** `config/hooks/01-system-config.hook.chroot`
- **نصب‌کننده:** `config/preseed.cfg`
- **بوت:** فلگ‌های `lb config` داخل `build.sh`

## 📝 نکته‌ها

- ساخت فقط روی دبیان انجام می‌شود؛ در ویندوز از WSL استفاده کن.
- خط‌پایان CRLF در هوک‌ها و لیست بسته‌ها خودکار اصلاح می‌شود.
- قبل از هر ساخت مجدد `lb clean --purge` اجرا می‌شود تا وضعیت کهنه نماند.

## 📄 مجوز

هنوز فایل مجوز ندارد — یکی اضافه کن (MIT یا Apache-2.0 انتخاب خوبی است).
