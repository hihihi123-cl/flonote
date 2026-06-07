# FloNote 图标资源说明

## 📱 应用图标（Launcher Icon）

将你的图标文件放到此目录：

```
assets/icon/app_icon.png          ← 主图标 (推荐 1024x1024 PNG)
assets/icon/app_icon_foreground.png ← Android 自适应图标前景 (1024x1024 PNG，透明背景)
```

### 应用图标要求：
- **尺寸**: 1024x1024 像素
- **格式**: PNG
- **圆角**: 系统自动裁剪，图标内容请保持在中心区域
- **Android 自适应图标**: 背景色在 `pubspec.yaml` 中配置 (`adaptive_icon_background`)

### 生成应用图标后运行：
```bash
dart run flutter_launcher_icons
```

---

## 🎨 应用内图标

应用内的 Logo 组件 (`FloNoteLogo`) 会自动使用 `assets/icon/app_icon.png`。

如果图片不存在，会显示一个默认的蓝色图标占位符。

---

## 📁 其他图片

放到 `assets/images/` 目录即可在代码中使用：

```dart
Image.asset('assets/images/your_image.png')
```

---

## 建议的图标设计

FloNote 是日志工作台应用，图标建议包含以下元素：
- 📓 笔记本/书页
- ✒️ 笔/钢笔
- ☁️ 浮云（象征"浮生"）
- 配色：商务蓝 (#3B5998) + 琥珀色 (#D97706) 点缀
