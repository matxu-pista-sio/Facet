// Reference page for the Select family (@blueprintjs/select) and TagInput:
// the measurements behind docs/blueprint-spec.md section 39.
import React from 'react';
import { Button, MenuItem, TagInput } from '@blueprintjs/core';
import { MultiSelect, Omnibar, Select, Suggest } from '@blueprintjs/select';
import { Cell, P, Row, mount } from 'bp-harness';

const FILMS = [
  { rank: 1, title: 'The Shawshank Redemption', year: 1994 },
  { rank: 2, title: 'The Godfather', year: 1972 },
  { rank: 3, title: 'The Godfather: Part II', year: 1974 },
  { rank: 4, title: 'The Dark Knight', year: 2008 },
  { rank: 5, title: '12 Angry Men', year: 1957 },
  { rank: 6, title: "Schindler's List", year: 1993 },
];

const filterFilm = (query, film, _i, exactMatch) => {
  const normalizedTitle = film.title.toLowerCase();
  const normalizedQuery = query.toLowerCase();
  return exactMatch ? normalizedTitle === normalizedQuery
    : `${film.rank}. ${normalizedTitle} ${film.year}`.indexOf(normalizedQuery) >= 0;
};

const renderFilm = (selected) => (film, { handleClick, handleFocus, modifiers }) => {
  if (!modifiers.matchesPredicate) return null;
  return (
    <MenuItem
      active={modifiers.active}
      disabled={modifiers.disabled || film.rank === 5}
      key={film.rank}
      label={String(film.year)}
      onClick={handleClick}
      onFocus={handleFocus}
      roleStructure="listoption"
      text={`${film.rank}. ${film.title}`}
      selected={selected.includes(film.rank)}
    />
  );
};

const noResults = <MenuItem disabled text="No results." roleStructure="listoption" />;
const open = { isOpen: true, usePortal: false, minimal: true };
const createItem = (query, active, handleClick) => (
  <MenuItem icon="add" text={`Create "${query}"`} roleStructure="listoption" active={active} onClick={handleClick} shouldDismissPopover={false} />
);

function Page() {
  return (
    <>
      <Cell title="TagInput">
        <Row label="values">
          <P id="taginput" block style={{ width: 300 }}>
            <TagInput values={['Alpha', 'Beta', 'Gamma']} leftIcon="user" placeholder="Separate values with commas..."
              rightElement={<Button icon="cross" variant="minimal" />} onChange={() => {}} />
          </P>
        </Row>
        <Row label="empty">
          <P id="taginput.empty" block style={{ width: 300 }}>
            <TagInput values={[]} placeholder="Separate values with commas..." onChange={() => {}} />
          </P>
        </Row>
        <Row label="focus">
          <P id="taginput.focus" block style={{ width: 300 }} s="rest" add="bp6-active@.bp6-tag-input">
            <TagInput values={['Alpha']} onChange={() => {}} />
          </P>
        </Row>
        <Row label="primary">
          <P id="taginput.primary" block style={{ width: 300 }}>
            <TagInput values={['Alpha']} intent="primary" onChange={() => {}} />
          </P>
        </Row>
        <Row label="prim.focus">
          <P id="taginput.primary.focus" block style={{ width: 300 }} s="rest" add="bp6-active@.bp6-tag-input">
            <TagInput values={['Alpha']} intent="primary" onChange={() => {}} />
          </P>
        </Row>
        <Row label="large">
          <P id="taginput.large" block style={{ width: 300 }}>
            <TagInput values={['Alpha', 'Beta']} leftIcon="user" large rightElement={<Button icon="cross" variant="minimal" />} onChange={() => {}} />
          </P>
        </Row>
        <Row label="disabled">
          <P id="taginput.disabled" block style={{ width: 300 }}>
            <TagInput values={['Alpha']} disabled placeholder="Disabled" onChange={() => {}} />
          </P>
        </Row>
        <Row label="active tag">
          <P id="taginput.activetag" block style={{ width: 300 }} s="rest" add="bp6-active@.bp6-tag-input-values > .bp6-tag:nth-child(2)">
            <TagInput values={['Alpha', 'Beta']} onChange={() => {}} />
          </P>
        </Row>
        <Row label="minimal">
          <P id="taginput.minimal" block style={{ width: 300 }}>
            <TagInput values={['Alpha', 'Beta']} tagProps={{ minimal: true, intent: 'primary' }} onChange={() => {}} />
          </P>
        </Row>
        <Row label="wrap">
          <P id="taginput.wrap" block style={{ width: 240 }}>
            <TagInput values={['Alpha', 'Beta', 'Gamma', 'Delta', 'Epsilon']} leftIcon="user" onChange={() => {}} />
          </P>
        </Row>
      </Cell>
      <Cell title="Select (filterable, open)">
        <P id="select.target" s="rest">
          <Button text="The Godfather" endIcon="double-caret-vertical" />
        </P>
        <div style={{ height: 8 }} />
        <P id="select.open" block>
          <Select items={FILMS} itemPredicate={filterFilm} itemRenderer={renderFilm([2])} noResults={noResults}
            onItemSelect={() => {}} popoverProps={open} activeItem={FILMS[1]}>
            <Button text="The Godfather" endIcon="caret-down" />
          </Select>
        </P>
        <div style={{ height: 250 }} />
        <P id="select.arrow" block>
          <Select items={FILMS.slice(0, 2)} itemRenderer={renderFilm([])} onItemSelect={() => {}}
            popoverProps={{ isOpen: true, usePortal: false }} activeItem={FILMS[0]}>
            <Button text="Default popover" endIcon="caret-down" />
          </Select>
        </P>
        <div style={{ height: 160 }} />
      </Cell>
      <Cell title="Select (states)">
        <P id="select.nofilter" block>
          <Select items={FILMS.slice(0, 3)} filterable={false} itemRenderer={renderFilm([])} onItemSelect={() => {}}
            popoverProps={open} activeItem={FILMS[0]}>
            <Button text="Not filterable" endIcon="caret-down" />
          </Select>
        </P>
        <div style={{ height: 130 }} />
        <P id="select.empty" block>
          <Select items={FILMS} query="zzz" itemPredicate={filterFilm} itemRenderer={renderFilm([])} noResults={noResults}
            onItemSelect={() => {}} popoverProps={open}>
            <Button text="No results" endIcon="caret-down" />
          </Select>
        </P>
        <div style={{ height: 90 }} />
        <P id="select.create" block>
          <Select items={FILMS} query="Foo" itemPredicate={filterFilm} itemRenderer={renderFilm([])} noResults={noResults}
            createNewItemFromQuery={(q) => ({ rank: 99, title: q, year: 2026 })} createNewItemRenderer={createItem}
            onItemSelect={() => {}} popoverProps={open}>
            <Button text="Create" endIcon="caret-down" />
          </Select>
        </P>
        <div style={{ height: 90 }} />
      </Cell>
      <Cell title="Suggest (open)">
        <P id="suggest.open" block>
          <Suggest items={FILMS} query="the" itemPredicate={filterFilm} itemRenderer={renderFilm([])} noResults={noResults}
            inputValueRenderer={(f) => f.title} onItemSelect={() => {}} popoverProps={open} activeItem={FILMS[0]} />
        </P>
        <div style={{ height: 180 }} />
      </Cell>
      <Cell title="MultiSelect (open)" span={2}>
        <P id="multiselect.open" block style={{ width: 420 }}>
          <MultiSelect items={FILMS} itemPredicate={filterFilm} itemRenderer={renderFilm([1, 4])} noResults={noResults}
            selectedItems={[FILMS[0], FILMS[3]]} tagRenderer={(f) => f.title} onItemSelect={() => {}} onRemove={() => {}}
            onClear={() => {}} placeholder="Search..." popoverProps={open} activeItem={FILMS[1]} />
        </P>
        <div style={{ height: 230 }} />
      </Cell>
      <Cell title="Omnibar (open)" span={3}>
        {/* the omnibar sits at top: 20vh of the viewport; pin it inside this box instead */}
        <style>{'.bp6-omnibar { top: 60px !important; }'}</style>
        <div style={{ position: 'relative', height: 420, transform: 'translateZ(0)', overflow: 'hidden' }}>
          <P id="omnibar" block>
            <Omnibar isOpen items={FILMS} query="god" itemPredicate={filterFilm} itemRenderer={renderFilm([])} noResults={noResults}
              onItemSelect={() => {}} onClose={() => {}} overlayProps={{ usePortal: false }} activeItem={FILMS[1]} />
          </P>
        </div>
      </Cell>
    </>
  );
}

mount(Page);
