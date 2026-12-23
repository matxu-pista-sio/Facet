# Facet.Blueprint reference

[← Facet README](../README.md) · [Facet.Ant reference](ant.md)

[Blueprint](https://blueprintjs.com) is Palantir's dense, desktop-oriented
toolkit for complex data-heavy apps. `Facet.Blueprint` draws every Qt Quick
control as Blueprint 6 and adds 50 Blueprint components that Qt does not have.
To add it to a project, see
[Add Facet to your CMake project](../README.md#add-facet-to-your-cmake-project).

**On this page**

- [The `Blueprint` attached properties](#the-blueprint-attached-properties)
- [Blueprint themes](#blueprint-themes)
- [Blueprint icons](#blueprint-icons)
- [Blueprint controls and components](#blueprint-controls-and-components):
  [Qt Quick Controls drawn as Blueprint](#qt-quick-controls-drawn-as-blueprint) ·
  [components added by Facet](#blueprint-components-added-by-facet)
- [Blueprint design tokens](#blueprint-design-tokens)
- [Screenshots](#screenshots)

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

## Blueprint themes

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

## Blueprint icons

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

![The gallery's searchable Icons page, light theme](images/blueprint/icons-light.png)

## Blueprint controls and components

### Qt Quick Controls drawn as Blueprint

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

## Blueprint design tokens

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
- All values come from [`blueprint-spec.md`](blueprint-spec.md),
  computed by a browser from Blueprint's real CSS, including hover, pressed and
  focus states.

## Screenshots

<table>
<tr>
<td><img src="images/blueprint/overlays-light.png" alt="Overlays, light theme"></td>
<td><img src="images/blueprint/components-light.png" alt="Components, light theme"></td>
</tr>
<tr>
<td><img src="images/blueprint/selection-light.png" alt="Selection controls, light theme"></td>
<td><img src="images/blueprint/data-dark.png" alt="Data views, dark theme"></td>
</tr>
<tr>
<td><img src="images/blueprint/dates-light.png" alt="Date and time pickers, light theme"></td>
<td><img src="images/blueprint/inputs-dark.png" alt="Inputs, dark theme"></td>
</tr>
<tr>
<td><img src="images/blueprint/navigation-dark.png" alt="Navigation, dark theme"></td>
<td><img src="images/blueprint/groups-light.png" alt="Groups, light theme"></td>
</tr>
</table>

[← Facet README](../README.md) · [Facet.Ant reference](ant.md)
