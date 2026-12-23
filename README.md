<h1 align="center">Facet</h1>

<p align="center">
  <b>Your Qt Quick app, in the web's best design systems.</b><br>
  One line of C++ redraws every Qt Quick control as
  <a href="https://blueprintjs.com">Blueprint</a> or <a href="https://ant.design">Ant Design</a>:
  matched to the original, themeable, and with the components Qt never had.
</p>

<p align="center">
  <img alt="Qt 6.12+" src="https://img.shields.io/badge/Qt-6.12%2B-41cd52?logo=qt&logoColor=white">
  <img alt="C++17" src="https://img.shields.io/badge/C%2B%2B-17-00599c?logo=cplusplus&logoColor=white">
  <img alt="CMake 3.22+" src="https://img.shields.io/badge/CMake-3.22%2B-064f8c?logo=cmake&logoColor=white">
  <a href="LICENSE"><img alt="License: Apache-2.0" src="https://img.shields.io/badge/license-Apache--2.0-blue"></a>
</p>

| Blueprint | Ant Design |
|---|---|
| ![Blueprint buttons, light theme](docs/images/blueprint/buttons-light.png) | ![Ant Design themed from three seeds](docs/images/ant/theme-light.png) |
| ![Blueprint Select and MultiSelect, dark theme](docs/images/blueprint/select-dark.png) | ![Ant Design date and time pickers, dark theme](docs/images/ant/dates-dark.png) |

```cpp
QQuickStyle::setStyle("Facet.Ant");   // or "Facet.Blueprint": that is the whole migration
```

| Module | Design system | Controls styled | Extra components |
|---|---|---|---|
| [`Facet.Blueprint`](#facetblueprint) | [Blueprint](https://blueprintjs.com) 6 by Palantir | 60 | 50 |
| [`Facet.Ant`](#facetant) | [Ant Design](https://ant.design) 6 (antd 6.7) | 59 | 64 |

## Why Facet

- **No rewrite.** Facet is a Qt Quick Controls style. The `Button`, `TextField`,
  `ComboBox`, `Menu`, `Dialog`, `TreeView` and `TableView` you already use are
  redrawn by the design system, and your QML stays as it is.
- **Looks like the real thing.** Each control was measured from the library's
  own CSS in a browser, with hover, pressed and focus states, and compared
  with renders of the original.
- **More than a skin.** On top of the 119 styled controls come 114 components
  Qt Quick does not have: date and time pickers, selects with tags and search,
  cascaders, a color picker, a command palette, tables that sort, filter and
  page, checkable trees, toasts, drawers, steps, popconfirms and more.
- **Theming that scales.** Light, dark or the system's scheme, per window or
  per subtree. Facet.Ant derives its whole palette from a few seed colors as
  antd 6 does, with a C++ port of antd's algorithm that is tested against antd.
- **1,554 icons included.** Blueprint's and Ant Design's complete icon sets
  ship as fonts: `icon.name: "SaveOutlined"` just works.
- **Built like Qt's own styles.** It has the architecture of Qt's Material and
  Universal styles: `QtQuick.Templates` controls in a `qt_add_qml_module`, and
  a C++ attached type that propagates like `Material.theme`. The QML is
  compiled ahead of time, qmllint reports zero warnings, and QuickTest suites
  cover the components.
- **Free for any app.** Apache-2.0, for open-source and commercial apps alike.

Facet targets **Qt 6.12 LTS and newer**, CMake and C++17. Every visual control
in Qt Quick Controls 6.12 is styled (`SwipeView` has nothing to draw, and
Facet.Ant keeps Basic's `StackView` transitions since antd has none).

## Try it in a minute

```sh
git clone https://github.com/matxu-pista-sio/Facet.git && cd Facet
cmake --preset default -DCMAKE_PREFIX_PATH=$HOME/Qt/6.12.1/gcc_64
cmake --build build/default
./build/default/examples/gallery/facet-gallery --design ant     # or --design blueprint
```

The gallery has a page per area, a dark-theme switch and a button that swaps
the design system. Have a QML file already? Restyle it without writing any C++:

```sh
QML_IMPORT_PATH=build/default/qml QT_QUICK_CONTROLS_STYLE=Facet.Ant \
    $HOME/Qt/6.12.1/gcc_64/bin/qml your-file.qml
```

---

## Contents

- [Why Facet](#why-facet) · [Try it in a minute](#try-it-in-a-minute)
- [Quick start](#quick-start)
- [Adding Facet to your project](#adding-facet-to-your-project)
- [Two ways to use a style](#two-ways-to-use-a-style)
- [Facet.Blueprint](#facetblueprint): [properties](#the-blueprint-attached-properties) ·
  [themes](#blueprint-themes) · [icons](#blueprint-icons) ·
  [controls and components](#blueprint-controls-and-components) · [tokens](#blueprint-design-tokens)
- [Facet.Ant](#facetant): [theming from a seed](#theming-from-a-seed) ·
  [properties](#the-ant-attached-properties) · [icons](#ant-icons) ·
  [controls and components](#ant-controls-and-components) · [tokens](#ant-design-tokens)
- [What Facet leaves out, on purpose](#what-facet-leaves-out-on-purpose)
- [Gallery and screenshots](#gallery-and-screenshots)
- [How it is built (and why)](#how-it-is-built-and-why)
- [License](#license)

## Quick start

Pick a design system once, in `main.cpp`, before any QML is loaded:

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQuickStyle::setStyle("Facet.Ant");        // or "Facet.Blueprint"
    QQmlApplicationEngine engine;
    engine.loadFromModule("Hello", "Main");
    return app.exec();
}
```

Then write ordinary Qt Quick code. The design system's attached properties add
what Qt has no words for:

```qml
// Blueprint                                    // Ant Design
import QtQuick                                  import QtQuick
import QtQuick.Controls                         import QtQuick.Controls
import Facet.Blueprint                          import Facet.Ant

ApplicationWindow {                             ApplicationWindow {
    visible: true                                   visible: true
    Blueprint.theme: Blueprint.System               Ant.theme: Ant.System
                                                    Ant.primaryColor: "#00b96b"
    Row {                                           Row {
        TextField { placeholderText: "Name" }          TextField { placeholderText: "Name" }
        Button {                                        Button {
            text: "Save"                                    text: "Save"
            icon.name: "floppy-disk"                        icon.name: "SaveOutlined"
            Blueprint.intent: Blueprint.Primary             Ant.type: Ant.Primary
        }                                               }
    }                                               }
}                                               }
```

```cmake
target_link_libraries(myapp PRIVATE Qt6::Quick Qt6::QuickControls2 Facet::Ant)   # or Facet::Blueprint
```

Existing `QtQuick.Controls` code needs no changes: every `Button`, `TextField`,
`Menu`, `Dialog`, `TreeView` delegate and so on is drawn by the chosen design
system. Complete apps: [`examples/hello`](examples/hello) (Blueprint) and
[`examples/hello-ant`](examples/hello-ant) (Ant Design).

## Adding Facet to your project

**As a subdirectory or with FetchContent** (simplest):

```cmake
include(FetchContent)
FetchContent_Declare(Facet
    GIT_REPOSITORY https://github.com/matxu-pista-sio/Facet.git
    GIT_TAG        main)
FetchContent_MakeAvailable(Facet)      # or: add_subdirectory(third_party/facet)

target_link_libraries(myapp PRIVATE Facet::Ant)   # and/or Facet::Blueprint
```

When Facet is a subproject, it does not build its gallery, examples or tests and
does not add install rules.

**Installed, with `find_package`:**

```sh
cmake --preset release -DCMAKE_PREFIX_PATH=/path/to/Qt/6.12.1/gcc_64
cmake --build build/release
cmake --install build/release --prefix /opt/facet
```

```cmake
find_package(Facet REQUIRED)                 # CMAKE_PREFIX_PATH includes /opt/facet
target_link_libraries(myapp PRIVATE Facet::Ant)
```

Linking `Facet::Blueprint` or `Facet::Ant` is enough, because the QML files are
compiled into the libraries. Apps that cannot link them (Python, or plain `qml`
tooling) can add `/opt/facet/qml` to the QML import path instead
(`QML_IMPORT_PATH`, `QQmlEngine::addImportPath`), and the engine loads the
plugins. For static Qt builds, link `Facet::BlueprintPlugin` / `Facet::AntPlugin`
and import the module in a QML file, so `qmlimportscanner` finds it.

## Two ways to use a style

### 1. As the application style (recommended)

Choose the style once, and all of `QtQuick.Controls` uses it. Use any **one** of
these:

| How | Example |
|---|---|
| C++, before the engine loads QML | `QQuickStyle::setStyle("Facet.Ant");` |
| `qtquickcontrols2.conf` in the app's resources | `[Controls]`<br>`Style=Facet.Ant` |
| Environment variable | `QT_QUICK_CONTROLS_STYLE=Facet.Ant ./myapp` |
| Command-line argument | `./myapp -style Facet.Ant` |

Write normal Qt Quick code with `import QtQuick.Controls`, and add
`import Facet.Ant` (or `Facet.Blueprint`) wherever you use its attached
properties, tokens or extra components. Controls a module does not style fall
back to Qt's Basic style, colored by the design system's palette.

### 2. By importing the module directly

```qml
import QtQuick
import Facet.Ant           // instead of QtQuick.Controls

ApplicationWindow { Button { text: "OK" } }
```

Each module re-exports the full Controls API, so no `setStyle()` call is needed.
The QML compiler (qmlsc) then knows the exact types and can compile more
bindings to C++, and `qmllint`/`qmlls` see the Facet-only properties such as
`TabBar.card` or `Dialog.closable`.

A style is fixed for the life of a process: use one design system per
application.

---

## Facet.Blueprint

[Blueprint](https://blueprintjs.com) is Palantir's dense, desktop-oriented
toolkit for complex data-heavy apps.

<table>
<tr>
<td><img src="docs/images/blueprint/overlays-light.png" alt="Overlays, light theme"></td>
<td><img src="docs/images/blueprint/components-light.png" alt="Components, light theme"></td>
</tr>
<tr>
<td><img src="docs/images/blueprint/selection-light.png" alt="Selection controls, light theme"></td>
<td><img src="docs/images/blueprint/data-dark.png" alt="Data views, dark theme"></td>
</tr>
<tr>
<td><img src="docs/images/blueprint/dates-light.png" alt="Date and time pickers, light theme"></td>
<td><img src="docs/images/blueprint/inputs-dark.png" alt="Inputs, dark theme"></td>
</tr>
</table>

### The `Blueprint` attached properties

Every item can carry Blueprint's props as attached properties. They work on
the standard controls and on Facet's own components:

| Property | Values | Propagates to children | Blueprint equivalent |
|---|---|---|---|
| `Blueprint.theme` | `Blueprint.Light`, `Dark`, `System` | ✔ (items, popups, windows) | `.bp6-dark` / `Classes.DARK` |
| `Blueprint.dark` | read-only `bool`: the resolved theme | — | — |
| `Blueprint.intent` | `NoIntent`, `Primary`, `Success`, `Warning`, `Danger` | ✘ | `intent` |
| `Blueprint.variant` | `Solid`, `Minimal`, `Outlined` | ✔ | `variant` (`minimal`, `outlined`) |
| `Blueprint.size` | `Small`, `Medium`, `Large` | ✔ | `size` (`small`, `large`) |
| `Blueprint.rightIcon` | icon name | ✘ | `rightIcon` |
| `Blueprint.loading` | `bool` | ✘ | `loading` |
| `Blueprint.alignText` | `Qt.AlignLeft`, ... | ✘ | `alignText` |

```qml
Button { text: "Delete"; icon.name: "trash"; Blueprint.intent: Blueprint.Danger }
Button { text: "More"; Blueprint.variant: Blueprint.Minimal; Blueprint.rightIcon: "caret-down" }
Button { text: "Saving…"; Blueprint.loading: true }

// Propagation: every control in this pane is large and minimal.
Pane {
    Blueprint.size: Blueprint.Large
    Blueprint.variant: Blueprint.Minimal
    RowLayout { Button { icon.name: "undo" } Button { icon.name: "redo" } }
}
```

The usual Qt idioms map onto Blueprint too:

- `highlighted: true` means the primary intent;
- `flat: true` means the minimal variant;
- `checked` gives Blueprint's active look;
- `visualFocus` draws Blueprint's keyboard-only focus outline.

### Blueprint themes

```qml
ApplicationWindow {
    Blueprint.theme: Blueprint.Dark      // whole window, including menus, dialogs and tooltips
}
Pane {
    Blueprint.theme: Blueprint.Light     // a light island inside a dark window
}
```

- The default is `Blueprint.System`, which follows the OS color scheme
  (`QStyleHints::colorScheme`) and switches live when it changes.
- Override the default without touching code with
  `FACET_BLUEPRINT_THEME=Light|Dark|System`.
- Popups (`Menu`, `Popup`, `Dialog`, `ToolTip`) take the theme of the item they
  are declared in. A popup parented to `Overlay.overlay` takes the window's,
  so set the theme on your `ApplicationWindow`.

### Blueprint icons

All **706 Blueprint icons** are bundled as the official icon font:

```qml
Button { icon.name: "refresh"; text: "Reload" }      // on any button-like control
MenuItem { icon.name: "cog"; text: "Settings" }
Icon { name: "warning-sign"; size: 20; Blueprint.intent: Blueprint.Warning }
Text { font.family: BlueprintIcons.family16; text: BlueprintIcons.glyph("tick") }
```

- `icon.name` accepts any Blueprint icon name. Names that are not Blueprint
  icons, and `icon.source`, fall back to Qt's normal theme and image icons.
- `Icon` sizes 16 and 20 use the pixel-hinted 16px and 20px fonts.
- `BlueprintIcons.names`, `groups`, `namesInGroup()` and `contains()` let you
  browse the set. The gallery's **Icons** page is a searchable list.

### Blueprint controls and components

**Qt Quick Controls drawn as Blueprint**

| Qt Quick Controls | Drawn as Blueprint… |
|---|---|
| `Button`, `ToolButton` | Button (intents, minimal/outlined, sizes, loading, right icon) |
| `RoundButton` | Button with a fully round shape (Blueprint has no round button) |
| `DelayButton` | Button with the pressed color filling it while held |
| `TextField`, `TextArea` | InputGroup / TextArea (intents, sizes, focus ring) |
| `SpinBox`, `DoubleSpinBox` | NumericInput |
| `ComboBox` | HTMLSelect, with a menu popover |
| `SearchField` | InputGroup with search icon and clear button |
| `CheckBox`, `RadioButton`, `Switch` | Checkbox, Radio, Switch (indeterminate, large) |
| `CheckDelegate`, `RadioDelegate`, `SwitchDelegate`, `ItemDelegate`, `SwipeDelegate` | Menu-item rows |
| `Slider`, `RangeSlider` | Slider, RangeSlider (value label while dragging) |
| `ProgressBar` | ProgressBar (animated stripes, intents) |
| `BusyIndicator` | Spinner |
| `MonthGrid`, `DayOfWeekRow`, `WeekNumberColumn` | DatePicker's day grid |
| `Tumbler` | Menu rows, the current one active |
| `Menu`, `MenuItem`, `MenuSeparator`, `MenuBar`, `MenuBarItem` | Menu, MenuItem, MenuDivider |
| `Popup` | Popover |
| `ToolTip` | Tooltip (inverted in dark) |
| `Dialog`, `DialogButtonBox` | Dialog (header with icon, title and close button; footer actions) |
| `Drawer` | Drawer |
| `GroupBox` | Section (titled card; `compact: true`) |
| `StackView` | PanelStack's slide-and-fade transitions |
| `TabBar`, `TabButton` | Tabs (sliding indicator) |
| `ToolBar`, `ToolSeparator` | Navbar, NavbarDivider |
| `ScrollBar`, `ScrollIndicator`, `ScrollView`, `SplitView` | Quiet overlay scrollbars |
| `TreeViewDelegate` | Tree |
| `TableViewDelegate`, `HorizontalHeaderView`, `VerticalHeaderView`, `SelectionRectangle` | HTMLTable, with primary selection handles |
| `Label`, `Pane`, `Frame`, `Page`, `ApplicationWindow` | Text, surfaces and app background |
| `PageIndicator`, `Dial` | Simple Blueprint-colored versions |

**Blueprint components added by Facet**

| Facet component | Blueprint | Example |
|---|---|---|
| `Icon` | Icon | `Icon { name: "cog" }` |
| `Spinner` | Spinner | `Spinner { size: 20; value: 0.4 }` |
| `Tag` | Tag | `Tag { text: "New"; round: true; removable: true }` |
| `Callout` | Callout | `Callout { Blueprint.intent: Blueprint.Warning; title: "Careful"; text: "…" }` |
| `Card` | Card | `Card { elevation: 2; interactive: true; onClicked: … }` |
| `Section`, `SectionCard` | Section, SectionCard | `Section { title: "Layers"; collapsible: true; SectionCard { … } }` |
| `ButtonStrip` | ButtonGroup¹ | `ButtonStrip { Button { text: "Left" } Button { text: "Right" } }` |
| `ControlGroup` | ControlGroup | `ControlGroup { ComboBox {…} TextField {…} Button {…} }` |
| `InputGroup` | InputGroup | `InputGroup { leftIcon: "search"; rightElement: Button { icon.name: "arrow-right" } }` |
| `SegmentedControl` | SegmentedControl | `SegmentedControl { model: ["List", "Grid"] }` |
| `FormGroup` | FormGroup | `FormGroup { label: "Email"; helperText: "…"; TextField {} }` |
| `Navbar`, `NavbarGroup`, `NavbarHeading`, `NavbarDivider` | Navbar | `Navbar { NavbarGroup { NavbarHeading { text: "App" } } }` |
| `Breadcrumbs` | Breadcrumbs | `Breadcrumbs { model: ["Users", "Janet", "Photos"] }` |
| `NonIdealState` | NonIdealState | `NonIdealState { icon: "search"; title: "No results" }` |
| `EntityTitle` | EntityTitle | `EntityTitle { icon: "person"; title: "Jane"; subtitle: "Admin" }` |
| `Heading`, `Code` | H1–H6, Code | `Heading { level: 3; text: "Settings" }` |
| `Divider` | Divider | `Divider { vertical: true }` |
| `Skeleton` | Skeleton | `Skeleton { width: 200; height: 16 }` |
| `KeyCombo` | KeyCombo | `KeyCombo { combo: "mod+shift+k" }` |
| `Collapse` | Collapse | `Collapse { open: expanded; Label { … } }` |
| `Toaster`, `Toast` | OverlayToaster, Toast | `toaster.show({ message: "Saved", intent: Blueprint.Success })` |
| `Alert` | Alert | `Alert { text: "Delete?"; iconName: "trash"; confirmButtonText: "Delete" }` |
| `HtmlTable` | HTMLTable | `HtmlTable { columns: [...]; rows: [...]; striped: true }` |
| `CompoundTag` | CompoundTag | `CompoundTag { leftText: "Owner"; text: "Jane"; removable: true }` |
| `CardList` | CardList | `CardList { Card { interactive: true; Label { text: "Dataset A" } } SwitchCard { text: "Sync" } }` |
| `CheckboxCard`, `RadioCard`, `SwitchCard` | CheckboxCard, RadioCard, SwitchCard | `SwitchCard { text: "Dark mode"; checked: true }` |
| `EditableText` | EditableText | `EditableText { text: "Untitled"; onConfirmed: value => rename(value) }` |
| `TagInput` | TagInput | `TagInput { values: ["Alpha", "Beta"]; leftIcon: "tag" }` |
| `Select` | Select (`@blueprintjs/select`) | `Select { items: films; textRole: "title"; onItemSelected: (item, index) => pick(item) }` |
| `Suggest` | Suggest | `Suggest { items: films; textRole: "title"; placeholderText: "Search films…" }` |
| `MultiSelect` | MultiSelect | `MultiSelect { items: films; textRole: "title"; showClearButton: true }` |
| `Omnibar` | Omnibar | `Omnibar { id: omnibar; items: commands; textRole: "name" }` + `Shortcut { sequence: "Ctrl+K"; onActivated: omnibar.open() }` |
| `DatePicker` | DatePicker (`@blueprintjs/datetime`) | `DatePicker { shortcuts: true; showActionsBar: true; onChanged: date => use(date) }` |
| `DateInput` | DateInput | `DateInput { format: "dd.MM.yyyy"; onChanged: date => use(date) }` |
| `TimePicker` | TimePicker | `TimePicker { precision: "second"; useAmPm: true }` |
| `DateRangePicker`, `DateRangeInput` | DateRangePicker, DateRangeInput | `DateRangePicker { onChanged: range => use(range[0], range[1]) }` |
| `PanelStack` | PanelStack2 | `PanelStack { initialPanel: settingsPanel; initialTitle: "Settings" }`, then `push(component, props, title)` |
| `FileInput` | FileInput | `FileInput { dialog: FileDialog { } onAccepted: console.log(selectedFile) }` ² |
| `HotkeysDialog` | HotkeysDialog2 | `HotkeysDialog { hotkeys: [ { combo: "mod+k", label: "Search", group: "Navigation" } ] }` |
| `MultistepDialog`, `DialogStep` | MultistepDialog | `MultistepDialog { title: "Create project"; DialogStep { title: "Template"; … } }` |

¹ Named `ButtonStrip` because `QtQuick.Controls` already has a non-visual
`ButtonGroup`.
² `FileInput` opens the `FileDialog` or `FolderDialog` (from `QtQuick.Dialogs`)
you give it, or emits `browseRequested()` for any other picker. Facet itself
does not depend on `QtQuick.Dialogs`, so apps that don't use it don't ship it.

Values in the date components are JavaScript `Date`s, and month and day names
follow the control's `locale` (Qt's default locale unless set). The Select
family takes `items` (strings or objects with `textRole`, `labelRole`,
`iconRole`), filters them as you type (`itemPredicate` to customise), and
offers `createNewItemFromQuery`.

### Blueprint design tokens

The exact values the style draws with are public, so custom components can
match Blueprint without copying colors:

```qml
import Facet.Blueprint

Rectangle {
    readonly property ThemeTokens t: Tokens.of(Blueprint.dark)   // light or dark set
    color: t.surface                    // also: text, textMuted, popover, divider, focus, …
    radius: Tokens.radius               // 4
    border.color: t.divider
    Label { color: Tokens.intentTextColor(Blueprint.Success, parent.Blueprint.dark) }
}
```

- `Colors` is the raw Blueprint palette (`Colors.blue3`, `Colors.darkGray1`, ...).
- `Tokens` has the metrics (`radius`, `fontSize`, `controlHeight(size)`), the
  intent colors and the two `ThemeTokens` sets.
- All values come from [`docs/blueprint-spec.md`](docs/blueprint-spec.md),
  computed by a browser from Blueprint's real CSS, including hover, pressed and
  focus states.

---

## Facet.Ant

[Ant Design](https://ant.design) is the enterprise design system behind
antd, the React library. Facet.Ant follows antd 6.7.

<table>
<tr>
<td><img src="docs/images/ant/buttons-light.png" alt="Ant buttons, light theme"></td>
<td><img src="docs/images/ant/overlays-dark.png" alt="Ant overlays, dark theme"></td>
</tr>
<tr>
<td><img src="docs/images/ant/inputs-light.png" alt="Ant inputs, light theme"></td>
<td><img src="docs/images/ant/display-light.png" alt="Ant data display, light theme"></td>
</tr>
<tr>
<td><img src="docs/images/ant/selection-dark.png" alt="Ant selection controls, dark theme"></td>
<td><img src="docs/images/ant/feedback-light.png" alt="Ant feedback components, light theme"></td>
</tr>
<tr>
<td><img src="docs/images/ant/select-light.png" alt="Ant Select, Cascader and AutoComplete, light theme"></td>
<td><img src="docs/images/ant/color-dark.png" alt="Ant ColorPicker, dark theme"></td>
</tr>
<tr>
<td><img src="docs/images/ant/data-light.png" alt="Ant Table with sorting and pagination, light theme"></td>
<td><img src="docs/images/ant/navigation-dark.png" alt="Ant navigation, dark theme"></td>
</tr>
</table>

### Theming from a seed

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

The gallery's **Theme** page (top right of the first screenshot) renders the
same QML under three seeds.

### The `Ant` attached properties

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

### Ant icons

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

### Ant controls and components

**Qt Quick Controls drawn as Ant Design**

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

**Ant Design components added by Facet**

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

Each file in [`src/Facet/Ant`](src/Facet/Ant) starts with a usage comment, and
the gallery shows every component in both themes.

### Ant design tokens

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
  [`docs/ant-spec.md`](docs/ant-spec.md), computed by Chrome from
  server-rendered antd pages in both themes, including hover, pressed and
  focus states.

---

## What Facet leaves out, on purpose

Facet ports what a Qt app can use and Qt Quick does not already do well. These
parts of the web libraries are left out on purpose:

| Left out | Why |
|---|---|
| antd Grid (Row/Col), Flex, Space, Masonry; Blueprint OverflowList, ResizeSensor | Qt Quick Layouts and positioners already do this. `SpaceCompact` stays because it merges borders. |
| antd Affix, Anchor, Watermark, Tour, QRCode, Image preview | Web-page patterns, or jobs for other Qt modules (`Image`, Qt Multimedia, …). |
| antd Upload, Transfer, Mentions | Upload is file-picking plus networking that each app owns (Blueprint's `FileInput` covers the picker); Transfer and Mentions are rare in desktop apps. |
| `@blueprintjs/table` | A spreadsheet grid is a product of its own; `TableView` and the header views are styled as HTMLTable instead. |
| Blueprint MultiSlider, TimezoneSelect | `RangeSlider` covers two handles; a time-zone list needs data Qt Quick does not expose. |
| antd Result 403/404/500 illustrations, Badge digit roll | Decorative artwork and animation; `Result` falls back to its status icons. |
| antd vertical Tabs | Qt's `TabBar` is horizontal only; use `NavMenu` or a vertical list. |
| A `QtQuick.Dialogs` dependency | `FileInput` opens the dialog you give it, so apps that don't use it don't ship QtQuick.Dialogs. |

Not done yet, but welcome: ColorPicker's gradient mode, multiple selection and
lazy loading in Cascader, expandable rows, fixed columns and virtual scrolling
in Table, `showTime` in RangePicker, Tree's `disableCheckbox`, and Blueprint's
arrowed popover variant for the Select family.

## Gallery and screenshots

```sh
cmake --preset default -DCMAKE_PREFIX_PATH=$HOME/Qt/6.12.1/gcc_64
cmake --build build/default
./build/default/examples/gallery/facet-gallery --design ant        # or --design blueprint
```

The gallery has a page per area for each design system, a dark-theme switch,
and a button that relaunches it with the other design system.

It also renders pages **headless** into PNGs. No window is shown: Qt Quick
renders through `QQuickRenderControl` with OpenGL, so shadows and shapes look
exactly as on screen.

```sh
./build/default/examples/gallery/facet-gallery --design ant --page Overlays --theme dark \
    --size 1200x1000 --grab overlays-dark.png
tools/update-screenshots.sh build/default        # regenerates every image in docs/images
```

**Tests and checks:**

```sh
ctest --test-dir build/default                                   # token engine vs antd, component tests
cmake --build build/default --target all_qmllint                 # zero warnings
```

<table>
<tr>
<td><img src="docs/images/ant/data-light.png" alt="Ant data views"></td>
<td><img src="docs/images/blueprint/navigation-dark.png" alt="Blueprint navigation, dark"></td>
</tr>
<tr>
<td><img src="docs/images/ant/icons-light.png" alt="Ant icons"></td>
<td><img src="docs/images/blueprint/groups-light.png" alt="Blueprint groups"></td>
</tr>
</table>

## How it is built (and why)

Facet follows the same architecture as Qt's own Material and Universal styles,
chosen after comparing the options available in Qt 6.12:

- **One QML module per design system** (`Facet.Blueprint`, `Facet.Ant`), built
  with `qt_add_qml_module`. Each control file derives from `QtQuick.Templates`.
  A module is set up as a Controls style: anything it does not implement comes
  from `QtQuick.Controls.Basic` (`IMPORTS QtQuick.Controls.Basic`). Because of
  this, the same module works both through `QQuickStyle` and through a direct
  import.
- **A C++ attached type per design system** (`Blueprint`, `Ant`), based on Qt's
  public `QQuickAttachedPropertyPropagator`. Theme-like properties propagate
  through items, popups and windows like `Material.theme`; per-control props
  (`intent`, `type`, `danger`, ...) stay local. Both follow the system color
  scheme.
- **Tokens** live in one place per design system. Blueprint's are fixed values
  in QML singletons (`Colors`, `Tokens`, `ThemeTokens`). Ant's are computed at
  run time by a C++ port of antd's theme derivation (`AntToken`, cached per
  seed) and tested against antd itself.
- **Reference specs** (`docs/*-spec.md`) were computed by a browser from each
  library's real CSS, with hover, pressed and focus states forced, and every
  control was compared with browser renders of the original.
  `tools/ant-reference/` rebuilds the Ant reference.
- **Icons** are fonts: Blueprint ships one; Ant's SVG icons are converted by
  `tools/ant-icons/gen_ant_icons.py`, with two-tone icons split into two layers.
- **Internal helpers** (`ButtonBackground`, `FocusOutline`, `BoxShadow`, ...)
  are marked `QT_QML_INTERNAL_TYPE`, so they don't pollute your namespace.
- **Shadows** use `RectangularShadow` (Qt 6.9+), which mirrors CSS
  `box-shadow`, layer by layer.

**Why not Qt Labs StyleKit?** Qt 6.10 introduced StyleKit, a declarative way to
write styles. In Qt 6.12 it is still a *Technology Preview* `Qt.labs` module,
with private C++ headers and no compatibility promise between minor versions.
Its per-control hook is untyped string "variations" rather than typed
properties like `intent` or `type`. Facet will revisit it once it leaves the
preview.

### Project layout

```
src/Facet/Blueprint/     the Facet.Blueprint module (C++ attached type, QML controls, fonts)
src/Facet/Ant/           the Facet.Ant module (attached type, token engine, QML controls, icon fonts)
examples/hello/          the smallest Blueprint app
examples/hello-ant/      the smallest Ant Design app
examples/gallery/        the gallery (--design blueprint|ant) and headless screenshot tool
tests/                   token engine tests against antd, overlay QuickTests
docs/*-spec.md           the values every control is checked against
docs/images/             README screenshots (tools/update-screenshots.sh)
tools/                   icon generators, token generator, Blueprint and Ant reference harnesses,
                         screenshot script
cmake/                   install rules and the FacetConfig.cmake package
```

### Adding another design system

A new design system follows the same recipe: a module in `src/Facet/<Name>/`
with its own attached type, tokens, control files and gallery pages under
`examples/gallery/<name>/`, selected with `QQuickStyle::setStyle("Facet.<Name>")`.

[`docs/design-systems.md`](docs/design-systems.md) compares about 40
candidates by license (code, icons and fonts), tokens, reference
implementation, coverage and fit for desktop apps. It recommends **Fluent 2
(web)**, **IBM Carbon**, **shadcn/ui**, **SAP Fiori Horizon** and **Adobe
Spectrum 2** next, and explains why Polaris, the Atlassian Design System,
Elastic EUI, PrimeVue/PrimeReact, Tailwind Plus and Workday Canvas are ruled
out by their licenses.

## License

Facet is Copyright 2026 Yasser Grimes and licensed under the
[Apache License 2.0](LICENSE).

It bundles icon fonts and derives design tokens from:

- **Blueprint** (Copyright Palantir Technologies, Apache-2.0), see
  [`3rdparty/blueprintjs/LICENSE`](3rdparty/blueprintjs/LICENSE);
- **Ant Design** (Copyright Ant UED, MIT), see
  [`3rdparty/ant-design/LICENSE`](3rdparty/ant-design/LICENSE).

Details are in [NOTICE](NOTICE). Facet is not affiliated with or endorsed by
Palantir or the Ant Design team.

---

## From the author of Facet: Denderites

<p align="center">
  <a href="https://denderites.com"><img src="docs/images/denderites/desktop.png" height="200" alt="Denderites on the desktop: a launch plan with tasks, owners, deadlines and roll-ups"></a>
  <a href="https://denderites.com"><img src="docs/images/denderites/phone.png" height="200" alt="The same map on a phone"></a>
  <a href="https://denderites.com"><img src="docs/images/denderites/goal.png" height="200" alt="Fireworks over the map when a goal is reached"></a>
</p>

**[Denderites](https://denderites.com)** is a keyboard-driven mind mapper for
very large trees, built with Qt Quick. Notes, tasks, timers, deadlines, goals
and decisions grow in one living tree that stays readable at ten nodes and at
a hundred thousand. Vim keys on the desktop, touch on the phone, and shared
maps where your team and your AI agents work side by side.

<p align="center">
  <b><a href="https://denderites.com/app/">Open the app, free</a></b> ·
  <a href="https://denderites.com/download/">Download</a><br>
  <sub>Linux · Windows · macOS · Android · the web</sub>
</p>
