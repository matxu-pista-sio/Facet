// antd 6.7.2 reference page for docs/ant-spec.md §12: Select multiple / tags,
// dropdown rows, AutoComplete, Cascader, Switch inner content, Slider marks.
// Exports Gallery and States like gallery.jsx. To render it, copy build.jsx
// and patch.cjs next to a copy of this file named gallery.jsx, then follow
// run.sh's build, probe and shots steps on that directory.
import React from 'react';
import { AutoComplete, Cascader, Select, Slider, Switch } from 'antd';
import { CheckOutlined, CloseOutlined, SmileOutlined } from '@ant-design/icons';

export const Cell = ({ title, span = 1, children, style }) => (
  <section className={`cell span${span}`} style={style}>
    <div className="lbl">{title}</div>
    {children}
  </section>
);
export const Row = ({ label, children, style }) => (
  <div className="row" style={style}>
    {label ? <span className="rl">{label}</span> : null}
    {children}
  </div>
);
export const P = ({ id, s, t, add, children, block, style }) => (
  <div className={block ? 'smp blk' : 'smp'} data-p={id} data-s={s} data-t={t} data-add={add} style={style}>
    {children}
  </div>
);

const people = [
  { value: 'jack', label: 'Jack' },
  { value: 'lucy', label: 'Lucy' },
  { value: 'tom', label: 'Tom (disabled)', disabled: true },
  { value: 'yiminghe', label: 'Yiminghe' },
  { value: 'amy', label: 'Amy' },
];
const grouped = [
  { label: 'Manager', options: [{ value: 'jack', label: 'Jack' }, { value: 'lucy', label: 'Lucy' }] },
  { label: 'Engineer', options: [{ value: 'chloe', label: 'Chloe' }, { value: 'amy', label: 'Amy' }] },
];
const many = 'a10 b11 c12 d13 e14 f15 g16 h17 i18 j19 k20'.split(' ').map((v) => ({ value: v, label: v }));
const residences = [
  {
    value: 'zhejiang', label: 'Zhejiang',
    children: [{ value: 'hangzhou', label: 'Hangzhou', children: [{ value: 'xihu', label: 'West Lake' }, { value: 'xiasha', label: 'Xia Sha', disabled: true }] }],
  },
  {
    value: 'jiangsu', label: 'Jiangsu',
    children: [{ value: 'nanjing', label: 'Nanjing', children: [{ value: 'zhonghuamen', label: 'Zhong Hua Men' }] }],
  },
  { value: 'disabled', label: 'Disabled', disabled: true },
];
const acOptions = [{ value: 'Burns Bay Road' }, { value: 'Downing Street' }, { value: 'Wall Street' }];
const marks = { 0: '0°C', 26: '26°C', 37: '37°C', 100: { style: { color: '#f50' }, label: <strong>100°C</strong> } };
const Open = Select._InternalPanelDoNotUseOrYouWillBeFired;
const AcOpen = AutoComplete._InternalPanelDoNotUseOrYouWillBeFired;
const CascOpen = Cascader._InternalPanelDoNotUseOrYouWillBeFired;

export function Gallery() {
  return (
    <div className="page">
      <Cell title="Select multiple · closed" span={2}>
        <Row>
          <P id="m.basic"><Select mode="multiple" defaultValue={['jack', 'lucy', 'amy']} style={{ width: 300 }} options={people} /></P>
          <P id="m.ph"><Select mode="multiple" placeholder="Please select" style={{ width: 200 }} options={people} /></P>
        </Row>
        <Row>
          <P id="m.sm"><Select mode="multiple" size="small" defaultValue={['jack', 'lucy']} style={{ width: 200 }} options={people} /></P>
          <P id="m.lg"><Select mode="multiple" size="large" defaultValue={['jack', 'lucy']} style={{ width: 220 }} options={people} /></P>
        </Row>
        <Row>
          <P id="m.dis"><Select mode="multiple" disabled defaultValue={['jack', 'lucy']} style={{ width: 200 }} options={people} /></P>
          <P id="m.filled"><Select mode="multiple" variant="filled" defaultValue={['jack', 'lucy']} style={{ width: 200 }} options={people} /></P>
        </Row>
        <Row>
          <P id="m.borderless"><Select mode="multiple" variant="borderless" defaultValue={['jack', 'lucy']} style={{ width: 200 }} options={people} /></P>
          <P id="m.underlined"><Select mode="multiple" variant="underlined" defaultValue={['jack', 'lucy']} style={{ width: 200 }} options={people} /></P>
        </Row>
        <Row>
          <P id="m.clear"><Select mode="multiple" allowClear defaultValue={['jack', 'lucy']} style={{ width: 200 }} options={people} /></P>
          <P id="m.maxtag"><Select mode="multiple" maxTagCount={2} defaultValue={['jack', 'lucy', 'amy', 'yiminghe']} style={{ width: 300 }} options={people} /></P>
        </Row>
        <Row>
          <P id="m.wrap"><Select mode="multiple" defaultValue={many.slice(0, 9).map((o) => o.value)} style={{ width: 260 }} options={many} /></P>
          <P id="m.tags"><Select mode="tags" defaultValue={['a10', 'custom']} style={{ width: 200 }} options={many} /></P>
        </Row>
        <Row>
          <P id="m.status"><Select mode="multiple" status="error" defaultValue={['jack']} style={{ width: 200 }} options={people} /></P>
          <P id="m.loading"><Select mode="multiple" loading defaultValue={['jack']} style={{ width: 200 }} options={people} /></P>
          <P id="s.loading"><Select loading defaultValue="jack" style={{ width: 140 }} options={people} /></P>
        </Row>
      </Cell>
      <Cell title="Select open dropdowns">
        <P id="m.open" style={{ width: 260 }}>
          <Open open mode="multiple" defaultValue={['jack', 'amy']} style={{ width: 260 }} options={people} />
        </P>
        <div style={{ height: 230 }} />
        <P id="g.open" style={{ width: 200 }}>
          <Open open defaultValue="lucy" style={{ width: 200 }} options={grouped} />
        </P>
        <div style={{ height: 210 }} />
      </Cell>
      <Cell title="Select search / not found">
        <P id="s.search" style={{ width: 200 }}>
          <Open open showSearch searchValue="a" defaultValue="lucy" style={{ width: 200 }} options={people} />
        </P>
        <div style={{ height: 160 }} />
        <P id="s.empty" style={{ width: 200 }}>
          <Open open showSearch searchValue="zzz" style={{ width: 200 }} options={people} />
        </P>
        <div style={{ height: 140 }} />
        <P id="m.search" style={{ width: 240 }}>
          <Open open mode="multiple" searchValue="lu" defaultValue={['jack']} style={{ width: 240 }} options={people} />
        </P>
        <div style={{ height: 100 }} />
      </Cell>
      <Cell title="AutoComplete">
        <Row>
          <P id="ac.closed"><AutoComplete placeholder="input here" style={{ width: 200 }} options={acOptions} /></P>
        </Row>
        <P id="ac.open" style={{ width: 200 }}>
          <AcOpen open defaultValue="Wall" style={{ width: 200 }} options={acOptions} />
        </P>
        <div style={{ height: 130 }} />
        <Row>
          <P id="ac.clear"><AutoComplete allowClear defaultValue="Downing Street" style={{ width: 200 }} options={acOptions} /></P>
        </Row>
      </Cell>
      <Cell title="Cascader" span={2}>
        <Row>
          <P id="c.closed"><Cascader defaultValue={['zhejiang', 'hangzhou', 'xihu']} style={{ width: 260 }} options={residences} /></P>
          <P id="c.ph"><Cascader placeholder="Please select" style={{ width: 200 }} options={residences} /></P>
          <P id="c.sm"><Cascader size="small" defaultValue={['zhejiang', 'hangzhou']} style={{ width: 200 }} options={residences} /></P>
        </Row>
        <P id="c.open" style={{ width: 260 }}>
          <CascOpen open defaultValue={['zhejiang', 'hangzhou', 'xihu']} style={{ width: 260 }} options={residences} />
        </P>
        <div style={{ height: 200 }} />
      </Cell>
      <Cell title="Switch inner content">
        <Row>
          <P id="sw.on"><Switch checkedChildren="ON" unCheckedChildren="OFF" defaultChecked /></P>
          <P id="sw.off"><Switch checkedChildren="ON" unCheckedChildren="OFF" /></P>
          <P id="sw.cn"><Switch checkedChildren="开启" unCheckedChildren="关闭" defaultChecked /></P>
          <P id="sw.num"><Switch checkedChildren="1" unCheckedChildren="0" /></P>
        </Row>
        <Row>
          <P id="sw.icon"><Switch checkedChildren={<CheckOutlined />} unCheckedChildren={<CloseOutlined />} defaultChecked /></P>
          <P id="sw.icon.off"><Switch checkedChildren={<CheckOutlined />} unCheckedChildren={<CloseOutlined />} /></P>
          <P id="sw.sm"><Switch size="small" checkedChildren="ON" unCheckedChildren="OFF" defaultChecked /></P>
          <P id="sw.sm.off"><Switch size="small" checkedChildren="ON" unCheckedChildren="OFF" /></P>
          <P id="sw.long"><Switch checkedChildren="Notifications" unCheckedChildren="Off" defaultChecked /></P>
        </Row>
      </Cell>
      <Cell title="Slider marks" span={2}>
        <P id="sl.marks" block style={{ marginBottom: 24 }}><Slider marks={marks} defaultValue={37} tooltip={{ open: false }} /></P>
        <P id="sl.range" block style={{ marginBottom: 24 }}><Slider range marks={marks} defaultValue={[26, 37]} tooltip={{ open: false }} /></P>
        <P id="sl.notincl" block style={{ marginBottom: 24 }}><Slider marks={marks} included={false} defaultValue={37} tooltip={{ open: false }} /></P>
        <P id="sl.stepnull" block style={{ marginBottom: 24 }}><Slider marks={marks} step={null} defaultValue={37} tooltip={{ open: false }} /></P>
        <P id="sl.dots" block style={{ marginBottom: 24 }}><Slider dots step={10} defaultValue={30} tooltip={{ open: false }} /></P>
        <P id="sl.dis" block style={{ marginBottom: 24 }}><Slider marks={marks} disabled defaultValue={37} tooltip={{ open: false }} /></P>
      </Cell>
      <Cell title="Slider vertical marks">
        <Row>
          <P id="sl.vert" style={{ height: 300 }}><div style={{ height: 300 }}><Slider vertical marks={marks} defaultValue={37} tooltip={{ open: false }} /></div></P>
          <P id="sl.vrange" style={{ height: 300 }}><div style={{ height: 300 }}><Slider vertical range step={10} defaultValue={[20, 50]} tooltip={{ open: false }} /></div></P>
        </Row>
      </Cell>
    </div>
  );
}

// ---------------------------------------------------------------- states page
const ST4 = ['rest', 'hover', 'focus', 'disabled'];
const NAV = ['rest', 'hover', 'active', 'focus'];
const SRow = ({ label, states, render, id, t, add }) => (
  <div className="srow">
    <span className="rl">{label}</span>
    {states.map((s) => (
      <div className="scell" key={s}>
        <P id={id} s={s} t={t} add={typeof add === 'function' ? add(s) : add}>{render(s === 'disabled', s)}</P>
      </div>
    ))}
  </div>
);
const Head = ({ states }) => (
  <div className="srow head"><span className="rl" />{states.map((s) => <div className="scell" key={s}>{s}</div>)}</div>
);
const focusAdd = (cls, sel) => (s) => (s === 'focus' ? `${cls}@${sel}` : undefined);

export function States() {
  const selFocus = focusAdd('ant-select-focused', '.ant-select');
  const cascFocus = focusAdd('ant-select-focused', '.ant-select');
  return (
    <div className="page states">
      <Cell title="Select multiple / clear / tag remove (forced)" span={3}>
        <Head states={ST4} />
        <SRow label="multiple" id="st.m" t=".ant-select" add={selFocus} states={ST4} render={(d) => <Select mode="multiple" defaultValue={['jack', 'lucy']} options={people} disabled={d} style={{ width: 180 }} />} />
        <SRow label="multiple clear" id="st.m.clear" t=".ant-select" add={selFocus} states={ST4} render={(d) => <Select mode="multiple" allowClear defaultValue={['jack', 'lucy']} options={people} disabled={d} style={{ width: 180 }} />} />
        <SRow label="tag remove" id="st.m.rm" t=".ant-select-selection-item-remove" states={NAV} render={() => <Select mode="multiple" defaultValue={['jack']} options={people} style={{ width: 180 }} />} />
        <SRow label="clear icon" id="st.s.clear" t=".ant-select-clear" states={NAV} render={() => <Select allowClear defaultValue="jack" options={people} style={{ width: 160 }} />} />
        <SRow label="cascader" id="st.c" t=".ant-select" add={cascFocus} states={ST4} render={(d) => <Cascader defaultValue={['zhejiang', 'hangzhou']} options={residences} disabled={d} style={{ width: 180 }} />} />
        <SRow label="autocomplete" id="st.ac" t=".ant-select" add={selFocus} states={ST4} render={(d) => <AutoComplete placeholder="input here" options={acOptions} disabled={d} style={{ width: 160 }} />} />
      </Cell>
      <Cell title="Dropdown option states (JS class ant-select-item-option-active)" span={3}>
        <Row>
          <P id="st.opt" style={{ width: 220 }} add="ant-select-item-option-active@.ant-select-item-option:nth-child(2)">
            <Open open mode="multiple" defaultValue={['jack', 'lucy']} style={{ width: 220 }} options={people} />
          </P>
          <div style={{ width: 260 }} />
          <P id="st.casc" style={{ width: 260 }} s="hover" t=".ant-cascader-menu:nth-child(2) .ant-cascader-menu-item">
            <CascOpen open defaultValue={['zhejiang', 'hangzhou', 'xihu']} options={residences} style={{ width: 260 }} />
          </P>
        </Row>
        <div style={{ height: 220 }} />
      </Cell>
      <Cell title="Switch with text / slider marks (forced)" span={3}>
        <Head states={['rest', 'hover', 'active', 'focus', 'disabled']} />
        <SRow label="switch on" id="st.sw" t=".ant-switch" states={['rest', 'hover', 'active', 'focus', 'disabled']} render={(d) => <Switch checkedChildren="ON" unCheckedChildren="OFF" defaultChecked disabled={d} />} />
        <SRow label="switch off" id="st.sw.off" t=".ant-switch" states={['rest', 'hover', 'active', 'focus', 'disabled']} render={(d) => <Switch checkedChildren="ON" unCheckedChildren="OFF" disabled={d} />} />
        <SRow label="slider marks" id="st.sl" t=".ant-slider" states={['rest', 'hover', 'active', 'focus', 'disabled']} render={(d) => <div style={{ width: 150 }}><Slider marks={{ 0: '0', 50: '50', 100: '100' }} defaultValue={50} disabled={d} tooltip={{ open: false }} /></div>} />
      </Cell>
    </div>
  );
}
