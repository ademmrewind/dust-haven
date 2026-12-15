# Görsel üretim hattı (Blender)

Bütün modeller Python betikleriyle Blender'da üretilir; elle model yok.
Ortak kamera, ışık, palet ve dış çizgi `blender/common.py` içindedir.

```
B="C:/Program Files/Blender Foundation/Blender 5.3/blender.exe"
"$B" -b --python art/blender/well_room.py
"$B" -b --python art/blender/survivor.py -- hanci        # ya da akinci
python art/tools/sheet.py art/renders/hanci art/renders/hanci_sheet.png
python art/tools/mockup.py                               # önizleme GIF'leri
```

Çıktılar `art/renders/` altına yazılır (git'e girmez, her zaman yeniden üretilebilir).
