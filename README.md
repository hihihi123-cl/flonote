# 浮生杂笺 FloNote

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

纯本地、加密存储的日志工作台。数据不上传云端，支持集册管理、富文本编辑、心情标签、全文搜索与加密备份。

仓库地址：[github.com/hihihi123-cl/flonote](https://github.com/hihihi123-cl/flonote)

详细用法见 [USAGE.md](USAGE.md)，UI 规范见 [UI_DESIGN.md](UI_DESIGN.md)。

## 核心特性

- **加密存储**：Hive + AES-256-GCM，密钥由 `flutter_secure_storage` 管理
- **隐私防护**：切后台显示遮罩，支持 Face ID / 指纹解锁（设备不支持时自动放行）
- **集册与记录**：多集册、置顶、按日期筛选、详情页与全屏编辑器
- **富文本编辑**：字体/字号/颜色、段落样式、图片与录音、待办、标签与心情
- **搜索与统计**：全文搜索（含历史）、关键词高亮、周活跃度等统计
- **备份与熔毁**：ZIP 加密导出（JSON + HMAC 签名）、设置页一键数据熔毁
- **主题与语言**：浅色 / 深色 / 黑金；中文 / 英文 / 俄文

## 技术栈

| 类别 | 选型 |
|------|------|
| 框架 | Flutter |
| 状态管理 | Provider |
| 本地数据库 | hive_flutter（AES 加密） |
| 安全 | flutter_secure_storage、local_auth、crypto |
| 媒体 | image_picker、record、audioplayers、file_picker |
| 其他 | archive、path_provider、shared_preferences、intl |

## 项目结构

```
lib/
├── main.dart
├── l10n/
│   ├── app_localizations.dart
│   ├── strings_zh.dart
│   ├── strings_en.dart
│   └── strings_ru.dart
├── models/
│   ├── journal_book.dart
│   ├── journal_entry.dart
│   ├── media_attachment.dart
│   ├── editor_media_item.dart
│   ├── copied_text_format.dart
│   ├── inline_text_style.dart
│   └── paragraph_line_style.dart
├── providers/
│   ├── journal_provider.dart
│   ├── locale_provider.dart
│   └── theme_provider.dart
├── screens/
│   ├── home_screen.dart
│   ├── settings_screen.dart
│   ├── entry_editor_page.dart
│   └── entry_detail_page.dart
├── services/
│   ├── hive_database_service.dart
│   ├── secure_storage_service.dart
│   ├── export_crypto_service.dart
│   ├── backup_media_service.dart
│   ├── screen_secure_service.dart
│   └── search_history_service.dart
├── utils/
│   ├── theme.dart
│   ├── app_fonts.dart
│   ├── color_utils.dart
│   ├── date_key.dart
│   ├── content_preview_utils.dart
│   ├── editor_content_utils.dart
│   ├── inline_style_codec.dart
│   ├── paragraph_style_codec.dart
│   ├── paragraph_content_renderer.dart
│   ├── rich_text_parser.dart
│   ├── mood_style.dart
│   └── importance_style.dart
└── widgets/
    ├── entries_list_widget.dart
    ├── timeline_widget.dart
    ├── search_dialog.dart
    ├── statistics_dialog.dart
    ├── book_management_dialog.dart
    ├── mood_tag_selector.dart
    ├── mood_icon.dart
    ├── compact_tag_row.dart
    ├── auto_scroll_text.dart
    ├── labeled_icon_button.dart
    ├── flo_note_logo.dart
    ├── importance_badge.dart
    ├── styled_text_controller.dart
    └── editor/
        ├── editor_content_area.dart
        ├── editor_format_toolbar.dart
        ├── editor_format_brush_banner.dart
        ├── editor_meta_bar.dart      # EditorTitleControls
        ├── editor_tag_panel.dart
        ├── editor_emoji_panel.dart
        ├── editor_media_section.dart
        ├── editor_recording_banner.dart
        ├── editor_selection_hint.dart
        ├── inline_media_embeds.dart
        └── keyboard_bottom_inset.dart
```

## 运行

```bash
flutter pub get
flutter run
```

Windows / macOS / Linux 也可分别运行根目录下的 `run.bat` / `run.sh`。

```bash
flutter test
flutter analyze
flutter build apk    # Android
```

## 默认配置

- 首个集册默认名称：**墨染流年**（可在初始化时通过本地化覆盖）
- 默认语言：中文

## 许可证

MIT License — 见 [LICENSE](LICENSE)
