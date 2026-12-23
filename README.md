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

<p align="center">
  <a href="#add-facet-to-your-cmake-project">Add to CMake</a> ·
  <a href="#write-qml-as-usual">Write QML</a> ·
  <a href="#why-facet">Why Facet</a> ·
  <a href="#try-the-gallery">Gallery</a> ·
  <a href="docs/blueprint.md">Blueprint reference</a> ·
  <a href="docs/ant.md">Ant Design reference</a>
</p>

| Blueprint | Ant Design |
|---|---|
| ![Blueprint buttons, light theme](docs/images/blueprint/buttons-light.png) | ![Ant Design themed from three seeds](docs/images/ant/theme-light.png) |

## Add Facet to your CMake project

You need Qt 6.12 or newer (Qt Quick and Qt Quick Controls), CMake 3.22 or newer
and a C++17 compiler. Facet provides one CMake target per design system:
`Facet::Blueprint` and `Facet::Ant`.

**1. Get Facet.** `FetchContent` downloads it when your project is configured:

```cmake
include(FetchContent)
FetchContent_Declare(Facet
    GIT_REPOSITORY https://github.com/matxu-pista-sio/Facet.git
    GIT_TAG        main)    # or a tag or commit hash, for reproducible builds
FetchContent_MakeAvailable(Facet)
```

**2. Link a design system** to your app:

```cmake
# Facet::Ant for Ant Design, Facet::Blueprint for Blueprint
target_link_libraries(myapp PRIVATE Qt6::Quick Qt6::QuickControls2 Facet::Ant)
```

Linking is enough: Facet's QML is compiled into the library, so there is no
QML import path to set.

**3. Choose the style** in `main.cpp`, before the engine loads any QML:

```cpp
QQuickStyle::setStyle("Facet.Ant");     // or "Facet.Blueprint"
```

Every `QtQuick.Controls` type in the app is now drawn by Ant Design.

### A complete app

Three files that build as they are:

**`CMakeLists.txt`**

```cmake
cmake_minimum_required(VERSION 3.22)
project(myapp LANGUAGES CXX)

find_package(Qt6 6.12 REQUIRED COMPONENTS Quick QuickControls2)
qt_standard_project_setup(REQUIRES 6.12)

include(FetchContent)
FetchContent_Declare(Facet
    GIT_REPOSITORY https://github.com/matxu-pista-sio/Facet.git
    GIT_TAG        main)    # or a tag or commit hash, for reproducible builds
FetchContent_MakeAvailable(Facet)

qt_add_executable(myapp main.cpp)
qt_add_qml_module(myapp URI MyApp QML_FILES Main.qml)
target_link_libraries(myapp PRIVATE Qt6::Quick Qt6::QuickControls2 Facet::Ant)
```

**`main.cpp`**

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQuickStyle::setStyle("Facet.Ant");     // or "Facet.Blueprint"; before any QML is loaded
    QQmlApplicationEngine engine;
    engine.loadFromModule("MyApp", "Main");
    return app.exec();
}
```

**`Main.qml`**

```qml
import QtQuick
import QtQuick.Controls
import Facet.Ant            // for the Ant.* properties and the extra components

ApplicationWindow {
    width: 420; height: 160; visible: true
    Ant.primaryColor: "#00b96b"         // one seed color re-themes everything below

    Row {
        anchors.centerIn: parent
        spacing: 8
        TextField { placeholderText: "Name" }
        Button { text: "Save"; icon.name: "SaveOutlined"; Ant.type: Ant.Primary }
    }
}
```

```sh
cmake -B build -DCMAKE_PREFIX_PATH=$HOME/Qt/6.12.1/gcc_64
cmake --build build
./build/myapp
```

[`examples/hello`](examples/hello) (Blueprint) and
[`examples/hello-ant`](examples/hello-ant) (Ant Design) are slightly larger
versions of this app.

### Other ways to add Facet

| How | In your `CMakeLists.txt` |
|---|---|
| A git submodule or a copy in your tree | `add_subdirectory(third_party/Facet)` |
| Installed once (below) | `find_package(Facet REQUIRED)` |

As a subproject (`FetchContent` or `add_subdirectory`), Facet builds only its
two libraries: no gallery, examples, tests or install rules. To install it
instead:

```sh
git clone https://github.com/matxu-pista-sio/Facet.git && cd Facet
cmake --preset release -DCMAKE_PREFIX_PATH=$HOME/Qt/6.12.1/gcc_64
cmake --build build/release
cmake --install build/release --prefix /opt/facet    # then add /opt/facet to CMAKE_PREFIX_PATH
```

Apps that cannot link the libraries (Python, or plain `qml` tooling) can add
`/opt/facet/qml` to the QML import path instead (`QML_IMPORT_PATH`,
`QQmlEngine::addImportPath`), and the engine loads the plugins. For static Qt
builds, link `Facet::BlueprintPlugin` / `Facet::AntPlugin` and import the
module in a QML file, so `qmlimportscanner` finds it.

## Write QML as usual

Existing `QtQuick.Controls` code needs no changes: every `Button`, `TextField`,
`Menu`, `Dialog`, `TreeView` delegate and so on is drawn by the chosen design
system. Import the module where you use what Qt has no words for, such as an
intent, a button type or an extra component:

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

Controls a module does not style fall back to Qt's Basic style, colored by the
design system's palette. A style is fixed for the life of a process: use one
design system per application.

### Other ways to choose the style

Use any **one** of these instead of `QQuickStyle::setStyle()`:

| How | Example |
|---|---|
| `qtquickcontrols2.conf` in the app's resources | `[Controls]`<br>`Style=Facet.Ant` |
| Environment variable | `QT_QUICK_CONTROLS_STYLE=Facet.Ant ./myapp` |
| Command-line argument | `./myapp -style Facet.Ant` |
| Import the module instead of `QtQuick.Controls` | `import Facet.Ant` |

Each module re-exports the full Controls API, so a direct import needs no
style setting at all. The QML compiler then knows the exact types and can
compile more bindings to C++, and `qmllint`/`qmlls` see the Facet-only
properties such as `TabBar.card` or `Dialog.closable`.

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

## Try the gallery

```sh
git clone https://github.com/matxu-pista-sio/Facet.git && cd Facet
cmake --preset default -DCMAKE_PREFIX_PATH=$HOME/Qt/6.12.1/gcc_64
cmake --build build/default
./build/default/examples/gallery/facet-gallery --design ant     # or --design blueprint
```

The gallery has a page per area for each design system, a dark-theme switch
and a button that relaunches it with the other design system. Have a QML file
already? Restyle it without writing any C++:

```sh
QML_IMPORT_PATH=build/default/qml QT_QUICK_CONTROLS_STYLE=Facet.Ant \
    $HOME/Qt/6.12.1/gcc_64/bin/qml your-file.qml
```

## The design systems

| Module | Design system | Controls styled | Extra components | Reference |
|---|---|---|---|---|
| [`Facet.Blueprint`](#facetblueprint) | [Blueprint](https://blueprintjs.com) 6 by Palantir | 60 | 50 | [docs/blueprint.md](docs/blueprint.md) |
| [`Facet.Ant`](#facetant) | [Ant Design](https://ant.design) 6 (antd 6.7) | 59 | 64 | [docs/ant.md](docs/ant.md) |

Every visual control in Qt Quick Controls 6.12 is styled (`SwipeView` has
nothing to draw, and Facet.Ant keeps Basic's `StackView` transitions since antd
has none). The reference pages list every styled control and every extra
component with a one-line example, plus the attached properties, themes, icons
and design tokens.

### Facet.Blueprint

[Blueprint](https://blueprintjs.com) is Palantir's dense, desktop-oriented
toolkit for complex data-heavy apps.

<table>
<tr>
<td><img src="docs/images/blueprint/select-dark.png" alt="Blueprint Select and MultiSelect, dark theme"></td>
<td><img src="docs/images/blueprint/dates-light.png" alt="Blueprint date and time pickers, light theme"></td>
</tr>
</table>

**Reference:** [attached properties](docs/blueprint.md#the-blueprint-attached-properties) ·
[themes](docs/blueprint.md#blueprint-themes) ·
[706 icons](docs/blueprint.md#blueprint-icons) ·
[controls drawn as Blueprint](docs/blueprint.md#qt-quick-controls-drawn-as-blueprint) ·
[50 extra components](docs/blueprint.md#blueprint-components-added-by-facet) ·
[design tokens](docs/blueprint.md#blueprint-design-tokens)

### Facet.Ant

[Ant Design](https://ant.design) is the enterprise design system behind antd,
the React library. Facet.Ant follows antd 6.7 and derives its whole theme from
a few seed colors, like antd's `ConfigProvider`.

<table>
<tr>
<td><img src="docs/images/ant/dates-dark.png" alt="Ant Design date and time pickers, dark theme"></td>
<td><img src="docs/images/ant/data-light.png" alt="Ant Table with sorting and pagination, light theme"></td>
</tr>
</table>

**Reference:** [theming from a seed](docs/ant.md#theming-from-a-seed) ·
[attached properties](docs/ant.md#the-ant-attached-properties) ·
[848 icons](docs/ant.md#ant-icons) ·
[controls drawn as Ant Design](docs/ant.md#qt-quick-controls-drawn-as-ant-design) ·
[64 extra components](docs/ant.md#ant-design-components-added-by-facet) ·
[design tokens](docs/ant.md#ant-design-tokens)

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

## Developing Facet

From a clone, the `default` preset builds the libraries, the gallery, the
examples and the tests:

```sh
cmake --preset default -DCMAKE_PREFIX_PATH=$HOME/Qt/6.12.1/gcc_64
cmake --build build/default
ctest --test-dir build/default                                   # token engine vs antd, component tests
cmake --build build/default --target all_qmllint                 # zero warnings
```

The gallery also renders pages **headless** into PNGs. No window is shown: Qt
Quick renders through `QQuickRenderControl` with OpenGL, so shadows and shapes
look exactly as on screen.

```sh
./build/default/examples/gallery/facet-gallery --design ant --page Overlays --theme dark \
    --size 1200x1000 --grab overlays-dark.png
tools/update-screenshots.sh build/default        # regenerates every image in docs/images
```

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
docs/blueprint.md        the Facet.Blueprint reference: properties, controls, components, tokens
docs/ant.md              the Facet.Ant reference
docs/*-spec.md           the values every control is checked against
docs/images/             screenshots for the README and the references (tools/update-screenshots.sh)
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
