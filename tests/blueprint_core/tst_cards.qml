// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// CardList rows, the control cards and CompoundTag.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 800
    height: 600

    CardList {
        id: list
        x: 20
        y: 20
        width: 300
        Card { id: first; Label { text: "One" } }
        Card { id: second; interactive: true; Label { text: "Two" } }
        SwitchCard { id: switchRow; text: "Three" }
    }

    Row {
        x: 20
        y: 300
        spacing: 12
        CheckboxCard { id: checkCard; text: "Check" }
        RadioCard { id: radioA; text: "A"; checked: true }
        RadioCard { id: radioB; text: "B" }
        SwitchCard { id: switchCard; text: "Switch"; enabled: false }
    }

    CompoundTag { id: tag; x: 20; y: 450; leftText: "Owner"; text: "Jane"; removable: true }
    CompoundTag { id: roundTag; x: 300; y: 450; leftText: "Large"; text: "Round"; round: true; Blueprint.size: Blueprint.Large }
    SignalSpy { id: removedSpy; target: tag; signalName: "removed" }

    TestCase {
        name: "Cards"
        when: windowShown

        function test_cardListRows() {
            compare(first.__list, list)
            compare(switchRow.__list, list)
            // Rows take the list's width and a 47px minimum height.
            compare(first.width, list.width)
            compare(second.width, list.width)
            verify(first.height >= 47)
            compare(second.y, first.height)
        }

        function test_controlCardsToggle() {
            verify(!checkCard.checked)
            // Anywhere on the card toggles it, not only the indicator.
            mouseClick(checkCard, checkCard.width - 5, checkCard.height - 5)
            verify(checkCard.checked)
            keyClick(Qt.Key_Space)
            verify(!checkCard.checked)

            mouseClick(radioB)
            verify(radioB.checked)
            verify(!radioA.checked, "radio cards with the same parent are exclusive")

            mouseClick(switchCard)
            verify(!switchCard.checked, "a disabled card ignores clicks")

            verify(!switchRow.checked)
            mouseClick(switchRow)
            verify(switchRow.checked)
        }

        function test_compoundTag() {
            compare(tag.height, 20)
            compare(roundTag.height, 30)
            verify(tag.implicitWidth > 0)
            // The remove button is at the end of the right part.
            mouseClick(tag, tag.width - 6, tag.height / 2)
            compare(removedSpy.count, 1)
        }
    }
}
