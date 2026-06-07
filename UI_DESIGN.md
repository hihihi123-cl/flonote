# FloNote UI 设计规范文档

## 一、设计理念

FloNote 是一款面向商务人士的日志工作台应用，设计理念为：

- **克制专业**：视觉元素精简，避免花哨装饰
- **商务稳重**：以深蓝为主色调，传达专业可靠感
- **古韵雅致**：中文用词融入古典韵味，如「落笔」「墨迹」「且罢」
- **高效操作**：减少层级，常用功能一步触达

---

## 二、色彩体系

### 2.1 主色调

| 名称 | 色值 | 用途 |
|------|------|------|
| 主色 Primary | `#3B5998` | 按钮、选中态、强调元素 |
| 主色浅 Primary Light | `#5B7DB1` | 深色主题主色 |
| 主色深 Primary Dark | `#2D4373` | 按压态 |

### 2.2 辅助色

| 名称 | 色值 | 用途 |
|------|------|------|
| 辅助色 Secondary | `#5B7DB1` | 搜索高亮、次要操作 |
| 强调色 Accent | `#D97706` | 琥珀色，置顶标记、自定义标签入口 |
| 成功色 Success | `#059669` | 导出成功、统计卡片 |
| 警告色 Warning | `#D97706` | 警告提示 |
| 错误色 Error | `#DC2626` | 删除操作、数据熔毁 |

### 2.3 心情色

| 等级 | 色值 | 含义 |
|------|------|------|
| 1 级 | `#DC2626` | 愁云惨淡 |
| 2 级 | `#EA580C` | 心事重重 |
| 3 级 | `#D97706` | 波澜不惊 |
| 4 级 | `#059669` | 怡然自得 |
| 5 级 | `#3B5998` | 心花怒放 |

### 2.4 标签色

10 个预设标签颜色循环使用：

```
#3B5998  #5B7DB1  #6366F1  #8B5CF6  #D97706
#059669  #0EA5E9  #64748B  #94A3B8  #475569
```

### 2.5 浅色主题色板

| 用途 | 色值 |
|------|------|
| 背景 Background | `#F7F8FA` |
| 表面 Surface | `#FFFFFF` |
| 表面容器 SurfaceContainerHighest | `#F0F2F5` |
| 文字 OnSurface | `#1A1D21` |
| 次要文字 OnSurfaceVariant | `#6B7280` |
| 边框 Outline | `#E5E7EB` |

### 2.6 深色主题色板

| 用途 | 色值 |
|------|------|
| 背景 Background | `#0F1419` |
| 表面 Surface | `#1A2332` |
| 表面容器 SurfaceContainerHighest | `#243044` |
| 文字 OnSurface | `#E5E7EB` |
| 次要文字 OnSurfaceVariant | `#9CA3AF` |
| 边框 Outline | `#374151` |

### 2.7 黑金主题色板

| 用途 | 色值 |
|------|------|
| 背景 Background | `#0A0A0A` |
| 表面 Surface | `#1A1A1A` |
| 主色 Gold | `#D4AF37` |
| 主色浅 Gold Light | `#E6C54A` |
| 强调 Gold Accent | `#FFD700` |

---

## 三、字体规范

### 3.1 字号体系

| 层级 | 字号 | 字重 | 用途 |
|------|------|------|------|
| H1 | 20px | w700 | 对话框标题、页面标题 |
| H2 | 17px | w700 | 区域标题、AppBar 标题 |
| H3 | 15px | w600 | 列表项标题 |
| Body | 14-15px | w400 | 正文内容 |
| Caption | 12-13px | w500 | 辅助说明、记录数 |
| Small | 10-11px | w500 | 标签、徽章、时间戳 |
| Tiny | 9px | w500 | 极小文字、星期缩写 |

### 3.2 字重使用

| 字重 | 使用场景 |
|------|----------|
| w800 | 统计数字、Logo 文字 |
| w700 | 标题、选中态文字、按钮文字 |
| w600 | 副标题、标签文字 |
| w500 | 正文、辅助文字 |
| w400 | 长文本内容 |

### 3.3 行高

- 正文内容：`height: 1.6`
- 标题文字：默认行高
- 按钮文字：默认行高

---

## 四、间距系统

### 4.1 基础间距

| 名称 | 值 | 用途 |
|------|-----|------|
| xs | 4px | 图标与文字间距 |
| sm | 6-8px | 紧凑元素间距 |
| md | 10-12px | 普通元素间距 |
| lg | 14-16px | 卡片内边距 |
| xl | 20px | 对话框内边距 |
| xxl | 24-32px | 大区块间距 |

### 4.2 圆角规范

| 名称 | 值 | 用途 |
|------|-----|------|
| 小圆角 | 6-8px | 标签、徽章、小按钮 |
| 中圆角 | 10-12px | 输入框、卡片、按钮 |
| 大圆角 | 16px | 对话框、底部弹窗 |
| 超大圆角 | 20px | 模态框 |

---

## 五、阴影规范

| 名称 | 参数 | 用途 |
|------|------|------|
| 软阴影 softShadow | `blur: 12, offset: (0,2), opacity: 0.04` | 卡片、列表项 |
| 中阴影 mediumShadow | `blur: 16, offset: (0,4), opacity: 0.06` | 悬浮面板 |
| 主色阴影 primaryShadow | `blur: 16, offset: (0,4), color: #3B5998, opacity: 0.15` | 主按钮 |

---

## 六、图标规范

### 6.1 图标风格

统一使用 **Material Symbols Rounded** 风格图标，圆润柔和。

### 6.2 核心图标映射

| 功能 | 图标名称 | 尺寸 |
|------|----------|------|
| 应用 Logo | 自定义图片 `assets/icon/app_icon.png` | 32/56px |
| 写记录 | `edit_outlined` | 20px |
| 搜索 | `manage_search_rounded` | 22px |
| 统计 | `bar_chart_rounded` | 22px |
| 集册管理 | `folder_open_rounded` | 22px |
| 设置 | `settings_outlined` | 22px |
| 关闭 | `close_rounded` | 16-18px |
| 返回 | `arrow_back_ios_new_rounded` | 20px |
| 展开 | `unfold_more_rounded` | 14-18px |
| 收起 | `keyboard_arrow_up_rounded` | 14-18px |
| 更多 | `more_horiz_rounded` | 18px |
| 添加 | `add_rounded` | 18px |
| 编辑 | `edit_outlined` | 14-18px |
| 删除 | `delete_outline_rounded` | 14-18px |
| 置顶 | `bookmark_rounded` | 12-14px |
| 文件夹 | `folder_rounded` | 16-20px |
| 导出 | `upload_outlined` | 22px |
| 导入 | `download_outlined` | 22px |
| 数据熔毁 | `delete_forever_outlined` | 22px |
| 隐私 | `privacy_tip_outlined` | 22px |
| 拖拽 | `drag_handle_rounded` | 15px |

### 6.3 心情图标

| 等级 | 图标 |
|------|------|
| 1 级 | `sentiment_very_dissatisfied_rounded` |
| 2 级 | `sentiment_dissatisfied_rounded` |
| 3 级 | `sentiment_neutral_rounded` |
| 4 级 | `sentiment_satisfied_rounded` |
| 5 级 | `sentiment_very_satisfied_rounded` |

---

## 七、布局规范

### 7.1 整体布局结构

```
┌─────────────────────────────────────┐
│ AppBar (标题 + 操作按钮)              │
│ ┌─ 集册选择栏 (横向滚动) ──────────┐ │
│ └──────────────────────────────────┘ │
├──────┬──────────────────────────────┤
│ 左侧 │                              │
│ 日期 │      记录列表                 │
│ 筛选 │      (主内容区)               │
│ 面板 │                              │
│ 96px │                              │
│      │                              │
│      │                              │
│      │                    ┌────────┐│
│      │                    │ FAB    ││
│      │                    │ 落笔   ││
│      │                    └────────┘│
└──────┴──────────────────────────────┘
```

### 7.2 左侧日期筛选面板

- 宽度：96px（展开）/ 0px（收起）
- 动画：250ms easeInOut
- 顶部：模式切换按钮（实时/日历）
- 中间：日期列表或日历滚轮
- 上下边缘：羽化渐隐效果
- 收起时：顶部集册栏左侧显示展开按钮

### 7.3 记录卡片布局

```
┌──────────────────────────────────────┐
│ [心情标签] [置顶]     14:30  [···]   │
│                                      │
│ 记录内容文字，最多显示 10 行...        │
│                                      │
│ [#标签1] [#标签2] [#标签3]            │
└──────────────────────────────────────┘
```

- 外边距：`margin: EdgeInsets.fromLTRB(14, 12, 10, 14)`
- 卡片圆角：12px
- 心情标签：`8×4` padding，圆角 7px
- 置顶图标：仅图标无文字，`7×4` padding
- 时间 + 菜单：始终右对齐
- 标签：`10×4` padding，圆角 6px，间距 6px

### 7.4 集册选择栏

```
┌──[←]──[ 集册1 (3) ] [ 集册2 (5) ] ... [+] [↕]──┐
```

- 高度：50px
- 左侧：展开/收起时间轴按钮
- 中间：横向滚动 ChoiceChip
- 右侧：添加按钮 + 展开按钮
- Chip 显示：名称 + 记录数徽章

---

## 八、组件规范

### 8.1 按钮

#### 主按钮
- 背景色：`#3B5998`
- 文字：白色，w600，14-15px
- 内边距：`12×14` (vertical × horizontal)
- 圆角：10px

#### 文字按钮
- 文字色：`#6B7280`
- 内边距：`12×16`
- 圆角：10px

#### 图标按钮
- 尺寸：IconButton 标准尺寸
- 背景：`surfaceContainerHighest`
- 圆角：8px

### 8.2 输入框

- 填充色：`surfaceContainerHighest`
- 边框：无（填充式）
- 聚焦边框：主色 2px
- 圆角：10px
- 内边距：`16×16`
- 提示文字色：`#9CA3AF`，16px

### 8.3 对话框

- 圆角：16px
- 背景色：`surface`
- 阴影：无（使用屏障遮罩）
- 标题：纯 Text，无 Row 图标装饰（防溢出）
- 操作按钮：右下角

### 8.4 底部弹窗

- 顶部圆角：16px
- 顶部拖拽条：36×4px，`outline` 色 0.2 透明度
- 自适应键盘：`viewInsets.bottom`
- 内容可滚动

### 8.5 标签

#### 已选标签
- 背景：对应颜色 0.12 透明度
- 边框：对应颜色 0.3 透明度，1px
- 文字：对应颜色，w700，12-13px
- 圆角：7-8px
- 内边距：`12×7` (horizontal × vertical)

#### 未选标签
- 背景：`surfaceContainerHighest`
- 文字：`onSurfaceVariant`，w500
- 圆角：7-8px

### 8.6 心情选择器

#### 紧凑栏（一行）
- 高度：28-32px
- 横向滚动显示已选心情
- 展开按钮在末尾

#### 展开面板
- 背景：`surface`
- 圆角：10px
- 边框：`outline` 0.1 透明度
- 阴影：黑色 0.06 透明度，blur 12
- 内边距：12px
- 最大高度：120px（标签）/ 无限制（心情）

### 8.7 统计卡片

- 布局：2×2 网格，Row + Expanded
- 背景：主色 0.08 透明度
- 圆角：10px
- 内容：图标(15px) + 数值(w800, 20px) + 标题(9px)
- 大数字自动缩放（FittedBox）

### 8.8 周活动柱状图

- 圆角：10px
- 背景：`surfaceContainerHighest`
- 柱子：宽度自适应，最大高度 50px
- 今日柱子：主色填充
- 其他柱子：主色 0.2 透明度
- 数值标签：9px，柱子上方

---

## 九、交互规范

### 9.1 触觉反馈

| 场景 | 反馈类型 |
|------|----------|
| 切换集册 | `HapticFeedback.lightImpact()` |
| 选择日期 | `HapticFeedback.lightImpact()` |
| 切换标签 | `HapticFeedback.lightImpact()` |
| 选择心情 | `HapticFeedback.lightImpact()` |
| 拖拽排序 | `HapticFeedback.mediumImpact()` |
| 提交记录 | `HapticFeedback.mediumImpact()` |
| 输入感叹号 | `HapticFeedback.heavyImpact()` |
| 快速输入 | `HapticFeedback.heavyImpact()` |

### 9.2 动画规范

| 场景 | 时长 | 曲线 |
|------|------|------|
| 对话框弹出 | 200ms | easeInOut |
| 底部弹窗 | 系统默认 | 系统默认 |
| 时间轴展开/收起 | 250ms | easeInOut |
| 标签选中 | 200ms | 默认 |
| 模式切换 | 200ms | 默认 |

### 9.3 滚动行为

- 记录列表：标准滚动物理
- 集册选择栏：横向滚动
- 标签选择：横向滚动（紧凑）/ 纵向滚动（展开，maxHeight 120px）
- 日历日期：ListWheelScrollView 循环滚轮
- 日期面板：上下羽化渐隐

### 9.4 长文本处理

| 场景 | 处理方式 |
|------|----------|
| AppBar 标题 | AutoScrollText 自动横向滚动 |
| 记录内容 | 最多 10 行，溢出省略 |
| 集册名称（列表） | 单行横向滚动 |
| 集册名称（选择栏） | ChoiceChip 自适应 |
| 统计数字 | FittedBox 自动缩放 |

---

## 十、响应式规范

### 10.1 断点

| 类型 | 宽度 | 布局 |
|------|------|------|
| 移动端 | < 600px | 单列，底部弹窗输入 |
| 平板 | 600-1200px | 单列，对话框居中 |
| 桌面 | > 1200px | 单列，对话框限宽 |

### 10.2 对话框限宽

- 最大宽度：屏幕宽度 × 0.92-0.95
- 最大高度：屏幕高度 × 0.70-0.85

### 10.3 键盘适配

- 底部弹窗：`MediaQuery.viewInsets.bottom` 自适应
- 输入区域：可滚动，不挤压按钮
- 桌面端：`Ctrl/Cmd + Enter` 快捷提交

---

## 十一、国际化

### 11.1 支持语言

- 中文（zh）：默认
- 英文（en）
- 俄文（ru）

### 11.2 古韵中文用词对照

| 功能 | 古韵中文 | 英文 |
|------|----------|------|
| 应用名 | 浮生杂笺 | FloNote |
| 写记录 | 落笔 | Write |
| 取消 | 且罢 | Cancel |
| 保存 | 存录 | Save |
| 记录 | 墨迹 | Entry |
| 心情 | 此刻心境 | Current Mood |
| 搜索提示 | 搜寻往昔墨迹... | Search your memories... |
| 写作提示 | 落笔此刻思绪... | Write your thoughts... |
| 空状态 | 暂无墨迹 | No entries yet |
| 统计 | 本周笔耕 | Weekly Activity |
| 隐私 | 浮生清欢 · 隐私守护 | Privacy Protection |
| 浅色主题 | 素雅浅色 | Light |
| 深色主题 | 墨色深沉 | Dark |
| 黑金主题 | 黑金尊贵 | Black & Gold |

---

## 十二、资源文件

### 12.1 图标资源

| 文件 | 用途 | 尺寸 |
|------|------|------|
| `assets/icon/app_icon.png` | 应用图标 + 应用内 Logo | 1024×1024 PNG |
| `assets/icon/app_icon_foreground.png` | Android 自适应图标前景 | 1024×1024 PNG（透明背景） |

### 12.2 Logo 使用位置

| 位置 | 尺寸 |
|------|------|
| AppBar 左侧 | 32px |
| 隐私遮罩 | 56px |
| 设置-关于 | 36px |

### 12.3 主题适配

| 主题 | Logo 效果 |
|------|-----------|
| 浅色 | 原图显示 |
| 深色 | 整体变白（`BlendMode.srcIn`） |
| 黑金 | 整体变金色（`BlendMode.srcIn`） |

---

## 十三、组件文件清单

```
lib/screens/
├── home_screen.dart           # 主页（时间轴 + 列表 + 隐私遮罩）
├── entry_editor_page.dart     # 全屏编辑器
├── entry_detail_page.dart     # 记录详情
└── settings_screen.dart       # 设置（主题/语言/备份/熔毁）

lib/widgets/
├── entries_list_widget.dart   # 记录列表卡片
├── timeline_widget.dart       # 左侧日期筛选
├── search_dialog.dart
├── statistics_dialog.dart
├── book_management_dialog.dart
├── mood_tag_selector.dart     # 心情/标签/颜文字（编辑器内）
├── mood_icon.dart
├── compact_tag_row.dart
├── auto_scroll_text.dart
├── labeled_icon_button.dart
├── flo_note_logo.dart
├── styled_text_controller.dart
└── editor/                    # 编辑器子组件
    ├── editor_content_area.dart
    ├── editor_format_toolbar.dart
    ├── editor_meta_bar.dart   # EditorTitleControls
    ├── editor_tag_panel.dart
    ├── editor_emoji_panel.dart
    └── ...
```
