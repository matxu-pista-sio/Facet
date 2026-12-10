// Reference page for the Blueprint core components added in Facet section 40:
// EditableText, CompoundTag, CardList, Checkbox/Radio/SwitchCard, PanelStack2,
// FileInput, the hotkeys dialog, MultistepDialog, plus Section (GroupBox) and
// a NumericInput / menu item / slider handle for the derived Qt controls.
import React from 'react';
import {
  Button, Card, CardList, CheckboxCard, CompoundTag, Dialog, DialogBody, DialogStep, EditableText, FileInput, H1,
  Hotkey, Hotkeys, Menu, MenuItem, MultistepDialog, PanelStack2, RadioCard, RadioGroup, Section, SectionCard,
  SwitchCard,
} from '@blueprintjs/core';
import { Cell, P, Row, mount } from 'bp-harness';

const intents = ['none', 'primary', 'success', 'warning', 'danger'];
const states = ['rest', 'hover', 'active', 'focus'];

const Panel = ({ text }) => <div style={{ padding: 16 }}>{text}</div>;
const stack = [
  { title: 'Settings', renderPanel: () => <Panel text="Root panel" /> },
  { title: 'Network', renderPanel: () => <Panel text="Second panel" /> },
];

function Page() {
  return (
    <>
      <Cell title="EditableText" span={2}>
        <Row label="states">
          {['rest', 'hover'].map((s) => (
            <P key={s} id="et.default" s={s}>
              <EditableText defaultValue="Click to edit" />
            </P>
          ))}
          <P id="et.editing">
            <EditableText defaultValue="Editing" isEditing />
          </P>
          <P id="et.placeholder">
            <EditableText placeholder="Edit title..." />
          </P>
          <P id="et.disabled">
            <EditableText defaultValue="Disabled" disabled />
          </P>
        </Row>
        <Row label="intents">
          {intents.slice(1).map((i) => (
            <P key={i} id={'et.' + i} s="hover">
              <EditableText defaultValue={i} intent={i} />
            </P>
          ))}
          {intents.slice(1).map((i) => (
            <P key={'e' + i} id={'et.editing.' + i}>
              <EditableText defaultValue={i} intent={i} isEditing />
            </P>
          ))}
        </Row>
        <Row label="multiline">
          <P id="et.multiline" block style={{ width: 300 }}>
            <EditableText multiline minLines={3} maxLines={12} defaultValue="Multiline text that wraps onto several lines when it is long enough." />
          </P>
          <P id="et.multiline.editing" block style={{ width: 300 }}>
            <EditableText multiline minLines={3} maxLines={12} isEditing defaultValue="Editing multiline" />
          </P>
        </Row>
        <Row label="heading">
          <P id="et.h1">
            <H1><EditableText defaultValue="Heading" /></H1>
          </P>
        </Row>
      </Cell>

      <Cell title="CompoundTag">
        <Row label="intents">
          {intents.map((i) => (
            <P key={i} id={'ctag.' + i}>
              <CompoundTag leftContent="Left" intent={i}>Right</CompoundTag>
            </P>
          ))}
        </Row>
        <Row label="minimal">
          {intents.map((i) => (
            <P key={i} id={'ctag.minimal.' + i}>
              <CompoundTag leftContent="Left" intent={i} minimal>Right</CompoundTag>
            </P>
          ))}
        </Row>
        <Row label="interactive">
          {states.map((s) => (
            <P key={s} id="ctag.interactive" s={s} t=".bp6-compound-tag">
              <CompoundTag leftContent="Left" interactive>{s}</CompoundTag>
            </P>
          ))}
          {states.map((s) => (
            <P key={'m' + s} id="ctag.interactive.minimal" s={s} t=".bp6-compound-tag">
              <CompoundTag leftContent="Left" interactive minimal intent="primary">{s}</CompoundTag>
            </P>
          ))}
        </Row>
        <Row label="intents">
          {intents.slice(1).map((i) => ['hover', 'active'].map((s) => (
            <P key={i + s} id={'ctag.interactive.' + i} s={s} t=".bp6-compound-tag">
              <CompoundTag leftContent="Left" interactive intent={i}>{s}</CompoundTag>
            </P>
          )))}
          {['rest', 'hover', 'active'].map((s) => (
            <P key={'mn' + s} id="ctag.interactive.minimal.none" s={s} t=".bp6-compound-tag">
              <CompoundTag leftContent="Left" interactive minimal>{s}</CompoundTag>
            </P>
          ))}
        </Row>
        <Row label="shapes">
          <P id="ctag.round"><CompoundTag leftContent="Round" round>Tag</CompoundTag></P>
          <P id="ctag.large"><CompoundTag leftContent="Large" large icon="user">Tag</CompoundTag></P>
          <P id="ctag.large.round"><CompoundTag leftContent="Large" large round>Round</CompoundTag></P>
          <P id="ctag.removable"><CompoundTag leftContent="Rem" onRemove={() => {}} endIcon="star">Tag</CompoundTag></P>
          <P id="ctag.large.removable"><CompoundTag leftContent="Rem" large onRemove={() => {}}>Tag</CompoundTag></P>
          <P id="ctag.icons"><CompoundTag leftContent="Icons" icon="tag" endIcon="caret-down">Tag</CompoundTag></P>
        </Row>
      </Cell>

      <Cell title="CardList">
        <P id="cardlist.bordered" block>
          <CardList>
            <Card>First row</Card>
            {states.map((s) => (
              <Card key={s} interactive>{s}</Card>
            ))}
            <Card selected>Selected</Card>
          </CardList>
        </P>
        <div style={{ height: 12 }} />
        {['rest', 'hover', 'active'].map((s) => (
          <P key={s} id="cardlist.row" s={s} t=".bp6-card-list > .bp6-card" block>
            <CardList><Card interactive>Interactive {s}</Card></CardList>
          </P>
        ))}
        <div style={{ height: 12 }} />
        <P id="cardlist.compact" block>
          <CardList compact>
            <Card>Compact one</Card>
            <Card>Compact two</Card>
          </CardList>
        </P>
        <div style={{ height: 12 }} />
        <P id="cardlist.unbordered" block>
          <CardList bordered={false}>
            <Card>Unbordered one</Card>
            <Card>Unbordered two</Card>
          </CardList>
        </P>
      </Cell>

      <Cell title="Control cards" span={2}>
        <Row>
          {['rest', 'hover', 'active', 'focus'].map((s) => (
            <P key={s} id="ccard.checkbox" s={s} t={s === 'focus' ? 'input' : '.bp6-card'}>
              <CheckboxCard label={'Checkbox ' + s} />
            </P>
          ))}
          <P id="ccard.checkbox.checked"><CheckboxCard label="Checked" defaultChecked /></P>
          <P id="ccard.checkbox.checked.noselect"><CheckboxCard label="Not selected" defaultChecked showAsSelectedWhenChecked={false} /></P>
        </Row>
        <Row>
          <P id="ccard.switch"><SwitchCard label="Switch" /></P>
          <P id="ccard.switch.checked"><SwitchCard label="Switch on" defaultChecked /></P>
          <P id="ccard.switch.left"><SwitchCard label="Left" alignIndicator="left" /></P>
          <P id="ccard.switch.compact"><SwitchCard label="Compact" compact /></P>
          <P id="ccard.switch.disabled"><SwitchCard label="Disabled" disabled /></P>
        </Row>
        <Row>
          <RadioGroup selectedValue="a" onChange={() => {}}>
            <P id="ccard.radio.checked"><RadioCard label="Radio A" value="a" /></P>
            <P id="ccard.radio"><RadioCard label="Radio B" value="b" /></P>
          </RadioGroup>
        </Row>
        <Row>
          <P id="ccard.inlist" block style={{ width: 320 }}>
            <CardList>
              <SwitchCard label="In a CardList" />
              <SwitchCard label="Checked in list" defaultChecked />
            </CardList>
          </P>
          <P id="ccard.inlist.compact" block style={{ width: 320 }}>
            <CardList compact>
              <CheckboxCard label="Compact list" />
            </CardList>
          </P>
        </Row>
      </Cell>

      <Cell title="PanelStack2">
        <P id="panelstack" block>
          <PanelStack2 stack={stack} onClose={() => {}} onOpen={() => {}} className="ps-demo" />
        </P>
        <style>{'.ps-demo { height: 160px; width: 320px; border: 1px solid rgba(17,20,24,.15); }'
          + ' .cell .bp6-overlay, .cell .bp6-overlay-content { position: relative !important; inset: auto !important; }'
          + ' .cell .bp6-dialog-container { min-height: 0 !important; }'}</style>
      </Cell>

      <Cell title="FileInput" span={2}>
        <Row>
          {['rest', 'hover', 'active', 'focus'].map((s) => (
            <P key={s} id="fileinput" s={s} t={s === 'focus' ? 'input' : '.bp6-file-upload-input'}>
              <FileInput text="Choose file..." />
            </P>
          ))}
        </Row>
        <Row>
          <P id="fileinput.selected"><FileInput text="report.pdf" hasSelection /></P>
          <P id="fileinput.custom"><FileInput text="Choose..." buttonText="Upload" /></P>
          <P id="fileinput.disabled"><FileInput text="Disabled" disabled /></P>
        </Row>
        <Row>
          <P id="fileinput.small"><FileInput text="Small" small /></P>
          <P id="fileinput.large"><FileInput text="Large" large /></P>
          <P id="fileinput.fill" block style={{ width: 360 }}><FileInput text="Fill" fill /></P>
        </Row>
      </Cell>

      <Cell title="Section (GroupBox)">
        <P id="section" block>
          <Section title="Group title">
            <SectionCard>Body</SectionCard>
          </Section>
        </P>
        <div style={{ height: 12 }} />
        <P id="section.compact" block>
          <Section title="Compact" compact>
            <SectionCard>Body</SectionCard>
          </Section>
        </P>
        <div style={{ height: 12 }} />
        <P id="menu" block>
          <Menu>
            <MenuItem text="Menu item" icon="document" />
            <MenuItem text="Active" active />
          </Menu>
        </P>
      </Cell>

      <Cell title="Hotkeys dialog" span={2}>
        <P id="hotkeys" block>
          <Dialog className="bp6-hotkey-dialog" usePortal={false} isOpen hasBackdrop={false} autoFocus={false} enforceFocus={false} title="Keyboard shortcuts" style={{ margin: 0 }}>
            <DialogBody>
              <Hotkeys>
                <Hotkey global combo="shift + ?" label="Open this dialog" />
                <Hotkey global group="Global" combo="mod + k" label="Search" />
                <Hotkey group="Editor" combo="mod + s" label="Save" />
                <Hotkey group="Editor" combo="mod + shift + z" label="Redo" />
              </Hotkeys>
            </DialogBody>
          </Dialog>
        </P>
      </Cell>

      <Cell title="MultistepDialog" span={3}>
        <P id="multistep" block>
          <MultistepDialog usePortal={false} isOpen hasBackdrop={false} autoFocus={false} enforceFocus={false} title="Multistep dialog" initialStepIndex={1} style={{ margin: 0 }}>
            <DialogStep id="select" title="Select" panel={<DialogBody>First step</DialogBody>} />
            <DialogStep id="confirm" title="Confirm" panel={<DialogBody>Second step</DialogBody>} />
            <DialogStep id="done" title="Done" panel={<DialogBody>Third step</DialogBody>} />
          </MultistepDialog>
        </P>
      </Cell>
    </>
  );
}

mount(Page);
