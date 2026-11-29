# Markev OS

توزيعة لينكس مبنية على Debian 13، العربية فيها هي اللغة الأساسية، ومخصصة لإدارة المواقع والترويج.

**تطوير: حامد الدهاش**

## ما فيها
- واجهة XFCE خفيفة، مع شاشة إقلاع ورسائل بهوية Markev OS
- العربية لغة النظام (الكويت)، والتبديل بين العربية والإنجليزية بـ Alt+Shift، مع خطوط Noto وKacst وAmiri
- للتطوير: Claude Code وVS Code وGit وGitHub CLI وNode.js وPython وتدقيق نصوص عربي
- للتجربة: Firefox وChromium
- للتسويق والصور: GIMP وInkscape وImageMagick وFFmpeg وأدوات ضغط الصور (WebP وPNG وJPEG)
- برنامج تثبيت Calamares لتثبيت النظام على قرص

## التحميل
آخر نسخة في صفحة **Releases**: ملف `markev-os-arm64.iso`.

## التجربة على الجوال (Vectras VM)
1. أنشئ جهازاً جديداً واختر المعمارية **ARM64 (aarch64)**
2. الذاكرة 4096MB على الأقل، والمعالج 4 أنوية
3. اختر ملف `markev-os-arm64.iso` كقرص CD/ISO
4. شغّل الجهاز، وستظهر قائمة الإقلاع ثم شاشة Markev OS

بيانات الدخول في النسخة الحية: المستخدم `markev` وكلمة المرور `live`.

## البناء
كل دفعة (push) على فرع `main` تبني ملف ISO جديداً تلقائياً عبر GitHub Actions، باستخدام جهاز بناء ARM64 وأداة Debian live-build، وتنشره في صفحة Releases.
