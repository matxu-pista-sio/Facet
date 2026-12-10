// Reference page for @blueprintjs/datetime: DatePicker, DateRangePicker,
// TimePicker, DateInput and DateRangeInput, with forced day / button states.
import React from 'react';
import { DateInput, DatePicker, DateRangeInput, DateRangePicker, TimePicker } from '@blueprintjs/datetime';
import { Cell, P, Row, mount } from 'bp-harness';

const day = new Date(2026, 11, 10, 14, 35, 0);
const range = [new Date(2026, 11, 8), new Date(2026, 11, 17)];
const fmt = { formatDate: (d) => d.toLocaleDateString('en-US'), parseDate: (s) => new Date(s) };
// The 2nd week row, 3rd/4th cell: a plain day of the current month.
const DAY = 'tbody tr:nth-child(2) td:nth-child(3) button';
const SEL = '.rdp-day_selected';

function Page() {
  return (
    <>
      <Cell title="DatePicker">
        <P id="dp.basic">
          <DatePicker defaultValue={day} />
        </P>
      </Cell>
      <Cell title="DatePicker: actions bar, today">
        <P id="dp.actions">
          <DatePicker defaultValue={day} showActionsBar highlightCurrentDay />
        </P>
      </Cell>
      <Cell title="DatePicker: time precision">
        <P id="dp.time">
          <DatePicker defaultValue={day} timePrecision="minute" />
        </P>
      </Cell>
      <Cell title="DatePicker: shortcuts" span={2}>
        <P id="dp.shortcuts">
          <DatePicker defaultValue={day} shortcuts selectedShortcutIndex={0} />
        </P>
      </Cell>
      <Cell title="DatePicker: week numbers, min/max">
        <P id="dp.weeks">
          <DatePicker
            defaultValue={day}
            minDate={new Date(2026, 11, 5)}
            maxDate={new Date(2026, 11, 24)}
            dayPickerProps={{ showWeekNumber: true }}
          />
        </P>
      </Cell>
      <Cell title="Day states (states page)" span={3}>
        <Row label="day">
          {['rest', 'hover', 'active', 'focus'].map((s) => (
            <P key={s} id="day" s={s} t={DAY}>
              <DatePicker defaultValue={day} />
            </P>
          ))}
        </Row>
        <Row label="selected">
          {['hover', 'active', 'focus'].map((s) => (
            <P key={s} id="day.sel" s={s} t={SEL}>
              <DatePicker defaultValue={day} />
            </P>
          ))}
          <P id="nav.hover" s="hover" t="button.bp6-datepicker-nav-button-next">
            <DatePicker defaultValue={day} />
          </P>
        </Row>
      </Cell>
      <Cell title="DateRangePicker (contiguous, shortcuts)" span={3}>
        <P id="drp.basic">
          <DateRangePicker defaultValue={range} highlightCurrentDay />
        </P>
      </Cell>
      <Cell title="DateRangePicker states" span={3}>
        <Row label="middle hover">
          <P id="drp.mid.hover" s="hover" t=".rdp-day_range_middle">
            <DateRangePicker defaultValue={range} shortcuts={false} singleMonthOnly />
          </P>
          <P id="drp.single" >
            <DateRangePicker defaultValue={[new Date(2026, 11, 8), null]} shortcuts={false} singleMonthOnly />
          </P>
          <P id="drp.time">
            <DateRangePicker defaultValue={range} shortcuts={false} timePrecision="minute" />
          </P>
        </Row>
      </Cell>
      <Cell title="TimePicker">
        <Row label="minute">
          <P id="tp.minute"><TimePicker defaultValue={day} /></P>
        </Row>
        <Row label="second">
          <P id="tp.second"><TimePicker defaultValue={day} precision="second" /></P>
        </Row>
        <Row label="ms">
          <P id="tp.ms"><TimePicker defaultValue={day} precision="millisecond" /></P>
        </Row>
        <Row label="arrows">
          <P id="tp.arrows"><TimePicker defaultValue={day} showArrowButtons precision="second" /></P>
        </Row>
        <Row label="am/pm">
          <P id="tp.ampm"><TimePicker defaultValue={day} useAmPm showArrowButtons /></P>
        </Row>
        <Row label="disabled">
          <P id="tp.disabled"><TimePicker defaultValue={day} disabled /></P>
        </Row>
      </Cell>
      <Cell title="TimePicker states (states page)">
        <Row label="focus">
          <P id="tp.focus" s="focus" t="input.bp6-timepicker-hour"><TimePicker defaultValue={day} /></P>
        </Row>
        <Row label="arrow hv">
          <P id="tp.arrow.hover" s="hover" t=".bp6-timepicker-arrow-button"><TimePicker defaultValue={day} showArrowButtons /></P>
        </Row>
      </Cell>
      <Cell title="DateInput">
        <Row label="value">
          <P id="di.value"><DateInput defaultValue={day.toISOString()} /></P>
        </Row>
        <Row label="empty">
          <P id="di.empty"><DateInput /></P>
        </Row>
        <Row label="time">
          <P id="di.time"><DateInput defaultValue={day.toISOString()} timePrecision="minute" /></P>
        </Row>
        <Row label="invalid">
          <P id="di.invalid"><DateInput {...fmt} defaultValue="not a date" /></P>
        </Row>
        <Row label="range">
          <P id="dri"><DateRangeInput {...fmt} defaultValue={range} /></P>
        </Row>
      </Cell>
      <Cell title="DateInput (open)" span={2}>
        <P id="di.open" block>
          <DateInput defaultValue={day.toISOString()} popoverProps={{ isOpen: true, usePortal: false }} />
        </P>
        <div style={{ height: 300 }} />
      </Cell>
    </>
  );
}

mount(Page);
