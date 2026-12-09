// A small reference page that exercises the harness: buttons in forced
// states, a DatePicker, an open Select and a TagInput.
import React from 'react';
import { Button, MenuItem, TagInput } from '@blueprintjs/core';
import { DatePicker } from '@blueprintjs/datetime';
import { Select } from '@blueprintjs/select';
import { Cell, P, Row, mount } from 'bp-harness';

const films = ['The Shawshank Redemption', 'The Godfather', 'The Dark Knight'];

function Page() {
  return (
    <>
      <Cell title="Button states">
        <Row>
          {['rest', 'hover', 'active', 'focus'].map((s) => (
            <P key={s} id="btn.primary" s={s}>
              <Button intent="primary" text={s} />
            </P>
          ))}
        </Row>
      </Cell>
      <Cell title="DatePicker">
        <P id="datepicker">
          <DatePicker defaultValue={new Date(2026, 11, 10)} highlightCurrentDay />
        </P>
      </Cell>
      <Cell title="Select (open) and TagInput">
        <P id="select.open" block>
          <Select
            items={films}
            itemRenderer={(film, { handleClick, modifiers }) => (
              <MenuItem key={film} text={film} active={modifiers.active} onClick={handleClick} roleStructure="listoption" />
            )}
            onItemSelect={() => {}}
            popoverProps={{ isOpen: true, usePortal: false, minimal: true }}
          >
            <Button text={films[0]} endIcon="caret-down" />
          </Select>
        </P>
        <div style={{ height: 200 }} />
        <P id="taginput" block>
          <TagInput values={['Alpha', 'Beta']} leftIcon="user" placeholder="Add people" />
        </P>
      </Cell>
    </>
  );
}

mount(Page);
