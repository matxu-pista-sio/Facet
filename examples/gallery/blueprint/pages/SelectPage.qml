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
               + "Up / Down move the active row, Enter picks it, Escape closes. The pinned examples stay open; "
               + "the others are interactive."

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
        title: "Select"
        description: "A button that opens a filterable list. Items are strings or objects (textRole, labelRole for "
                   + "the muted label); the selected item gets a tick. createNewItemFromQuery adds a Create row."
        flow.width: page.width - 104

        Stage {
            id: selectStage
            width: 300
            height: 380
            Select {
                id: pinnedSelect
                items: page.films
                textRole: "title"
                labelRole: "year"
                itemPredicate: page.filterFilm
                selectedItem: page.films[1]
                popup.closePolicy: Popup.NoAutoClose
                popup.visible: selectStage.inView
            }
        }

        ColumnLayout {
            spacing: 12
            RowLayout {
                spacing: 12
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
            }
            RowLayout {
                spacing: 12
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
            }
            Select {
                Layout.fillWidth: true
                fill: true
                matchTargetWidth: true
                items: page.films
                textRole: "title"
                labelRole: "year"
                itemPredicate: page.filterFilm
                placeholderText: "Fill, list as wide as the button"
            }
            Select {
                items: ["Tiny", "Small", "Medium", "Large", "Huge"]
                filterable: false
                selectedItem: "Large"
                Blueprint.size: Blueprint.Large
            }
        }
    }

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
