// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Select"
    description: "Select, Suggest, MultiSelect and Omnibar from @blueprintjs/select, and TagInput. Type to filter, "
               + "Up / Down move the active row, Enter picks it, Escape closes."

    // A few of Blueprint's TOP_100_FILMS, the data of its select examples.
    readonly property var films: [
        { rank: 1, title: "The Shawshank Redemption", year: 1994 },
        { rank: 2, title: "The Godfather", year: 1972 },
        { rank: 3, title: "The Godfather: Part II", year: 1974 },
        { rank: 4, title: "The Dark Knight", year: 2008 },
        { rank: 5, title: "12 Angry Men", year: 1957 },
        { rank: 6, title: "Schindler's List", year: 1993 },
        { rank: 7, title: "Pulp Fiction", year: 1994 },
        { rank: 8, title: "The Lord of the Rings: The Return of the King", year: 2003 },
        { rank: 9, title: "The Good, the Bad and the Ugly", year: 1966 },
        { rank: 10, title: "Fight Club", year: 1999 },
        { rank: 11, title: "The Lord of the Rings: The Fellowship of the Ring", year: 2001 },
        { rank: 12, title: "Star Wars: Episode V - The Empire Strikes Back", year: 1980 },
        { rank: 13, title: "Forrest Gump", year: 1994 },
        { rank: 14, title: "Inception", year: 2010 },
        { rank: 15, title: "The Lord of the Rings: The Two Towers", year: 2002 },
        { rank: 16, title: "One Flew Over the Cuckoo's Nest", year: 1975 },
        { rank: 17, title: "Goodfellas", year: 1990 },
        { rank: 18, title: "The Matrix", year: 1999 },
        { rank: 19, title: "Seven Samurai", year: 1954 },
        { rank: 20, title: "Star Wars: Episode IV - A New Hope", year: 1977 }
    ]
    // Blueprint's filterFilm: matches "rank. title year", exact on the title.
    function filterFilm(query: string, film: var, index: int, exactMatch: bool): bool {
        const title = film.title.toLowerCase()
        const q = query.toLowerCase()
        return exactMatch ? title === q : (film.rank + ". " + title + " " + film.year).indexOf(q) >= 0
    }

    readonly property var commands: [
        { name: "New file", icon: "document", shortcut: "Ctrl+N" },
        { name: "Open file…", icon: "folder-open", shortcut: "Ctrl+O" },
        { name: "Save", icon: "floppy-disk", shortcut: "Ctrl+S" },
        { name: "Find in files", icon: "search-text", shortcut: "Ctrl+Shift+F" },
        { name: "Toggle sidebar", icon: "list-detail-view", shortcut: "Ctrl+B" },
        { name: "Zoom in", icon: "zoom-in", shortcut: "Ctrl++" },
        { name: "Zoom out", icon: "zoom-out", shortcut: "Ctrl+-" },
        { name: "Settings", icon: "cog", shortcut: "Ctrl+," },
        { name: "Keyboard shortcuts", icon: "key-command", shortcut: "?" },
        { name: "Sign out", icon: "log-out", shortcut: "" }
    ]

    // Keeps a pinned list open only while the example is scrolled into view
    // (popups are not clipped by the page) and after the layouts placed it.
    component Stage: Item {
        id: stage
        property bool laidOut: false
        readonly property bool inView: {
            if (!laidOut || !pinned.checked)
                return false
            // Reading contentY makes this re-evaluate while scrolling.
            const scrolled = page.contentY >= 0
            const p = mapToItem(page, 0, 0)
            return scrolled && p.y > -20 && p.y + height < page.height + 20
        }
        Timer {
            interval: 50
            running: true
            onTriggered: stage.laidOut = true
        }
    }

    Switch {
        id: pinned
        text: "Pin the example lists open"
        checked: true
    }

    Example {
        title: "Select and MultiSelect, pinned open"
        description: "The selected film has a tick, the keyboard-active row is blue, the year is the muted label."
        flow.width: page.width - 104

        Stage {
            id: selectStage
            // Room for the list, which is as wide as the longest title.
            width: 410
            height: 380
            Select {
                items: page.films
                textRole: "title"
                labelRole: "year"
                itemPredicate: page.filterFilm
                selectedItem: page.films[1]
                popup.closePolicy: Popup.NoAutoClose
                popup.visible: selectStage.inView
            }
        }
        Stage {
            id: multiStage
            width: 420
            height: 380
            MultiSelect {
                width: 420
                items: page.films
                textRole: "title"
                labelRole: "year"
                itemPredicate: page.filterFilm
                selectedItems: [page.films[0], page.films[3]]
                activeItem: page.films[1]
                showClearButton: true
                popup.closePolicy: Popup.NoAutoClose
                popup.visible: multiStage.inView
            }
        }
    }

    Example {
        title: "Select"
        description: "A button that opens a filterable list. Items are strings or objects (textRole, and labelRole "
                   + "for the muted label). filterable: false drops the field; createNewItemFromQuery adds a Create "
                   + "row; target replaces the button."
        flow.width: page.width - 104

        Select {
            items: page.films
            textRole: "title"
            labelRole: "year"
            itemPredicate: page.filterFilm
            iconName: "film"
            placeholderText: "Choose a film…"
        }
        Select {
            items: ["Apple", "Banana", "Cherry", "Grape", "Orange", "Pear"]
            filterable: false
            selectedItem: "Banana"
        }
        Select {
            property var created: []
            items: page.films.concat(created)
            textRole: "title"
            labelRole: "year"
            itemPredicate: page.filterFilm
            placeholderText: "Create new items"
            createNewItemFromQuery: query => ({ rank: 100 + created.length, title: query, year: 2026 })
            onItemSelected: (item, index) => {
                if (index < 0)
                    created = created.concat([item])
            }
        }
        Select {
            items: page.films
            textRole: "title"
            placeholderText: "Disabled"
            enabled: false
        }
        Select {
            id: colorSelect
            items: ["Blue", "Green", "Orange", "Red", "Violet"]
            filterable: false
            target: Tag {
                text: colorSelect.selectedItem ? colorSelect.selectedItem : "Pick a color"
                interactive: true
                Blueprint.rightIcon: "caret-down"
                Blueprint.intent: Blueprint.Primary
            }
        }
        Select {
            width: 360
            matchTargetWidth: true
            items: page.films
            textRole: "title"
            labelRole: "year"
            itemPredicate: page.filterFilm
            placeholderText: "List as wide as the button"
        }
        Select {
            items: ["Tiny", "Small", "Medium", "Large", "Huge"]
            filterable: false
            selectedItem: "Large"
            Blueprint.size: Blueprint.Large
        }
    }

    Example {
        title: "MultiSelect"
        description: "A TagInput of the picked items. Picking an item again removes it; Backspace removes the last "
                   + "tag; pasting comma-separated titles picks those films."
        flow.width: page.width - 104

        MultiSelect {
            width: 420
            items: page.films
            textRole: "title"
            labelRole: "year"
            itemPredicate: page.filterFilm
            placeholderText: "Search films…"
            showClearButton: true
            resetOnSelect: true
        }
        MultiSelect {
            width: 420
            items: page.films
            textRole: "title"
            itemPredicate: page.filterFilm
            selectedItems: [page.films[6], page.films[9]]
            leftIcon: "film"
            tagIntent: Blueprint.Primary
            tagMinimal: true
            placeholderText: "Minimal primary tags"
        }
    }

    Example {
        title: "Suggest"
        description: "An input that lists matching items as you type; picking one fills the field. openOnKeyDown "
                   + "waits for the first key before opening the list."
        flow.width: page.width - 104

        Suggest {
            width: 300
            items: page.films
            textRole: "title"
            labelRole: "year"
            itemPredicate: page.filterFilm
            placeholderText: "Search films…"
        }
        Suggest {
            width: 300
            items: page.films
            textRole: "title"
            itemPredicate: page.filterFilm
            selectedItem: page.films[13]
            openOnKeyDown: true
            leftIcon: "film"
        }
    }

    Example {
        title: "Omnibar"
        description: "A command palette at the top of the window. Open it with the button or Ctrl+K."
        flow.width: page.width - 104

        Button {
            text: "Open the omnibar"
            icon.name: "search"
            onClicked: omnibar.open()
        }
        KeyCombo {
            combo: "mod+k"
        }
        Label {
            text: page.omnibarResult.length > 0 ? "Ran: " + page.omnibarResult : ""
            color: Tokens.of(Blueprint.dark).textMuted
        }

        Omnibar {
            id: omnibar
            items: page.commands
            textRole: "name"
            labelRole: "shortcut"
            iconRole: "icon"
            resetOnSelect: true
            onItemSelected: (item, index) => page.omnibarResult = item.name
        }
        Shortcut {
            sequence: "Ctrl+K"
            onActivated: omnibar.open()
        }
    }
    property string omnibarResult

    Example {
        title: "TagInput"
        description: "Type and press Enter (or paste comma-separated text) to add tags. With the cursor at the "
                   + "start, Backspace selects then removes the last tag and the arrow keys move between tags."
        flow.width: page.width - 104

        ColumnLayout {
            width: 360
            spacing: 12
            TagInput {
                id: people
                Layout.fillWidth: true
                leftIcon: "user"
                placeholderText: "Separate values with commas…"
                values: ["Alpha", "Beta", "Gamma"]
                rightElement: Button {
                    icon.name: "cross"
                    visible: people.values.length > 0
                    onClicked: people.clear()
                }
            }
            TagInput {
                Layout.fillWidth: true
                placeholderText: "Separate values with commas…"
            }
            TagInput {
                Layout.fillWidth: true
                values: ["Alpha", "Beta"]
                tagIntent: Blueprint.Primary
                tagMinimal: true
                Blueprint.intent: Blueprint.Primary
            }
            TagInput {
                Layout.fillWidth: true
                values: ["Alpha"]
                placeholderText: "Disabled"
                enabled: false
            }
        }

        ColumnLayout {
            width: 360
            spacing: 12
            TagInput {
                id: large
                Layout.fillWidth: true
                leftIcon: "user"
                values: ["Alpha", "Beta"]
                Blueprint.size: Blueprint.Large
                rightElement: Button { icon.name: "cross"; onClicked: large.clear() }
            }
            TagInput {
                Layout.fillWidth: true
                leftIcon: "tag"
                values: ["Rock", "Jazz", "Blues", "Classical", "Electronic", "Hip hop"]
                tagRound: true
                tagProps: (value, index) => ({ intent: [Blueprint.Primary, Blueprint.Success, Blueprint.Warning,
                                                        Blueprint.Danger, Blueprint.NoIntent][index % 5],
                                               minimal: index % 2 === 1 })
            }
        }
    }
}
