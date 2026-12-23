# Facet.Ant reference

[← Facet README](../README.md) · [Facet.Blueprint reference](blueprint.md)

[Ant Design](https://ant.design) is the enterprise design system behind
antd, the React library. Facet.Ant follows antd 6.7. It draws every Qt Quick
control as Ant Design, adds 64 antd components that Qt does not have, and
derives its theme from seed tokens like antd's `ConfigProvider`. To add it to
a project, see
[Add Facet to your CMake project](../README.md#add-facet-to-your-cmake-project).

**On this page**

- [Theming from a seed](#theming-from-a-seed)
- [The `Ant` attached properties](#the-ant-attached-properties)
- [Ant icons](#ant-icons)
- [Ant controls and components](#ant-controls-and-components):
  [Qt Quick Controls drawn as Ant Design](#qt-quick-controls-drawn-as-ant-design) ·
  [components added by Facet](#ant-design-components-added-by-facet)
- [Ant design tokens](#ant-design-tokens)
- [Screenshots](#screenshots)

## Theming from a seed

Ant Design derives every color, size and radius from a few **seed tokens** and
an algorithm (default, dark, compact). Facet.Ant ports antd's derivation to C++,
so seeds work exactly as with antd's `ConfigProvider`:

```qml
ApplicationWindow {
    Ant.theme: Ant.Dark              // darkAlgorithm (Ant.Light, Ant.System = follow the OS)
    Ant.compact: true                // compactAlgorithm
    Ant.primaryColor: "#00b96b"      // theme.token.colorPrimary
    Ant.infoColor: "#00b96b"         // colorInfo: progress bars, links, "processing" tags
    Ant.borderRadius: 2
}
```

- **Seeds:** `primaryColor`, `infoColor`, `successColor`, `warningColor`,
  `errorColor`, `borderRadius`, `fontSize` and `controlHeight`, plus the
  `theme` and `compact` algorithms. Set them on any item; everything below it,
  including its menus, dialogs and tooltips, is re-themed, like a nested
  `ConfigProvider`.
- **Like antd,** progress bars, links and "processing" tags follow `infoColor`,
  not `primaryColor`; set both to recolor everything.
- **Without code:** `FACET_ANT_THEME=Light|Dark|System` and
  `FACET_ANT_PRIMARY_COLOR=#00b96b` change the defaults.
- **Exact match:** the C++ engine is tested against `theme.getDesignToken()` for
  11 seed sets, light, dark and compact. All 406 tokens match, colors within
  1/255 per channel.

The gallery's **Theme** page renders the same QML under three seeds:

![The gallery's Theme page: the same QML under three seeds](images/ant/theme-light.png)

## The `Ant` attached properties

| Property | Values | Propagates | antd equivalent |
|---|---|---|---|
| `Ant.theme` | `Ant.Light`, `Dark`, `System` | ✔ | `theme.algorithm` (default / dark) |
| `Ant.compact` | `bool` | ✔ | `theme.compactAlgorithm` |
| `Ant.primaryColor`, `infoColor`, `successColor`, `warningColor`, `errorColor` | color | ✔ | `theme.token.colorPrimary`, … |
| `Ant.borderRadius`, `fontSize`, `controlHeight` | int | ✔ | `theme.token.borderRadius`, … |
| `Ant.size` | `Small`, `Middle`, `Large` | ✔ | `size` / `componentSize` |
| `Ant.wave` | `bool` | ✔ | `wave={{ disabled }}` |
| `Ant.token` | read-only: all 406 tokens of the resolved seed | — | `theme.useToken()` |
| `Ant.dark` | read-only `bool` | — | — |
| `Ant.type` | `Default`, `Primary`, `Dashed`, `Text`, `Link` | ✘ | Button `type` |
| `Ant.danger`, `Ant.ghost`, `Ant.loading` | `bool` | ✘ | `danger`, `ghost`, `loading` |
| `Ant.shape` | `DefaultShape`, `Circle`, `Round` | ✘ | `shape` |
| `Ant.variant` | `Outlined`, `Filled`, `Borderless`, `Underlined`, `Solid` | ✘ | `variant` |
| `Ant.status` | `NoStatus`, `Success`, `Warning`, `Error`, `Validating` | ✘ | `status` / `validateStatus` |

```qml
Button { text: "Primary"; Ant.type: Ant.Primary }
Button { text: "Delete"; Ant.danger: true }
Button { icon.name: "SearchOutlined"; Ant.shape: Ant.Circle }
TextField { placeholderText: "Filled"; Ant.variant: Ant.Filled; Ant.status: Ant.Error }

RowLayout {
    Ant.size: Ant.Large                          // every control below is large
    Button { text: "Large" }
    TextField { placeholderText: "Large" }
}
```

The Qt idioms map onto antd: `highlighted: true` is the primary type,
`flat: true` the text type, and `visualFocus` draws antd's keyboard-only focus
outline. Clicking a button, checkbox, radio or switch plays antd's "wave".

## Ant icons

All **848 Ant Design icons** (outlined, filled and two-tone) are bundled as
fonts, named like the React components:

```qml
Button { icon.name: "DownloadOutlined"; text: "Download" }
Icon { name: "HeartFilled"; color: "#eb2f96"; size: 20 }
Icon { name: "CheckCircleTwoTone"; twoToneColor: "#52c41a" }   // second tone derived like antd
Icon { name: "LoadingOutlined"; spin: true }
```

`AntIcons.names`, `contains()`, `isTwoTone()` and `glyph()` let you browse the
set. The gallery's **Icons** page is a searchable list.

![The gallery's searchable Icons page, light theme](images/ant/icons-light.png)

## Ant controls and components

### Qt Quick Controls drawn as Ant Design

| Qt Quick Controls | Drawn as antd… |
|---|---|
| `Button`, `ToolButton`, `RoundButton` | Button (types, danger, ghost, shapes, sizes, loading, wave) |
| `DelayButton` | Button with a primary fill growing while held |
| `TextField`, `TextArea` | Input, TextArea (outlined/filled/borderless/underlined, status, sizes) |
| `SpinBox`, `DoubleSpinBox` | InputNumber (hover handlers) |
| `ComboBox` | Select, with its dropdown |
| `SearchField` | Input.Search |
| `CheckBox`, `RadioButton`, `Switch` | Checkbox (indeterminate), Radio, Switch (small, loading; `checkedText` / `uncheckedText` inside the track) |
| `CheckDelegate`, `RadioDelegate`, `SwitchDelegate`, `ItemDelegate`, `SwipeDelegate` | List / menu rows |
| `Slider`, `RangeSlider` | Slider (value tooltip while dragging; `marks`, `dots`, `included`) |
| `MonthGrid`, `DayOfWeekRow`, `WeekNumberColumn` | DatePicker's date panel |
| `Tumbler` | A TimePicker column |
| `ProgressBar` | Progress `line` (status, active shine) |
| `BusyIndicator` | Spin (the four dots) |
| `Menu`, `MenuItem`, `MenuSeparator`, `MenuBar`, `MenuBarItem` | Dropdown menu |
| `Popup` | Popover surface |
| `ToolTip` | Tooltip (with arrow) |
| `Dialog`, `DialogButtonBox` | Modal |
| `Drawer` | Drawer |
| `GroupBox` | Card with a title |
| `TabBar`, `TabButton` | Tabs (line; `card: true` for card tabs; `editable: true` and `closable` for editable cards) |
| `ToolBar`, `ToolSeparator` | A light Layout header, Divider |
| `ScrollBar`, `ScrollIndicator`, `ScrollView`, `SplitView` | Thin overlay scrollbars, Splitter |
| `TreeViewDelegate` | Tree (`checkable` with check conduction, `showLine`, `blockNode`, `directory`) |
| `TableViewDelegate`, `HorizontalHeaderView`, `VerticalHeaderView`, `SelectionRectangle` | Table, with primary selection handles |
| `Label`, `Pane`, `Frame`, `Page`, `ApplicationWindow` | Text, containers and layout background |
| `PageIndicator`, `Dial` | Carousel dots, a simple antd-colored dial |

### Ant Design components added by Facet

Names follow antd. A few differ because QML already uses the name or because
QML has no dotted type names; those are marked ¹.

| Facet component | antd | Example |
|---|---|---|
| `Icon` | `@ant-design/icons` | `Icon { name: "SettingOutlined" }` |
| `Input` | Input (affixes, addons, clear, count, password) | `Input { placeholderText: "Username"; prefixIcon: "UserOutlined"; allowClear: true }` |
| `Select` | Select (single, `multiple`, `tags`; search, clear, groups, maxTagCount) | `Select { mode: "multiple"; allowClear: true; options: ["Jack", "Lucy"]; value: ["Jack"] }` |
| `AutoComplete` | AutoComplete | `AutoComplete { options: ["Burns Bay Road", "Wall Street"]; onSelected: (value, option) => use(value) }` |
| `Cascader` | Cascader | `Cascader { options: [ { value: "zj", label: "Zhejiang", children: [ { value: "hz", label: "Hangzhou" } ] } ] }` |
| `ColorPicker` | ColorPicker | `ColorPicker { value: "#1677ff"; showText: true; allowClear: true }` |
| `DatePicker` | DatePicker (`picker`: date, week, month, quarter, year; `showTime`, presets) | `DatePicker { picker: "month"; onChanged: (date, text) => use(date) }` |
| `RangePicker` | DatePicker.RangePicker | `RangePicker { value: [start, end]; onChanged: (range, strings) => use(range) }` |
| `TimePicker` | TimePicker | `TimePicker { format: "HH:mm"; use12Hours: true }` |
| `CalendarView` ¹ | Calendar (full screen or card) | `CalendarView { fullscreen: false; onSelected: date => use(date) }` |
| `FormItem` ¹ | Form.Item | `FormItem { label: "Email"; required: true; Input { Layout.fillWidth: true } }` |
| `SpaceCompact` ¹ | Space.Compact | `SpaceCompact { Input {} Button { text: "Submit"; Ant.type: Ant.Primary } }` |
| `RadioGroup` ¹ | Radio.Group (incl. button style) | `RadioGroup { model: ["A", "B"]; optionType: "button" }` |
| `Segmented` | Segmented | `Segmented { model: ["Daily", "Weekly", "Monthly"] }` |
| `Rate` | Rate | `Rate { value: 3; allowHalf: true }` |
| `Spin` | Spin (nested) | `Spin { spinning: true; tip: "Loading…"; Table { … } }` |
| `ProgressCircle`, `ProgressSteps` ¹ | Progress `circle` / `dashboard`, `steps` | `ProgressCircle { percent: 75 }` |
| `Popover` | Popover | `Button { text: "Hover"; Popover { title: "Title"; Label { text: "Content" } } }` |
| `Popconfirm` | Popconfirm | `Button { text: "Delete"; Popconfirm { title: "Delete the task?"; onConfirmed: … } }` |
| `ModalConfirm` ¹ | Modal.confirm | `ModalConfirm { type: "confirm"; title: "Delete these items?" }` |
| `NavMenu` ¹ | Menu (inline, vertical, horizontal; light/dark) | `NavMenu { items: [ { key: "1", label: "Home", icon: "HomeOutlined" } ] }` |
| `Breadcrumb` | Breadcrumb | `Breadcrumb { items: ["Home", "Settings"] }` |
| `Pagination` | Pagination (size changer, quick jumper, total) | `Pagination { total: 500; current: 6; showSizeChanger: true; showQuickJumper: true }` |
| `Steps` | Steps | `Steps { current: 1; items: [ { title: "Done" }, { title: "Now" }, { title: "Next" } ] }` |
| `Title`, `Typography` ¹, `Paragraph`, `Link` | Typography.Title / Text / Paragraph / Link | `Typography { text: "Done"; type: Typography.Success }` |
| `Divider` | Divider | `Divider { Layout.fillWidth: true; text: "Section" }` |
| `Tag`, `CheckableTag` | Tag, Tag.CheckableTag | `Tag { text: "magenta"; color: "magenta" }` |
| `Badge`, `BadgeRibbon` | Badge, Badge.Ribbon | `Badge { count: 5; Avatar { icon: "UserOutlined" } }` |
| `Avatar`, `AvatarGroup` | Avatar, Avatar.Group | `Avatar { icon: "UserOutlined"; shape: "square" }` |
| `Card`, `CardMeta` | Card, Card.Meta | `Card { title: "Card"; extra: Link { text: "More" } Label { text: "Content" } }` |
| `Statistic` | Statistic | `Statistic { title: "Active Users"; value: 112893 }` |
| `Empty`, `Result` | Empty, Result | `Result { status: "success"; title: "Purchased!" }` |
| `Table` | Table (sorting, filters, pagination, row selection) | `Table { columns: [ { title: "Age", key: "age", sorter: true } ]; rows: people; pagination: ({ pageSize: 5 }) }` |
| `Descriptions`, `DescriptionsItem` | Descriptions | `Descriptions { bordered: true; DescriptionsItem { label: "Name"; text: "Zhou Maomao" } }` |
| `Timeline` | Timeline | `Timeline { items: [ { content: "Created" }, { content: "Shipped" } ] }` |
| `Collapse`, `CollapsePanel` | Collapse | `Collapse { CollapsePanel { title: "Panel"; Label { text: "…" } } }` |
| `List`, `ListItem`, `ListItemMeta` | List, List.Item, List.Item.Meta | `List { ListItem { ListItemMeta { title: "Ant Design" } } }` |
| `Skeleton` (+ `SkeletonAvatar`, `SkeletonButton`, `SkeletonInput`) | Skeleton | `Skeleton { active: true; avatar: true }` |
| `Alert` | Alert | `Alert { title: "Saved."; type: "success"; showIcon: true }` |
| `MessageHost` ¹ | `message` | `MessageHost { id: message; anchors.fill: parent }` then `message.success("Saved")` |
| `NotificationHost` ¹ | `notification` | `notification.open({ title: "Done", description: "…" })` |
| `FloatButton`, `FloatButtonGroup`, `BackTop` | FloatButton | `FloatButton { icon.name: "QuestionCircleOutlined" }` |
| `LayoutHeader`, `LayoutSider`, `LayoutContent`, `LayoutFooter` ¹ | Layout.Header / Sider / Content / Footer | `LayoutSider { collapsible: true; NavMenu { menuTheme: "dark"; … } }` |

¹ `Typography` is antd's `Typography.Text`, because QtQuick already has a
`Text` type. Qt's own `Menu` is the popup menu (antd's Dropdown), so antd's
navigation Menu is `NavMenu`. antd's `message` and `notification` APIs need a
host item in the window (`MessageHost`, `NotificationHost`). Dotted antd names
become one word (`Form.Item` → `FormItem`, `Space.Compact` → `SpaceCompact`).
Layout pieces are positioned with Qt's layouts. `CalendarView` is antd's
`Calendar`, because `QtQuick.Controls` already has a `Calendar` type.

`ComboBox` stays the Qt-model single select; `Select` takes antd's `options`
and adds the multiple and tags modes (search matches option values, as in antd;
`optionFilterProp: "label"` searches labels). Like antd, a `Table` pages its
rows, 10 per page, unless `pagination: false`. Date and time values are
JavaScript `Date`s and formats are Qt date formats, with `w`, `ww`, `wo`,
`gggg` and `q` added for weeks and quarters.

Each file in [`src/Facet/Ant`](../src/Facet/Ant) starts with a usage comment, and
the gallery shows every component in both themes.

## Ant design tokens

`Ant.token` is antd's `theme.useToken()`: every alias token of the resolved
seed, typed. Colors are `color`, sizes `int`/`real`, durations milliseconds,
easings `easing.bezierCurve` lists, and shadows lists of layers:

```qml
import Facet.Ant

Rectangle {
    color: Ant.token.colorPrimaryBg
    radius: Ant.token.borderRadiusLG
    border.color: Ant.token.colorPrimaryBorder
    Behavior on color { ColorAnimation { duration: Ant.token.motionDurationMid } }
    Label { color: Ant.token.colorTextSecondary; font.pixelSize: Ant.token.fontSizeSM }
}
```

- `Colors` has antd's 13 preset palettes (`Colors.blue[5]`, `Colors.goldDark[3]`)
  and `Colors.generate(color, dark)`, antd's 10-step palette generator.
- All component metrics come from antd 6.7.2's own style code and
  [`ant-spec.md`](ant-spec.md), computed by Chrome from
  server-rendered antd pages in both themes, including hover, pressed and
  focus states.

## Screenshots

<table>
<tr>
<td><img src="images/ant/buttons-light.png" alt="Ant buttons, light theme"></td>
<td><img src="images/ant/overlays-dark.png" alt="Ant overlays, dark theme"></td>
</tr>
<tr>
<td><img src="images/ant/inputs-light.png" alt="Ant inputs, light theme"></td>
<td><img src="images/ant/display-light.png" alt="Ant data display, light theme"></td>
</tr>
<tr>
<td><img src="images/ant/selection-dark.png" alt="Ant selection controls, dark theme"></td>
<td><img src="images/ant/feedback-light.png" alt="Ant feedback components, light theme"></td>
</tr>
<tr>
<td><img src="images/ant/select-light.png" alt="Ant Select, Cascader and AutoComplete, light theme"></td>
<td><img src="images/ant/color-dark.png" alt="Ant ColorPicker, dark theme"></td>
</tr>
<tr>
<td><img src="images/ant/data-light.png" alt="Ant Table with sorting and pagination, light theme"></td>
<td><img src="images/ant/navigation-dark.png" alt="Ant navigation, dark theme"></td>
</tr>
</table>

[← Facet README](../README.md) · [Facet.Blueprint reference](blueprint.md)
