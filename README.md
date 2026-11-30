# Facet

**Design-system styles for Qt Quick Controls.** Facet makes ordinary Qt Quick
Controls look and behave like a well-known web design system, and adds that
system's components that Qt does not have.

| Module | Design system | Status |
|---|---|---|
| `Facet.Blueprint` | [Blueprint](https://blueprintjs.com) by Palantir (v6) | available |
| `Facet.Ant` | [Ant Design](https://ant.design) | planned |

Facet targets **Qt 6.12 LTS and newer**, CMake and C++17.

![Buttons, light theme](docs/images/blueprint/buttons-light.png)

<table>
<tr>
<td><img src="docs/images/blueprint/inputs-dark.png" alt="Inputs, dark theme"></td>
<td><img src="docs/images/blueprint/overlays-light.png" alt="Overlays, light theme"></td>
</tr>
<tr>
<td><img src="docs/images/blueprint/components-light.png" alt="Components, light theme"></td>
<td><img src="docs/images/blueprint/data-dark.png" alt="Data views, dark theme"></td>
</tr>
</table>

---

## Contents

- [Quick start](#quick-start)
- [Adding Facet to your project](#adding-facet-to-your-project)
- [Two ways to use the style](#two-ways-to-use-the-style)
- [The `Blueprint` attached properties](#the-blueprint-attached-properties)
- [Themes: light, dark, system](#themes-light-dark-system)
- [Icons](#icons)
- [Controls and components](#controls-and-components)
- [Design tokens for your own components](#design-tokens-for-your-own-components)
- [Gallery and screenshots](#gallery-and-screenshots)
- [How it is built (and why)](#how-it-is-built-and-why)
- [License](#license)

## Quick start

```cpp
// main.cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQuickStyle::setStyle("Facet.Blueprint");   // before loading any QML
    QQmlApplicationEngine engine;
    engine.loadFromModule("Hello", "Main");
    return app.exec();
}
```

```qml
// Main.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint   // for Blueprint.* properties, icons and extra components

ApplicationWindow {
    visible: true
    Blueprint.theme: Blueprint.System        // follow the OS light/dark setting

    RowLayout {
        anchors.centerIn: parent
        TextField { placeholderText: "Your name" }
        Button {
            text: "Say hello"
            icon.name: "hand"                // any of the 706 Blueprint icons
            Blueprint.intent: Blueprint.Primary
        }
    }
}
```

```cmake
target_link_libraries(myapp PRIVATE Qt6::Quick Qt6::QuickControls2 Facet::Blueprint)
```

Existing `QtQuick.Controls` code needs no changes: every `Button`, `TextField`,
`Menu`, `Dialog`, `TreeView` delegate and so on is drawn as its Blueprint
counterpart. The complete app is in [`examples/hello`](examples/hello).

## Adding Facet to your project

Pick whichever fits your build.

**As a subdirectory or with FetchContent** (simplest):

```cmake
include(FetchContent)
FetchContent_Declare(Facet
    GIT_REPOSITORY <url of this repository>
    GIT_TAG        main)
FetchContent_MakeAvailable(Facet)      # or: add_subdirectory(third_party/facet)

target_link_libraries(myapp PRIVATE Facet::Blueprint)
```

When Facet is a subproject, it does not build its gallery or examples and does
not add install rules.

**Installed, with `find_package`:**

```sh
cmake --preset release -DCMAKE_PREFIX_PATH=/path/to/Qt/6.12.0/gcc_64
cmake --build build/release
cmake --install build/release --prefix /opt/facet
```

```cmake
find_package(Facet REQUIRED)                 # CMAKE_PREFIX_PATH includes /opt/facet
target_link_libraries(myapp PRIVATE Facet::Blueprint)
```

Linking `Facet::Blueprint` is enough, because the QML files are compiled into
the library. Apps that cannot link it (Python, or plain `qml` tooling) can add
`/opt/facet/qml` to the QML import path instead (`QML_IMPORT_PATH`,
`QQmlEngine::addImportPath`), and the engine loads the plugin.

For static Qt builds, link `Facet::BlueprintPlugin` and add
`import Facet.Blueprint` to a QML file, so `qmlimportscanner` finds it.

## Two ways to use the style

### 1. As the application style (recommended)

Choose the style once, and all of `QtQuick.Controls` uses it. Use any **one** of
these:

| How | Example |
|---|---|
| C++, before the engine loads QML | `QQuickStyle::setStyle("Facet.Blueprint");` |
| `qtquickcontrols2.conf` in the app's resources | `[Controls]`<br>`Style=Facet.Blueprint` |
| Environment variable | `QT_QUICK_CONTROLS_STYLE=Facet.Blueprint ./myapp` |
| Command-line argument | `./myapp -style Facet.Blueprint` |

Then write normal Qt Quick code with `import QtQuick.Controls`. Also add
`import Facet.Blueprint` wherever you use `Blueprint.*` attached properties,
`Colors`/`Tokens` or the extra components (`Tag`, `Card`, `Callout`, ...).
Controls Facet does not style fall back to Qt's Basic style, colored by the
Blueprint palette.

### 2. By importing the module directly

```qml
import QtQuick
import Facet.Blueprint     // instead of QtQuick.Controls

ApplicationWindow { Button { text: "OK" } }
```

`Facet.Blueprint` re-exports the full Controls API, so no `setStyle()` call is
needed. The QML compiler (qmlsc) then knows the exact types and can compile
more bindings to C++, and `qmllint`/`qmlls` see the Facet-only properties such
as `Dialog.iconName`. Don't mix two different styles in one application.

## The `Blueprint` attached properties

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

## Themes: light, dark, system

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

## Icons

All **706 Blueprint icons** are bundled as the official icon font. Use them:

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

## Controls and components

### Qt Quick Controls drawn as Blueprint

| Qt Quick Controls | Drawn as Blueprint… |
|---|---|
| `Button`, `ToolButton` | Button (intents, minimal/outlined, sizes, loading, right icon) |
| `TextField`, `TextArea` | InputGroup / TextArea (intents, sizes, focus ring) |
| `SpinBox` | NumericInput |
| `ComboBox` | HTMLSelect, with a menu popover |
| `SearchField` (Qt ≥ 6.10) | InputGroup with search icon and clear button |
| `CheckBox`, `RadioButton`, `Switch` | Checkbox, Radio, Switch (indeterminate, large) |
| `CheckDelegate`, `RadioDelegate`, `SwitchDelegate`, `ItemDelegate` | Menu-item rows |
| `Slider`, `RangeSlider` | Slider, RangeSlider (value label while dragging) |
| `ProgressBar` | ProgressBar (animated stripes, intents) |
| `BusyIndicator` | Spinner |
| `Menu`, `MenuItem`, `MenuSeparator`, `MenuBar`, `MenuBarItem` | Menu, MenuItem, MenuDivider |
| `Popup` | Popover |
| `ToolTip` | Tooltip (inverted in dark) |
| `Dialog`, `DialogButtonBox` | Dialog (header with icon, title and close button; footer actions) |
| `Drawer` | Drawer |
| `TabBar`, `TabButton` | Tabs (sliding indicator) |
| `ToolBar`, `ToolSeparator` | Navbar, NavbarDivider |
| `ScrollBar`, `ScrollIndicator`, `ScrollView`, `SplitView` | Quiet overlay scrollbars |
| `TreeViewDelegate` | Tree |
| `TableViewDelegate`, `HorizontalHeaderView`, `VerticalHeaderView` | HTMLTable |
| `Label`, `Pane`, `Frame`, `Page`, `ApplicationWindow` | Text, surfaces and app background |
| `PageIndicator`, `Dial` | Simple Blueprint-colored versions |

### Blueprint components added by Facet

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

¹ Named `ButtonStrip` because `QtQuick.Controls` already has a non-visual
`ButtonGroup`.

Each component file in [`src/Facet/Blueprint`](src/Facet/Blueprint) starts
with a short usage comment. The gallery shows every one of them in both themes.

## Design tokens for your own components

The exact values the style draws with are public. Custom components can match
Blueprint without copying colors:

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
- All values come from [`docs/blueprint-spec.md`](docs/blueprint-spec.md). They
  were computed by a browser from Blueprint's real CSS, including hover,
  pressed and focus states. That file is the reference every control was
  checked against.

## Gallery and screenshots

```sh
cmake --preset default -DCMAKE_PREFIX_PATH=$HOME/Qt/6.12.0/gcc_64
cmake --build build/default
./build/default/examples/gallery/facet-gallery           # interactive
```

The gallery has a page per area (Buttons, Inputs, Selection, Overlays,
Navigation, Components, Groups, Data, Icons) and a dark-theme switch.

It also renders pages **headless** into PNGs. No window is shown: Qt Quick
renders through `QQuickRenderControl` with OpenGL, so shadows and shapes look
exactly as on screen.

```sh
./build/default/examples/gallery/facet-gallery --page Overlays --theme dark \
    --size 1200x900 --grab overlays-dark.png
tools/update-screenshots.sh        # regenerates every image in docs/images
```

| | |
|---|---|
| ![Selection](docs/images/blueprint/selection-light.png) | ![Navigation](docs/images/blueprint/navigation-dark.png) |
| ![Groups](docs/images/blueprint/groups-light.png) | ![Icons](docs/images/blueprint/icons-dark.png) |

## How it is built (and why)

Facet follows the same architecture as Qt's own Material and Universal styles,
chosen after comparing the options available in Qt 6.12:

- **One QML module per design system** (`Facet.Blueprint`), built with
  `qt_add_qml_module`. Each control file derives from `QtQuick.Templates`.
  Facet sets the module up as a Controls style: anything it does not implement
  comes from `QtQuick.Controls.Basic` (`IMPORTS QtQuick.Controls.Basic`).
  Because of this, the same module works both through `QQuickStyle` and
  through a direct import.
- **A C++ attached type**, `Blueprint`, based on Qt's public
  `QQuickAttachedPropertyPropagator`. It provides `theme`, `variant` and
  `size`, which propagate through items, popups and windows like
  `Material.theme`, and `intent`, which stays local. It follows the system
  color scheme.
- **QML token singletons** (`Colors`, `Tokens`, `ThemeTokens`). Every color
  and metric lives in one place, so a control file only decides *which* token
  to use.
- **Internal helpers** such as `ButtonBackground`, `SurfaceBackground` and
  `FocusRing` are marked `QT_QML_INTERNAL_TYPE`, so they don't pollute your
  namespace.
- **Shadows** use `RectangularShadow` (Qt 6.9+), which mirrors CSS
  `box-shadow`. Blueprint's elevation layers are reproduced layer by layer.

**Why not Qt Labs StyleKit?** Qt 6.10 introduced StyleKit, a declarative way to
write styles. In Qt 6.12 it is still a *Technology Preview* `Qt.labs` module,
with private C++ headers and no compatibility promise between minor versions.
Its per-control hook is untyped string "variations" rather than typed
properties like `intent`. Facet will revisit it once it leaves the preview.

### Project layout

```
src/Facet/Blueprint/     the Facet.Blueprint module (C++ attached type, QML controls, fonts)
examples/hello/          the smallest app
examples/gallery/        the gallery and headless screenshot tool
docs/blueprint-spec.md   Blueprint 6 values every control is checked against
docs/images/             README screenshots (tools/update-screenshots.sh)
tools/                   icon table generator, screenshot script
cmake/                   install rules and the FacetConfig.cmake package
```

### Adding another design system

A future `Facet.Ant` module follows the same recipe. It goes in
`src/Facet/Ant/` with its own attached type (`Ant.theme`, `Ant.type`, ...),
tokens and control files, and it gets selected with
`QQuickStyle::setStyle("Facet.Ant")`.

## License

Facet is Copyright 2026 Yasser Grimes and licensed under the
[Apache License 2.0](LICENSE).

It bundles the Blueprint icon fonts and derives its design tokens from
Blueprint (Copyright Palantir Technologies, Apache-2.0). See [NOTICE](NOTICE)
and [`3rdparty/blueprintjs/LICENSE`](3rdparty/blueprintjs/LICENSE). Facet is
not affiliated with or endorsed by Palantir.
