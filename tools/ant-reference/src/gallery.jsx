// Gallery (all components, representative states) and States (forced :hover/:active/:focus-visible)
// pages for antd 6. Rendered with react-dom/server by build.jsx; <P> wrappers mark probe samples.
import React from 'react';
import {
  Alert, Avatar, Badge, Breadcrumb, Button, Card, Checkbox, Collapse, Descriptions, Divider, Drawer,
  Dropdown, Empty, FloatButton, Form, Input, InputNumber, Layout, List, Menu, Modal, Pagination,
  Popconfirm, Popover, Progress, Radio, Rate, Result, Segmented, Select, Skeleton, Slider, Space, Spin,
  Splitter, Statistic, Steps, Switch, Table, Tabs, Tag, Timeline, Tooltip, Tree, Typography, message,
  notification,
} from 'antd';
import {
  AppstoreOutlined, CheckCircleOutlined, ClockCircleOutlined, CloseCircleOutlined,
  CommentOutlined, CustomerServiceOutlined, DeleteOutlined, DesktopOutlined, DownloadOutlined,
  EditOutlined, EllipsisOutlined, ExclamationCircleOutlined, FileOutlined, HeartOutlined, HomeOutlined,
  InfoCircleOutlined, LikeOutlined, MailOutlined, PieChartOutlined,
  PlusOutlined, QuestionCircleOutlined, SearchOutlined, SettingOutlined,
  SyncOutlined, TeamOutlined, UserOutlined, BarsOutlined, AppstoreAddOutlined,
} from '@ant-design/icons';

const { Title, Text, Link, Paragraph } = Typography;

// ---------------------------------------------------------------- helpers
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
// probe wrapper: data-p = probe id, data-s = forced state, data-t = target selector,
// data-add = "class list@selector" extra (JS-state) classes to add
export const P = ({ id, s, t, add, children, block, style }) => (
  <div className={block ? 'smp blk' : 'smp'} data-p={id} data-s={s} data-t={t} data-add={add} style={style}>
    {children}
  </div>
);

const menuItems = [
  { key: 'mail', icon: <MailOutlined />, label: 'Navigation One' },
  { key: 'app', icon: <AppstoreOutlined />, label: 'Navigation Two' },
  { key: 'dis', icon: <SettingOutlined />, label: 'Disabled', disabled: true },
  {
    key: 'sub1', icon: <SettingOutlined />, label: 'Submenu',
    children: [
      { type: 'group', label: 'Item 1', children: [{ key: 'g1', label: 'Option 1' }, { key: 'g2', label: 'Option 2' }] },
    ],
  },
];
const inlineItems = [
  { key: '1', icon: <PieChartOutlined />, label: 'Option 1' },
  { key: '2', icon: <DesktopOutlined />, label: 'Option 2' },
  {
    key: 'sub1', icon: <UserOutlined />, label: 'User',
    children: [{ key: '3', label: 'Tom' }, { key: '4', label: 'Bill' }, { key: '5', label: 'Alex' }],
  },
  { key: 'sub2', icon: <TeamOutlined />, label: 'Team', children: [{ key: '6', label: 'Team 1' }] },
  { type: 'divider' },
  { key: '9', icon: <FileOutlined />, label: 'Files', danger: true },
];
const dropdownItems = [
  { key: '1', type: 'group', label: 'Group title', children: [
    { key: '1-1', label: '1st menu item', icon: <UserOutlined /> },
    { key: '1-2', label: '2nd menu item', extra: '⌘P' },
  ] },
  { key: '2', label: 'Selected item' },
  { key: '3', label: 'Disabled item', disabled: true },
  { type: 'divider' },
  { key: '4', label: 'Sub menu', children: [{ key: '4-1', label: '3rd menu item' }] },
  { key: '5', label: 'Danger item', danger: true, icon: <DeleteOutlined /> },
];
const selectOptions = [
  { value: 'jack', label: 'Jack' },
  { value: 'lucy', label: 'Lucy' },
  { value: 'tom', label: 'Tom (disabled)', disabled: true },
  { label: 'Group', options: [{ value: 'yiminghe', label: 'Yiminghe' }, { value: 'amy', label: 'Amy' }] },
];
const treeData = [
  {
    title: 'parent 1', key: '0-0', children: [
      { title: 'parent 1-0', key: '0-0-0', disabled: true, children: [
        { title: 'leaf', key: '0-0-0-0', disableCheckbox: true }, { title: 'leaf', key: '0-0-0-1' }] },
      { title: 'parent 1-1', key: '0-0-1', children: [{ title: 'sss', key: '0-0-1-0' }] },
      { title: 'leaf selected', key: '0-0-2' },
    ],
  },
];
const tableColumns = [
  { title: 'Name', dataIndex: 'name', sorter: (a, b) => a.name.localeCompare(b.name), defaultSortOrder: 'ascend' },
  { title: 'Age', dataIndex: 'age', sorter: (a, b) => a.age - b.age },
  { title: 'Address', dataIndex: 'address', filters: [{ text: 'London', value: 'London' }], onFilter: () => true },
  { title: 'Tags', dataIndex: 'tag', render: (v) => <Tag color={v === 'loser' ? 'volcano' : 'green'}>{v.toUpperCase()}</Tag> },
];
const tableData = [
  { key: '1', name: 'Edward King', age: 32, address: 'London, Park Lane no. 0', tag: 'nice' },
  { key: '2', name: 'Jim Green', age: 42, address: 'London, Park Lane no. 1', tag: 'loser' },
  { key: '3', name: 'Joe Black', age: 28, address: 'Sydney No. 1 Lake Park', tag: 'cool' },
];
const PRESETS = ['magenta', 'red', 'volcano', 'orange', 'gold', 'lime', 'green', 'cyan', 'blue', 'geekblue', 'purple', 'pink', 'yellow'];
// ghost buttons are meant for coloured backgrounds; antd's own demo uses this strip in both themes
const GHOST_BG = 'rgb(190, 200, 200)';

// ---------------------------------------------------------------- gallery
export function Gallery({ dark }) {
  const strip = { background: GHOST_BG, padding: 8, borderRadius: 6 };
  return (
    <div className="page">
      <Cell title="Button · types / danger / ghost / disabled" span={3}>
        <Row label="type">
          <P id="g.btn.primary"><Button type="primary">Primary</Button></P>
          <P id="g.btn.default"><Button>Default</Button></P>
          <P id="g.btn.dashed"><Button type="dashed">Dashed</Button></P>
          <P id="g.btn.text"><Button type="text">Text</Button></P>
          <P id="g.btn.link"><Button type="link">Link</Button></P>
          <P id="g.btn.icon-start"><Button type="primary" icon={<SearchOutlined />}>Search</Button></P>
          <P id="g.btn.icon-end"><Button icon={<DownloadOutlined />} iconPlacement="end">Icon end</Button></P>
        </Row>
        <Row label="danger">
          <Button type="primary" danger>Primary</Button>
          <Button danger>Default</Button>
          <Button type="dashed" danger>Dashed</Button>
          <Button type="text" danger>Text</Button>
          <Button type="link" danger>Link</Button>
        </Row>
        <Row label="ghost">
          <div className="row" style={{ ...strip, margin: 0 }}>
            <Button type="primary" ghost>Primary</Button>
            <Button ghost>Default</Button>
            <Button type="dashed" ghost>Dashed</Button>
            <Button type="primary" danger ghost>Danger</Button>
          </div>
        </Row>
        <Row label="disabled">
          <Button type="primary" disabled>Primary</Button>
          <Button disabled>Default</Button>
          <Button type="dashed" disabled>Dashed</Button>
          <Button type="text" disabled>Text</Button>
          <Button type="link" disabled>Link</Button>
          <Button type="primary" danger disabled>Danger</Button>
        </Row>
        <Row label="variant">
          <Button color="default" variant="solid">Solid</Button>
          <Button color="default" variant="filled">Filled</Button>
          <Button color="primary" variant="filled">Filled</Button>
          <Button color="primary" variant="outlined">Outlined</Button>
          <Button color="danger" variant="filled">Filled</Button>
          <P id="g.btn.purple"><Button color="purple" variant="solid">Purple</Button></P>
          <Button color="cyan" variant="outlined">Cyan</Button>
          <Button color="pink" variant="dashed">Pink</Button>
        </Row>
      </Cell>

      <Cell title="Button · sizes / shapes / loading" span={3}>
        <Row label="size">
          <P id="g.btn.sm"><Button type="primary" size="small">Small</Button></P>
          <P id="g.btn.md"><Button type="primary">Middle</Button></P>
          <P id="g.btn.lg"><Button type="primary" size="large">Large</Button></P>
          <P id="g.btn.icon-text"><Button icon={<DownloadOutlined />}>Download</Button></P>
          <P id="g.btn.icon-text-sm"><Button size="small" icon={<DownloadOutlined />}>Small</Button></P>
          <P id="g.btn.icon-text-lg"><Button size="large" icon={<DownloadOutlined />}>Large</Button></P>
        </Row>
        <Row label="shape">
          <P id="g.btn.circle-sm"><Button shape="circle" size="small" icon={<SearchOutlined />} /></P>
          <P id="g.btn.circle"><Button type="primary" shape="circle" icon={<SearchOutlined />} /></P>
          <P id="g.btn.circle-lg"><Button shape="circle" size="large" icon={<SearchOutlined />} /></P>
          <P id="g.btn.circle-text"><Button shape="circle">A</Button></P>
          <P id="g.btn.round"><Button type="primary" shape="round" icon={<DownloadOutlined />}>Round</Button></P>
          <P id="g.btn.round-sm"><Button size="small" shape="round">Round S</Button></P>
          <P id="g.btn.icononly"><Button icon={<SearchOutlined />} /></P>
          <P id="g.btn.icononly-sm"><Button size="small" icon={<SearchOutlined />} /></P>
          <P id="g.btn.icononly-lg"><Button size="large" icon={<SearchOutlined />} /></P>
          <Button type="text" icon={<EllipsisOutlined />} />
          <Button type="primary" block style={{ width: 160 }}>Block (160)</Button>
        </Row>
        <Row label="loading">
          <P id="g.btn.loading"><Button type="primary" loading>Loading</Button></P>
          <Button loading>Loading</Button>
          <P id="g.btn.loading-icon"><Button type="primary" loading icon={<SearchOutlined />} /></P>
          <Button size="small" loading>Small</Button>
          <Button size="large" type="primary" loading>Large</Button>
        </Row>
      </Cell>

      <Cell title="Input · variants / status / affixes" span={2}>
        <Row label="outlined">
          <P id="g.in.outlined"><Input placeholder="Outlined" style={{ width: 160 }} /></P>
          <P id="g.in.value"><Input defaultValue="With value" style={{ width: 160 }} /></P>
          <P id="g.in.disabled"><Input placeholder="Disabled" disabled style={{ width: 160 }} /></P>
        </Row>
        <Row label="variant">
          <P id="g.in.filled"><Input placeholder="Filled" variant="filled" style={{ width: 160 }} /></P>
          <P id="g.in.borderless"><Input placeholder="Borderless" variant="borderless" style={{ width: 160 }} /></P>
          <P id="g.in.underlined"><Input placeholder="Underlined" variant="underlined" style={{ width: 160 }} /></P>
        </Row>
        <Row label="status">
          <P id="g.in.error"><Input placeholder="Error" status="error" style={{ width: 160 }} /></P>
          <P id="g.in.warning"><Input placeholder="Warning" status="warning" style={{ width: 160 }} /></P>
          <Input placeholder="Error filled" status="error" variant="filled" style={{ width: 160 }} />
          <P id="g.in.error-prefix"><Input placeholder="Error" status="error" prefix={<ClockCircleOutlined />} style={{ width: 160 }} /></P>
        </Row>
        <Row label="affix">
          <P id="g.in.affix"><Input placeholder="Username" prefix={<UserOutlined />} suffix={<InfoCircleOutlined />} style={{ width: 200 }} /></P>
          <P id="g.in.clear"><Input defaultValue="Clearable" allowClear style={{ width: 160 }} /></P>
          <P id="g.in.count"><Input defaultValue="Hello" showCount maxLength={20} style={{ width: 160 }} /></P>
        </Row>
        <Row label="addon">
          <P id="g.in.addon"><Input addonBefore="http://" addonAfter=".com" defaultValue="mysite" style={{ width: 260 }} /></P>
          <P id="g.in.compact"><Space.Compact style={{ width: 260 }}><Space.Addon>https://</Space.Addon><Input defaultValue="compact" /><Button type="primary">Go</Button></Space.Compact></P>
        </Row>
        <Row label="search">
          <P id="g.in.search"><Input.Search placeholder="Search" style={{ width: 200 }} /></P>
          <P id="g.in.search-btn"><Input.Search placeholder="Enter button" enterButton="Search" style={{ width: 240 }} /></P>
          <Input.Search placeholder="Loading" loading enterButton style={{ width: 160 }} />
        </Row>
        <Row label="password">
          <P id="g.in.password"><Input.Password defaultValue="secret12" style={{ width: 160 }} /></P>
          <P id="g.in.sm"><Input size="small" placeholder="Small" style={{ width: 120 }} /></P>
          <P id="g.in.lg"><Input size="large" placeholder="Large" style={{ width: 140 }} /></P>
        </Row>
      </Cell>

      <Cell title="TextArea · InputNumber">
        <P id="g.ta" block><Input.TextArea rows={2} defaultValue="TextArea, two rows" /></P>
        <div style={{ height: 8 }} />
        <P id="g.ta.count" block><Input.TextArea rows={2} showCount maxLength={100} placeholder="showCount" /></P>
        <div style={{ height: 24 }} />
        <Row>
          <P id="g.inum"><InputNumber defaultValue={3} min={1} max={10} /></P>
          <P id="g.inum.filled"><InputNumber defaultValue={3} variant="filled" /></P>
          <InputNumber defaultValue={3} disabled />
        </Row>
        <Row>
          <P id="g.inum.sm"><InputNumber size="small" defaultValue={1} /></P>
          <P id="g.inum.lg"><InputNumber size="large" defaultValue={1} /></P>
          <P id="g.inum.prefix"><InputNumber prefix="¥" defaultValue={12} style={{ width: 100 }} /></P>
        </Row>
        <Row>
          <P id="g.inum.spinner"><InputNumber mode="spinner" defaultValue={5} style={{ width: 130 }} /></P>
          <InputNumber status="error" defaultValue={7} />
        </Row>
      </Cell>

      <Cell title="Select · closed / multiple / open dropdown" span={2}>
        <Row>
          <P id="g.sel"><Select defaultValue="lucy" style={{ width: 140 }} options={selectOptions} /></P>
          <P id="g.sel.ph"><Select placeholder="Placeholder" style={{ width: 140 }} options={selectOptions} /></P>
          <P id="g.sel.dis"><Select defaultValue="lucy" disabled style={{ width: 120 }} options={selectOptions} /></P>
          <P id="g.sel.filled"><Select defaultValue="lucy" variant="filled" style={{ width: 120 }} options={selectOptions} /></P>
        </Row>
        <Row>
          <P id="g.sel.sm"><Select size="small" defaultValue="jack" style={{ width: 100 }} options={selectOptions} /></P>
          <P id="g.sel.lg"><Select size="large" defaultValue="jack" style={{ width: 120 }} options={selectOptions} /></P>
          <Select defaultValue="jack" variant="borderless" style={{ width: 100 }} options={selectOptions} />
          <Select defaultValue="jack" status="error" style={{ width: 100 }} options={selectOptions} />
          <P id="g.sel.clear"><Select defaultValue="jack" allowClear style={{ width: 100 }} options={selectOptions} /></P>
        </Row>
        <Row>
          <P id="g.sel.multi"><Select mode="multiple" defaultValue={['jack', 'lucy', 'amy']} style={{ width: 300 }} options={selectOptions} /></P>
          <Select mode="multiple" placeholder="Multiple" style={{ width: 160 }} options={selectOptions} />
          <P id="g.sel.multi-sm"><Select mode="multiple" size="small" defaultValue={['jack']} style={{ width: 120 }} options={selectOptions} /></P>
        </Row>
        <div className="pp-row">
          <P id="g.sel.open" style={{ width: 200 }}>
            <Select._InternalPanelDoNotUseOrYouWillBeFired open defaultValue="lucy" style={{ width: 200 }} options={selectOptions} />
          </P>
          <P id="g.sel.open-multi" style={{ width: 240 }}>
            <Select._InternalPanelDoNotUseOrYouWillBeFired open mode="multiple" defaultValue={['jack', 'amy']} style={{ width: 240 }} options={selectOptions} />
          </P>
        </div>
      </Cell>

      <Cell title="Checkbox · Radio · Switch">
        <Row>
          <P id="g.cb"><Checkbox>Checkbox</Checkbox></P>
          <P id="g.cb.checked"><Checkbox checked>Checked</Checkbox></P>
          <P id="g.cb.ind"><Checkbox indeterminate>Indeterminate</Checkbox></P>
        </Row>
        <Row>
          <P id="g.cb.dis"><Checkbox disabled>Disabled</Checkbox></P>
          <P id="g.cb.dis-checked"><Checkbox disabled checked>Disabled</Checkbox></P>
          <P id="g.cb.dis-ind"><Checkbox disabled indeterminate>Ind.</Checkbox></P>
        </Row>
        <Row>
          <P id="g.radio"><Radio>Radio</Radio></P>
          <P id="g.radio.checked"><Radio checked>Checked</Radio></P>
          <P id="g.radio.dis"><Radio disabled>Disabled</Radio></P>
          <P id="g.radio.dis-checked"><Radio disabled checked>Dis.</Radio></P>
        </Row>
        <Row>
          <P id="g.rbtn"><Radio.Group optionType="button" defaultValue="b" options={['Apple', { label: 'Pear', value: 'b' }, 'Orange']} /></P>
        </Row>
        <Row>
          <P id="g.rbtn.solid"><Radio.Group optionType="button" buttonStyle="solid" defaultValue="b" options={['Apple', { label: 'Pear', value: 'b' }, { label: 'Kiwi', value: 'k', disabled: true }]} /></P>
        </Row>
        <Row>
          <P id="g.rbtn.sm"><Radio.Group size="small" optionType="button" defaultValue="a" options={[{ label: 'Small', value: 'a' }, 'B']} /></P>
          <P id="g.rbtn.lg"><Radio.Group size="large" optionType="button" defaultValue="a" options={[{ label: 'Large', value: 'a' }, 'B']} /></P>
        </Row>
        <Row>
          <P id="g.sw"><Switch /></P>
          <P id="g.sw.on"><Switch defaultChecked /></P>
          <P id="g.sw.dis"><Switch disabled /></P>
          <P id="g.sw.dis-on"><Switch disabled defaultChecked /></P>
          <P id="g.sw.loading"><Switch loading defaultChecked /></P>
          <P id="g.sw.loading-off"><Switch loading /></P>
        </Row>
        <Row>
          <P id="g.sw.sm"><Switch size="small" /></P>
          <P id="g.sw.sm-on"><Switch size="small" defaultChecked /></P>
          <P id="g.sw.sm-loading"><Switch size="small" loading defaultChecked /></P>
          <P id="g.sw.text"><Switch checkedChildren="ON" unCheckedChildren="OFF" defaultChecked /></P>
          <P id="g.sw.text-off"><Switch checkedChildren="ON" unCheckedChildren="OFF" /></P>
        </Row>
      </Cell>

      <Cell title="Slider · Rate · Segmented" span={2}>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', columnGap: 24 }}>
          <div>
            <P id="g.slider" block><Slider defaultValue={30} tooltip={{ open: false }} /></P>
            <P id="g.slider.range" block><Slider range defaultValue={[20, 50]} tooltip={{ open: false }} /></P>
            <P id="g.slider.dots" block><Slider defaultValue={40} step={20} dots tooltip={{ open: false }} /></P>
            <P id="g.slider.marks" block><Slider defaultValue={37} marks={{ 0: '0°C', 26: '26°C', 37: '37°C', 100: { style: { color: '#f50' }, label: <strong>100°C</strong> } }} tooltip={{ open: false }} /></P>
            <P id="g.slider.dis" block><Slider defaultValue={30} disabled tooltip={{ open: false }} /></P>
          </div>
          <div>
            <div className="row" style={{ alignItems: 'flex-end', height: 70 }}>
              <div style={{ position: 'relative', width: 120 }}>
                <P id="g.tooltip.slider"><Tooltip._InternalPanelDoNotUseOrYouWillBeFired title="30" /></P>
              </div>
            </div>
            <Row>
              <P id="g.rate"><Rate allowHalf defaultValue={2.5} /></P>
              <P id="g.rate.dis"><Rate disabled defaultValue={2} /></P>
            </Row>
            <Row>
              <P id="g.rate.sm"><Rate size="small" defaultValue={3} /></P>
              <Rate character={<HeartOutlined />} defaultValue={3} />
              <Rate character="A" allowHalf defaultValue={3.5} style={{ fontSize: 24 }} />
            </Row>
          </div>
        </div>
        <Row>
          <P id="g.seg"><Segmented options={['Daily', 'Weekly', 'Monthly', { label: 'Disabled', value: 'd', disabled: true }]} defaultValue="Weekly" /></P>
          <P id="g.seg.sm"><Segmented size="small" options={['Small', 'B', 'C']} /></P>
        </Row>
        <Row>
          <P id="g.seg.lg"><Segmented size="large" options={['Large', 'B']} /></P>
          <P id="g.seg.icon"><Segmented options={[{ value: 'List', icon: <BarsOutlined /> }, { value: 'Kanban', icon: <AppstoreOutlined /> }]} /></P>
          <P id="g.seg.round"><Segmented shape="round" options={[{ value: 'l', icon: <BarsOutlined /> }, { value: 'k', icon: <AppstoreAddOutlined /> }]} /></P>
          <Segmented options={['Block', 'Seg']} block style={{ width: 160 }} />
        </Row>
      </Cell>

      <Cell title="Progress" span={2}>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', columnGap: 24 }}>
          <div>
            <P id="g.prog" block><Progress percent={30} /></P>
            <P id="g.prog.active" block><Progress percent={50} status="active" /></P>
            <P id="g.prog.exc" block><Progress percent={70} status="exception" /></P>
            <P id="g.prog.ok" block><Progress percent={100} /></P>
            <P id="g.prog.noinfo" block><Progress percent={50} showInfo={false} /></P>
          </div>
          <div>
            <P id="g.prog.sm" block><Progress percent={30} size="small" /></P>
            <P id="g.prog.steps" block><Progress percent={60} steps={5} /></P>
            <P id="g.prog.steps-sm" block><Progress percent={100} steps={5} size="small" strokeColor="#52c41a" /></P>
            <P id="g.prog.success" block><Progress percent={60} success={{ percent: 30 }} /></P>
            <Progress percent={40} strokeLinecap="butt" />
          </div>
        </div>
        <Row style={{ gap: 16 }}>
          <P id="g.prog.circle"><Progress type="circle" percent={75} /></P>
          <P id="g.prog.circle-exc"><Progress type="circle" percent={70} status="exception" /></P>
          <P id="g.prog.circle-ok"><Progress type="circle" percent={100} /></P>
          <P id="g.prog.dash"><Progress type="dashboard" percent={75} /></P>
          <P id="g.prog.circle-sm"><Progress type="circle" percent={30} size="small" /></P>
          <P id="g.prog.circle-20"><Progress type="circle" percent={60} size={20} /></P>
        </Row>
      </Cell>

      <Cell title="Spin">
        <Row style={{ gap: 24 }}>
          <P id="g.spin.sm"><Spin size="small" /></P>
          <P id="g.spin"><Spin /></P>
          <P id="g.spin.lg"><Spin size="large" /></P>
        </Row>
        <P id="g.spin.nested" block>
          <Spin spinning description="Loading...">
            <Alert type="info" title="Alert message title" description="Further details about the context of this alert." />
          </Spin>
        </P>
        <div style={{ height: 8 }} />
        <Row><Spin indicator={<SyncOutlined spin />} /></Row>
      </Cell>

      <Cell title="Tooltip · Popover · Popconfirm · Dropdown" span={3}>
        <div className="pp-row" style={{ alignItems: 'flex-start' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <P id="g.tooltip"><Tooltip._InternalPanelDoNotUseOrYouWillBeFired title="Tooltip text" /></P>
            <P id="g.tooltip.bottom"><Tooltip._InternalPanelDoNotUseOrYouWillBeFired title="Placement bottom" placement="bottom" /></P>
            <P id="g.tooltip.pink"><Tooltip._InternalPanelDoNotUseOrYouWillBeFired title="Preset pink" color="pink" /></P>
            <Tooltip._InternalPanelDoNotUseOrYouWillBeFired title="Custom #108ee9" color="#108ee9" />
          </div>
          <P id="g.popover"><Popover._InternalPanelDoNotUseOrYouWillBeFired title="Title" content={<div><p style={{ margin: 0 }}>Content of the popover</p><p style={{ margin: 0 }}>Second line</p></div>} /></P>
          <P id="g.popconfirm"><Popconfirm._InternalPanelDoNotUseOrYouWillBeFired title="Delete the task" description="Are you sure to delete this task?" okText="Yes" cancelText="No" /></P>
          <P id="g.dropdown" style={{ width: 200 }}>
            <Dropdown._InternalPanelDoNotUseOrYouWillBeFired open menu={{ items: dropdownItems, selectable: true, defaultSelectedKeys: ['2'] }} />
          </P>
        </div>
      </Cell>

      <Cell title="Modal · Modal.confirm · Drawer" span={3}>
        <div className="pp-row" style={{ alignItems: 'flex-start' }}>
          <P id="g.modal" style={{ width: 360 }}>
            <Modal._InternalPanelDoNotUseOrYouWillBeFired title="Basic Modal" style={{ width: 360 }}>
              <p style={{ margin: 0 }}>Some contents...</p>
              <p style={{ margin: 0 }}>Some contents...</p>
            </Modal._InternalPanelDoNotUseOrYouWillBeFired>
          </P>
          <P id="g.modal.confirm" style={{ width: 380 }}>
            <Modal._InternalPanelDoNotUseOrYouWillBeFired type="confirm" title="Do you want to delete these items?" style={{ width: 380 }}>
              When clicked the OK button, this dialog will be closed after 1 second
            </Modal._InternalPanelDoNotUseOrYouWillBeFired>
          </P>
          <P id="g.drawer" style={{ width: 340, height: 260 }}>
            <Drawer._InternalPanelDoNotUseOrYouWillBeFired title="Basic Drawer" extra={<Button size="small">Extra</Button>} footer={<Button type="primary">Submit</Button>} style={{ height: 260 }}>
              <p style={{ margin: 0 }}>Some contents...</p>
            </Drawer._InternalPanelDoNotUseOrYouWillBeFired>
          </P>
        </div>
        <div className="pp-row" style={{ alignItems: 'flex-start', marginTop: 12 }}>
          <P id="g.modal.info" style={{ width: 360 }}><Modal._InternalPanelDoNotUseOrYouWillBeFired type="info" title="Info title" style={{ width: 360 }}>Some messages...</Modal._InternalPanelDoNotUseOrYouWillBeFired></P>
          <P id="g.modal.success" style={{ width: 360 }}><Modal._InternalPanelDoNotUseOrYouWillBeFired type="success" title="Success" style={{ width: 360 }}>Some messages...</Modal._InternalPanelDoNotUseOrYouWillBeFired></P>
          <P id="g.modal.error" style={{ width: 360 }}><Modal._InternalPanelDoNotUseOrYouWillBeFired type="error" title="Error" style={{ width: 360 }}>Some messages...</Modal._InternalPanelDoNotUseOrYouWillBeFired></P>
        </div>
      </Cell>

      <Cell title="message · notification" span={3}>
        <div className="pp-row" style={{ alignItems: 'flex-start' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
            <P id="g.msg.info"><message._InternalPanelDoNotUseOrYouWillBeFired type="info" content="Info message" /></P>
            <P id="g.msg.success"><message._InternalPanelDoNotUseOrYouWillBeFired type="success" content="Success message" /></P>
            <P id="g.msg.error"><message._InternalPanelDoNotUseOrYouWillBeFired type="error" content="Error message" /></P>
            <P id="g.msg.warning"><message._InternalPanelDoNotUseOrYouWillBeFired type="warning" content="Warning message" /></P>
            <P id="g.msg.loading"><message._InternalPanelDoNotUseOrYouWillBeFired type="loading" content="Loading..." /></P>
          </div>
          <P id="g.notif"><notification._InternalPanelDoNotUseOrYouWillBeFired title="Notification Title" description="This is the content of the notification." /></P>
          <P id="g.notif.success"><notification._InternalPanelDoNotUseOrYouWillBeFired type="success" title="Success" description="Saved successfully." /></P>
          <P id="g.notif.error"><notification._InternalPanelDoNotUseOrYouWillBeFired type="error" title="Error" description="Something went wrong." actions={<Button type="primary" size="small">Retry</Button>} /></P>
        </div>
      </Cell>

      <Cell title="Tabs" span={2}>
        <P id="g.tabs" block><Tabs defaultActiveKey="1" items={[{ key: '1', label: 'Tab 1', children: 'Content of Tab Pane 1' }, { key: '2', label: 'Tab 2' }, { key: '3', label: 'Disabled', disabled: true }, { key: '4', label: 'With icon', icon: <AppstoreOutlined /> }]} /></P>
        <Row style={{ gap: 24, alignItems: 'flex-start' }}>
          <P id="g.tabs.sm"><Tabs size="small" defaultActiveKey="1" items={[{ key: '1', label: 'Small 1' }, { key: '2', label: 'Small 2' }]} /></P>
          <P id="g.tabs.lg"><Tabs size="large" defaultActiveKey="1" items={[{ key: '1', label: 'Large 1' }, { key: '2', label: 'Large 2' }]} /></P>
        </Row>
        <P id="g.tabs.card" block><Tabs type="card" defaultActiveKey="1" items={[{ key: '1', label: 'Card 1', children: 'Card content' }, { key: '2', label: 'Card 2' }, { key: '3', label: 'Card 3' }]} /></P>
        <P id="g.tabs.edit" block><Tabs type="editable-card" defaultActiveKey="1" items={[{ key: '1', label: 'Editable 1' }, { key: '2', label: 'Editable 2' }]} /></P>
      </Cell>

      <Cell title="Breadcrumb · Pagination">
        <P id="g.bc" block><Breadcrumb items={[{ title: <HomeOutlined /> }, { title: <a href="#a">Application Center</a> }, { title: <a href="#b">List</a> }, { title: 'An Application' }]} /></P>
        <div style={{ height: 8 }} />
        <Breadcrumb separator=">" items={[{ title: 'Home' }, { title: <span><UserOutlined /> <span>User</span></span>, href: '#u' }, { title: 'Profile' }]} />
        <div style={{ height: 16 }} />
        <P id="g.pg" block><Pagination defaultCurrent={6} total={500} showSizeChanger={false} /></P>
        <div style={{ height: 8 }} />
        <P id="g.pg.sm" block><Pagination size="small" defaultCurrent={2} total={50} /></P>
        <div style={{ height: 8 }} />
        <P id="g.pg.simple" block><Pagination simple defaultCurrent={2} total={50} /></P>
        <div style={{ height: 8 }} />
        <P id="g.pg.dis" block><Pagination disabled defaultCurrent={2} total={50} /></P>
        <div style={{ height: 8 }} />
        <P id="g.pg.jumper" block><Pagination defaultCurrent={1} total={60} showSizeChanger showQuickJumper size="small" /></P>
      </Cell>

      <Cell title="Menu · horizontal / inline / vertical / collapsed" span={3}>
        <P id="g.menu.h" block><Menu mode="horizontal" selectedKeys={['mail']} items={menuItems} /></P>
        <div style={{ height: 8 }} />
        <P id="g.menu.h-dark" block><Menu mode="horizontal" theme="dark" selectedKeys={['mail']} items={menuItems} /></P>
        <div style={{ display: 'flex', gap: 12, marginTop: 12, alignItems: 'flex-start' }}>
          <P id="g.menu.inline" style={{ width: 220 }}><Menu mode="inline" defaultOpenKeys={['sub1']} selectedKeys={['3']} items={inlineItems} style={{ width: 220 }} /></P>
          <P id="g.menu.inline-dark" style={{ width: 220 }}><Menu mode="inline" theme="dark" defaultOpenKeys={['sub1']} selectedKeys={['3']} items={inlineItems} style={{ width: 220 }} /></P>
          <P id="g.menu.vertical" style={{ width: 200 }}><Menu mode="vertical" selectedKeys={['1']} items={inlineItems} style={{ width: 200 }} /></P>
          <P id="g.menu.collapsed"><Menu mode="inline" inlineCollapsed selectedKeys={['1']} items={inlineItems} /></P>
          <P id="g.menu.collapsed-dark"><Menu mode="inline" theme="dark" inlineCollapsed selectedKeys={['2']} items={inlineItems} /></P>
        </div>
      </Cell>

      <Cell title="Steps" span={3}>
        <P id="g.steps" block><Steps current={1} items={[{ title: 'Finished', content: 'This is a content.' }, { title: 'In Progress', content: 'This is a content.', subTitle: 'Left 00:00:08' }, { title: 'Waiting', content: 'This is a content.' }]} /></P>
        <div style={{ height: 16 }} />
        <P id="g.steps.sm" block><Steps size="small" current={1} items={[{ title: 'Finished' }, { title: 'In Progress' }, { title: 'Waiting' }]} /></P>
        <div style={{ height: 16 }} />
        <P id="g.steps.dot" block><Steps type="dot" current={1} items={[{ title: 'Finished', content: 'Dot style' }, { title: 'In Progress', content: 'Dot style' }, { title: 'Waiting', content: 'Dot style' }]} /></P>
        <div style={{ height: 16 }} />
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: 24 }}>
          <P id="g.steps.vertical" block><Steps orientation="vertical" current={1} items={[{ title: 'Finished', content: 'Content' }, { title: 'In Progress', content: 'Content' }, { title: 'Waiting', content: 'Content' }]} /></P>
          <P id="g.steps.error" block><Steps orientation="vertical" size="small" current={1} status="error" items={[{ title: 'Finished' }, { title: 'Error', content: 'Failed' }, { title: 'Waiting' }]} /></P>
          <div>
            <P id="g.steps.nav" block><Steps type="navigation" size="small" current={1} items={[{ title: 'Step 1' }, { title: 'Step 2' }, { title: 'Step 3' }]} /></P>
            <div style={{ height: 16 }} />
            <Steps type="inline" current={1} items={[{ title: 'A', content: 'a' }, { title: 'B', content: 'b' }, { title: 'C', content: 'c' }]} />
            <div style={{ height: 16 }} />
            <Steps current={1} percent={60} items={[{ title: 'Done', icon: <UserOutlined /> }, { title: 'Doing' }, { title: 'Todo' }]} />
          </div>
        </div>
      </Cell>

      <Cell title="Typography" span={2}>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16 }}>
          <div>
            <P id="g.h1" block><Title level={1}>h1. Ant Design</Title></P>
            <P id="g.h2" block><Title level={2}>h2. Ant Design</Title></P>
            <P id="g.h3" block><Title level={3}>h3. Ant Design</Title></P>
            <P id="g.h4" block><Title level={4}>h4. Ant Design</Title></P>
            <P id="g.h5" block><Title level={5}>h5. Ant Design</Title></P>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6, alignItems: 'flex-start' }}>
            <P id="g.text"><Text>Ant Design (default)</Text></P>
            <P id="g.text.secondary"><Text type="secondary">Ant Design (secondary)</Text></P>
            <P id="g.text.success"><Text type="success">Ant Design (success)</Text></P>
            <P id="g.text.warning"><Text type="warning">Ant Design (warning)</Text></P>
            <P id="g.text.danger"><Text type="danger">Ant Design (danger)</Text></P>
            <P id="g.text.disabled"><Text disabled>Ant Design (disabled)</Text></P>
            <div className="row" style={{ margin: 0 }}>
              <P id="g.text.mark"><Text mark>mark</Text></P>
              <P id="g.text.code"><Text code>code</Text></P>
              <P id="g.text.kbd"><Text keyboard>Ctrl</Text></P>
              <P id="g.text.u"><Text underline>underline</Text></P>
              <P id="g.text.del"><Text delete>delete</Text></P>
              <P id="g.text.strong"><Text strong>strong</Text></P>
              <Text italic>italic</Text>
            </div>
            <P id="g.link"><Link href="#x">Ant Design (Link)</Link></P>
            <P id="g.para" block style={{ width: 340 }}><Paragraph copyable style={{ margin: 0 }}>Paragraph with copyable icon.</Paragraph></P>
          </div>
        </div>
      </Cell>

      <Cell title="Divider">
        <P id="g.div.plain" block><Divider /></P>
        <P id="g.div.text" block><Divider>Text</Divider></P>
        <P id="g.div.left" block><Divider titlePlacement="start">Left Text</Divider></P>
        <P id="g.div.right-plain" block><Divider titlePlacement="end" plain>Right plain</Divider></P>
        <P id="g.div.dashed" block><Divider variant="dashed" /></P>
        <div>Text<P id="g.div.vertical"><Divider orientation="vertical" /></P>Link<Divider orientation="vertical" />Link</div>
      </Cell>

      <Cell title="Tag · presets / status / variants / closable / checkable" span={3}>
        <Row label="filled">
          {PRESETS.map((c) => (c === 'magenta' || c === 'blue' ? <P key={c} id={`g.tag.${c}`}><Tag color={c}>{c}</Tag></P> : <Tag key={c} color={c}>{c}</Tag>))}
        </Row>
        <Row label="outlined">
          {PRESETS.map((c) => (c === 'blue' ? <P key={c} id="g.tag.blue-outlined"><Tag color={c} variant="outlined">{c}</Tag></P> : <Tag key={c} color={c} variant="outlined">{c}</Tag>))}
        </Row>
        <Row label="solid">
          {PRESETS.map((c) => (c === 'blue' ? <P key={c} id="g.tag.blue-solid"><Tag color={c} variant="solid">{c}</Tag></P> : <Tag key={c} color={c} variant="solid">{c}</Tag>))}
        </Row>
        <Row label="status">
          <P id="g.tag.success"><Tag color="success" icon={<CheckCircleOutlined />}>success</Tag></P>
          <P id="g.tag.processing"><Tag color="processing" icon={<SyncOutlined spin />}>processing</Tag></P>
          <P id="g.tag.error"><Tag color="error" icon={<CloseCircleOutlined />}>error</Tag></P>
          <P id="g.tag.warning"><Tag color="warning" icon={<ExclamationCircleOutlined />}>warning</Tag></P>
          <Tag color="default" icon={<ClockCircleOutlined />}>default</Tag>
          <Tag color="success" variant="solid">success solid</Tag>
          <Tag color="error" variant="outlined">error outlined</Tag>
        </Row>
        <Row label="default">
          <P id="g.tag"><Tag>Default</Tag></P>
          <P id="g.tag.outlined"><Tag variant="outlined">Outlined</Tag></P>
          <P id="g.tag.solid"><Tag variant="solid">Solid</Tag></P>
          <P id="g.tag.closable"><Tag closable>Closable</Tag></P>
          <Tag closable color="blue">Blue closable</Tag>
          <P id="g.tag.check"><Tag.CheckableTag checked={false}>Checkable</Tag.CheckableTag></P>
          <P id="g.tag.checked"><Tag.CheckableTag checked>Checked</Tag.CheckableTag></P>
          <Tag icon={<PlusOutlined />} style={{ borderStyle: 'dashed' }}>New Tag</Tag>
          <P id="g.tag.disabled"><Tag disabled>Disabled</Tag></P>
          <Tag color="#f50">#f50</Tag>
        </Row>
      </Cell>

      <Cell title="Badge · Avatar">
        <Row style={{ gap: 20 }}>
          <P id="g.badge"><Badge count={5}><Avatar shape="square" size="large" /></Badge></P>
          <P id="g.badge.dot"><Badge dot><Avatar shape="square" size="large" /></Badge></P>
          <P id="g.badge.overflow"><Badge count={120}><Avatar shape="square" size="large" /></Badge></P>
          <Badge count={0} showZero><Avatar shape="square" size="large" /></Badge>
          <P id="g.badge.sm"><Badge count={7} size="small"><Avatar shape="square" /></Badge></P>
        </Row>
        <Row>
          <P id="g.badge.standalone"><Badge count={25} /></P>
          <Badge count={4} style={{ backgroundColor: '#52c41a' }} />
          <Badge count={109} overflowCount={99} color="#faad14" />
          <Badge count={8} color="blue" />
        </Row>
        <Row>
          <P id="g.badge.success"><Badge status="success" text="Success" /></P>
          <P id="g.badge.processing"><Badge status="processing" text="Processing" /></P>
          <P id="g.badge.default"><Badge status="default" text="Default" /></P>
          <Badge status="error" text="Error" />
          <Badge status="warning" text="Warning" />
        </Row>
        <Row>
          <P id="g.av.sm"><Avatar size="small" icon={<UserOutlined />} /></P>
          <P id="g.av"><Avatar icon={<UserOutlined />} /></P>
          <P id="g.av.lg"><Avatar size="large" icon={<UserOutlined />} /></P>
          <Avatar size={64} icon={<UserOutlined />} />
          <P id="g.av.sq"><Avatar shape="square" icon={<UserOutlined />} /></P>
          <P id="g.av.text"><Avatar style={{ backgroundColor: '#f56a00' }}>U</Avatar></P>
          <Avatar style={{ backgroundColor: '#87d068' }}>Kim</Avatar>
        </Row>
        <Row>
          <P id="g.av.group"><Avatar.Group max={{ count: 3 }}>
            <Avatar style={{ backgroundColor: '#fde3cf', color: '#f56a00' }}>A</Avatar>
            <Avatar style={{ backgroundColor: '#1677ff' }}>K</Avatar>
            <Avatar style={{ backgroundColor: '#87d068' }} icon={<UserOutlined />} />
            <Avatar icon={<UserOutlined />} />
            <Avatar icon={<UserOutlined />} />
          </Avatar.Group></P>
        </Row>
        <P id="g.ribbon" block style={{ marginTop: 8 }}><Badge.Ribbon text="Hippies"><Card size="small" title="Pushes open the window">and raises the spyglass.</Card></Badge.Ribbon></P>
      </Cell>

      <Cell title="Card" span={2}>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
          <P id="g.card" block><Card title="Default size card" extra={<a href="#more">More</a>} actions={[<SettingOutlined key="s" />, <EditOutlined key="e" />, <EllipsisOutlined key="m" />]}>
            <p style={{ margin: 0 }}>Card content</p><p style={{ margin: 0 }}>Card content</p></Card></P>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <P id="g.card.sm" block><Card size="small" title="Small size card" extra={<a href="#more">More</a>}><p style={{ margin: 0 }}>Card content</p></Card></P>
            <P id="g.card.borderless" block><Card variant="borderless" title="Borderless" style={{ background: dark ? '#1f1f1f' : '#fafafa' }}><p style={{ margin: 0 }}>Card content</p></Card></P>
          </div>
          <P id="g.card.meta" block><Card hoverable><Card.Meta avatar={<Avatar icon={<UserOutlined />} />} title="Card.Meta title" description="This is the description" /></Card></P>
          <P id="g.card.inner" block><Card type="inner" title="Inner card title" size="small">Inner card content</Card></P>
        </div>
      </Cell>

      <Cell title="Statistic · Empty">
        <Row style={{ gap: 32 }}>
          <P id="g.stat"><Statistic title="Active Users" value={112893} /></P>
          <P id="g.stat.prec"><Statistic title="Account Balance (CNY)" value={112893} precision={2} /></P>
        </Row>
        <Row style={{ gap: 32 }}>
          <P id="g.stat.prefix"><Statistic title="Feedback" value={1128} prefix={<LikeOutlined />} /></P>
          <Statistic title="Unmerged" value={93} suffix="/ 100" />
          <Statistic title="Active" value={11.28} precision={2} styles={{ content: { color: '#3f8600' } }} suffix="%" />
        </Row>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
          <P id="g.empty" block><Empty /></P>
          <P id="g.empty.simple" block><Empty image={Empty.PRESENTED_IMAGE_SIMPLE} /></P>
        </div>
      </Cell>

      <Cell title="Descriptions" span={2}>
        <P id="g.desc" block><Descriptions title="User Info" items={[
          { key: '1', label: 'UserName', children: 'Zhou Maomao' }, { key: '2', label: 'Telephone', children: '1810000000' },
          { key: '3', label: 'Live', children: 'Hangzhou, Zhejiang' }, { key: '4', label: 'Remark', children: 'empty' },
          { key: '5', label: 'Address', children: 'No. 18, Wantang Road, Xihu District, Hangzhou' }]} /></P>
        <P id="g.desc.bordered" block><Descriptions bordered size="small" title="Bordered (small)" extra={<Button type="primary" size="small">Edit</Button>} items={[
          { key: '1', label: 'Product', children: 'Cloud Database' }, { key: '2', label: 'Billing Mode', children: 'Prepaid' },
          { key: '3', label: 'Automatic Renewal', children: 'YES' }, { key: '4', label: 'Status', span: 3, children: <Badge status="processing" text="Running" /> }]} /></P>
        <div style={{ height: 8 }} />
        <P id="g.desc.bordered-md" block><Descriptions bordered items={[{ key: '1', label: 'Bordered default', children: 'Value' }, { key: '2', label: 'Label', children: 'Value' }]} /></P>
      </Cell>

      <Cell title="Timeline · Collapse">
        <P id="g.timeline" block><Timeline items={[
          { content: 'Create a services site 2015-09-01' },
          { content: 'Solve initial network problems', color: 'green' },
          { content: 'Technical testing', color: 'red' },
          { content: 'Network problems being solved', color: 'gray' },
          { content: 'Custom icon', icon: <ClockCircleOutlined /> },
        ]} /></P>
        <P id="g.collapse" block><Collapse defaultActiveKey={['1']} items={[
          { key: '1', label: 'This is panel header 1', children: <p style={{ margin: 0 }}>Panel content</p> },
          { key: '2', label: 'This is panel header 2', children: <p>2</p> },
          { key: '3', label: 'Disabled panel', children: <p>3</p>, collapsible: 'disabled' }]} /></P>
        <div style={{ height: 8 }} />
        <P id="g.collapse.ghost" block><Collapse ghost defaultActiveKey={['1']} items={[
          { key: '1', label: 'Ghost header 1', children: <p style={{ margin: 0 }}>Ghost content</p> },
          { key: '2', label: 'Ghost header 2', children: <p>2</p> }]} /></P>
        <P id="g.collapse.borderless" block><Collapse bordered={false} size="small" items={[{ key: '1', label: 'Borderless small', children: 'x' }]} /></P>
      </Cell>

      <Cell title="List" span={2}>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
          <P id="g.list" block><List itemLayout="horizontal" dataSource={['Ant Design Title 1', 'Ant Design Title 2', 'Ant Design Title 3']}
            renderItem={(item) => (
              <List.Item actions={[<a key="e" href="#e">edit</a>, <a key="m" href="#m">more</a>]}>
                <List.Item.Meta avatar={<Avatar icon={<UserOutlined />} />} title={<a href="#t">{item}</a>} description="Ant Design, a design language" />
              </List.Item>
            )} /></P>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <P id="g.list.bordered" block><List header="Header" footer="Footer" bordered dataSource={['Racing car sprays.', 'Japanese princess.']} renderItem={(i) => <List.Item>{i}</List.Item>} /></P>
            <P id="g.list.sm" block><List size="small" bordered dataSource={['Small item one', 'Small item two']} renderItem={(i) => <List.Item>{i}</List.Item>} /></P>
            <P id="g.list.lg" block><List size="large" bordered dataSource={['Large item']} renderItem={(i) => <List.Item>{i}</List.Item>} /></P>
          </div>
        </div>
      </Cell>

      <Cell title="Skeleton">
        <P id="g.skel" block><Skeleton active avatar paragraph={{ rows: 3 }} /></P>
        <Row style={{ marginTop: 8 }}>
          <P id="g.skel.btn"><Skeleton.Button active /></P>
          <Skeleton.Avatar active />
          <P id="g.skel.input"><Skeleton.Input active size="small" /></P>
          <P id="g.skel.image"><Skeleton.Image active style={{ width: 64, height: 64 }} /></P>
        </Row>
      </Cell>

      <Cell title="Alert" span={2}>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
          <P id="g.alert.success" block><Alert title="Success Text" type="success" /></P>
          <P id="g.alert.info" block><Alert title="Info Text" type="info" showIcon closable /></P>
          <P id="g.alert.warning" block><Alert title="Warning Text" type="warning" showIcon /></P>
          <P id="g.alert.error" block><Alert title="Error Text" type="error" showIcon closable /></P>
          <P id="g.alert.desc" block><Alert title="Success Tips" description="Detailed description and advice about successful copywriting." type="success" showIcon /></P>
          <P id="g.alert.desc-err" block><Alert title="Error" description="This is an error message about copywriting." type="error" showIcon closable /></P>
        </div>
        <div style={{ height: 8 }} />
        <P id="g.alert.banner" block><Alert banner title="Banner: warning by default, showIcon by default" /></P>
      </Cell>

      <Cell title="Result">
        <P id="g.result" block><Result status="success" title="Successfully Purchased!" subTitle="Order number: 2017182818828182881" extra={[<Button type="primary" key="c">Go Console</Button>, <Button key="b">Buy Again</Button>]} /></P>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: 4 }}>
          <P id="g.result.error" block><Result status="error" title="Failed" style={{ padding: 8 }} /></P>
          <P id="g.result.warning" block><Result status="warning" title="Warning" style={{ padding: 8 }} /></P>
          <P id="g.result.info" block><Result status="info" title="Info" style={{ padding: 8 }} /></P>
        </div>
      </Cell>

      <Cell title="Tree">
        <P id="g.tree" block><Tree defaultExpandedKeys={['0-0', '0-0-0', '0-0-1']} defaultSelectedKeys={['0-0-2']} treeData={treeData} /></P>
        <div style={{ height: 8 }} />
        <P id="g.tree.check" block><Tree checkable defaultExpandedKeys={['0-0', '0-0-1']} defaultCheckedKeys={['0-0-1-0']} treeData={treeData} /></P>
        <div style={{ height: 8 }} />
        <P id="g.tree.line" block><Tree showLine defaultExpandedKeys={['0-0', '0-0-1']} treeData={treeData} /></P>
      </Cell>

      <Cell title="Table" span={2}>
        <P id="g.table" block><Table columns={tableColumns} dataSource={tableData} pagination={false} rowSelection={{ selectedRowKeys: ['2'] }} /></P>
        <div style={{ height: 12 }} />
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
          <P id="g.table.mid" block><Table size="middle" columns={tableColumns.slice(0, 2)} dataSource={tableData.slice(0, 2)} pagination={false} /></P>
          <P id="g.table.sm" block><Table size="small" bordered columns={tableColumns.slice(0, 2)} dataSource={tableData.slice(0, 2)} pagination={false} title={() => 'Header (bordered, small)'} footer={() => 'Footer'} /></P>
        </div>
      </Cell>

      <Cell title="Layout · FloatButton">
        <P id="g.layout" block><Layout style={{ height: 200, overflow: 'hidden', borderRadius: 8 }}>
          <Layout.Sider width={90} collapsible collapsed={false}>
            <div style={{ color: '#fff8', padding: 8, fontSize: 12 }}>Sider</div>
          </Layout.Sider>
          <Layout>
            <Layout.Header style={{ color: '#fff', height: 48, lineHeight: '48px', paddingInline: 16 }}>Header</Layout.Header>
            <Layout.Content style={{ padding: 8 }}>Content</Layout.Content>
            <Layout.Footer style={{ padding: '8px 16px' }}>Footer</Layout.Footer>
          </Layout>
        </Layout></P>
        <div style={{ height: 8 }} />
        <P id="g.layout.light" block><Layout style={{ height: 90, overflow: 'hidden' }}>
          <Layout.Sider theme="light" width={90} collapsible><div style={{ padding: 8, fontSize: 12 }}>light sider</div></Layout.Sider>
          <Layout.Content style={{ padding: 8 }}>Content</Layout.Content>
        </Layout></P>
        <P id="g.layout.default" block style={{ marginTop: 8 }}><Layout style={{ height: 150, overflow: 'hidden' }}>
          <Layout.Header>Header (defaults)</Layout.Header>
          <Layout.Content>Content</Layout.Content>
        </Layout></P>
        <div className="row" style={{ marginTop: 12, gap: 16, alignItems: 'flex-end' }}>
          <P id="g.fab"><FloatButton._InternalPanelDoNotUseOrYouWillBeFired icon={<QuestionCircleOutlined />} /></P>
          <P id="g.fab.primary"><FloatButton._InternalPanelDoNotUseOrYouWillBeFired type="primary" icon={<CustomerServiceOutlined />} /></P>
          <P id="g.fab.square"><FloatButton._InternalPanelDoNotUseOrYouWillBeFired shape="square" icon={<FileOutlined />} content="HELP" /></P>
          <P id="g.fab.badge"><FloatButton._InternalPanelDoNotUseOrYouWillBeFired icon={<CommentOutlined />} badge={{ count: 5 }} /></P>
          <P id="g.fab.group"><FloatButton._InternalPanelDoNotUseOrYouWillBeFired shape="square" items={[{ icon: <QuestionCircleOutlined /> }, { icon: <CustomerServiceOutlined /> }, { icon: <SyncOutlined /> }]} /></P>
        </div>
      </Cell>

      <Cell title="Form.Item · Space.Compact · Splitter" span={2}>
        <div style={{ display: 'grid', gridTemplateColumns: '1.2fr 1fr', gap: 16 }}>
          <P id="g.form.h" block><Form layout="horizontal" labelCol={{ span: 8 }} wrapperCol={{ span: 16 }}>
            <Form.Item label="Username" required validateStatus="error" help="Please input your username!"><Input /></Form.Item>
            <Form.Item label="Password" required><Input.Password /></Form.Item>
            <Form.Item label="Note" tooltip="This is a tooltip" extra="Extra help text."><Input /></Form.Item>
            <Form.Item wrapperCol={{ offset: 8, span: 16 }} style={{ marginBottom: 0 }}><Checkbox>Remember me</Checkbox></Form.Item>
          </Form></P>
          <P id="g.form.v" block><Form layout="vertical">
            <Form.Item label="Vertical label" required><Input placeholder="input placeholder" /></Form.Item>
            <Form.Item label="Warning" validateStatus="warning" help="Should be combination of numbers & alphabets"><Input /></Form.Item>
            <Form.Item label="Success" hasFeedback validateStatus="success"><Input defaultValue="ok" /></Form.Item>
          </Form></P>
        </div>
        <Row label="compact">
          <P id="g.compact"><Space.Compact><Input style={{ width: 140 }} defaultValue="Combine input" /><Button type="primary">Submit</Button></Space.Compact></P>
          <P id="g.compact.btns"><Space.Compact><Button>Left</Button><Button>Middle</Button><Button>Right</Button></Space.Compact></P>
          <Space.Compact><Select defaultValue="jack" options={selectOptions} style={{ width: 90 }} /><Input style={{ width: 100 }} defaultValue="Xihu" /></Space.Compact>
        </Row>
        <P id="g.splitter" block><Splitter style={{ height: 110, boxShadow: '0 0 10px rgba(0,0,0,0.1)' }}>
          <Splitter.Panel defaultSize="40%" min="20%" max="70%"><div className="spl">Panel 1</div></Splitter.Panel>
          <Splitter.Panel collapsible><div className="spl">Panel 2 (collapsible)</div></Splitter.Panel>
          <Splitter.Panel><div className="spl">Panel 3</div></Splitter.Panel>
        </Splitter></P>
      </Cell>
    </div>
  );
}

// ---------------------------------------------------------------- states page
const ST5 = ['rest', 'hover', 'active', 'focus', 'disabled'];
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
  const strip = { background: GHOST_BG, padding: '4px 6px', borderRadius: 6, display: 'inline-block' };
  const btn = (props, label) => (d) => <Button {...props} disabled={d}>{label}</Button>;
  const ghost = (props, label) => (d) => <span style={strip}><Button {...props} ghost disabled={d}>{label}</Button></span>;
  const affixFocus = focusAdd('ant-input-affix-wrapper-focused', '.ant-input-affix-wrapper');
  const numFocus = focusAdd('ant-input-number-focused', '.ant-input-number');
  const selFocus = focusAdd('ant-select-focused', '.ant-select');
  return (
    <div className="page states">
      <Cell title="Button states (forced :hover / :active / :focus-visible)" span={3}>
        <Head states={ST5} />
        <SRow label="primary" id="btn.primary" states={ST5} render={btn({ type: 'primary' }, 'Primary')} />
        <SRow label="default" id="btn.default" states={ST5} render={btn({}, 'Default')} />
        <SRow label="dashed" id="btn.dashed" states={ST5} render={btn({ type: 'dashed' }, 'Dashed')} />
        <SRow label="text" id="btn.text" states={ST5} render={btn({ type: 'text' }, 'Text')} />
        <SRow label="link" id="btn.link" states={ST5} render={btn({ type: 'link' }, 'Link')} />
        <SRow label="primary danger" id="btn.primary-danger" states={ST5} render={btn({ type: 'primary', danger: true }, 'Primary')} />
        <SRow label="default danger" id="btn.default-danger" states={ST5} render={btn({ danger: true }, 'Default')} />
        <SRow label="dashed danger" id="btn.dashed-danger" states={ST5} render={btn({ type: 'dashed', danger: true }, 'Dashed')} />
        <SRow label="text danger" id="btn.text-danger" states={ST5} render={btn({ type: 'text', danger: true }, 'Text')} />
        <SRow label="link danger" id="btn.link-danger" states={ST5} render={btn({ type: 'link', danger: true }, 'Link')} />
        <SRow label="primary ghost" id="btn.primary-ghost" t=".ant-btn" states={ST5} render={ghost({ type: 'primary' }, 'Primary')} />
        <SRow label="default ghost" id="btn.default-ghost" t=".ant-btn" states={ST5} render={ghost({}, 'Default')} />
        <SRow label="danger ghost" id="btn.danger-ghost" t=".ant-btn" states={ST5} render={ghost({ type: 'primary', danger: true }, 'Danger')} />
        <SRow label="filled (default)" id="btn.filled" states={ST5} render={btn({ color: 'default', variant: 'filled' }, 'Filled')} />
        <SRow label="filled (primary)" id="btn.filled-primary" states={ST5} render={btn({ color: 'primary', variant: 'filled' }, 'Filled')} />
        <SRow label="solid (default)" id="btn.solid-default" states={ST5} render={btn({ color: 'default', variant: 'solid' }, 'Solid')} />
        <SRow label="icon-only" id="btn.icon" states={ST5} render={(d) => <Button icon={<SearchOutlined />} disabled={d} />} />
        <SRow label="circle primary" id="btn.circle" states={ST5} render={(d) => <Button type="primary" shape="circle" icon={<SearchOutlined />} disabled={d} />} />
      </Cell>

      <Cell title="Input states (forced :hover / :focus)" span={3}>
        <Head states={ST4} />
        <SRow label="outlined" id="in.outlined" t="input" states={ST4} render={(d) => <Input placeholder="Placeholder" disabled={d} style={{ width: 170 }} />} />
        <SRow label="outlined value" id="in.value" t="input" states={ST4} render={(d) => <Input defaultValue="Value" disabled={d} style={{ width: 170 }} />} />
        <SRow label="filled" id="in.filled" t="input" states={ST4} render={(d) => <Input placeholder="Filled" variant="filled" disabled={d} style={{ width: 170 }} />} />
        <SRow label="borderless" id="in.borderless" t="input" states={ST4} render={(d) => <Input placeholder="Borderless" variant="borderless" disabled={d} style={{ width: 170 }} />} />
        <SRow label="underlined" id="in.underlined" t="input" states={ST4} render={(d) => <Input placeholder="Underlined" variant="underlined" disabled={d} style={{ width: 170 }} />} />
        <SRow label="error" id="in.error" t="input" states={ST4} render={(d) => <Input placeholder="Error" status="error" disabled={d} style={{ width: 170 }} />} />
        <SRow label="warning" id="in.warning" t="input" states={ST4} render={(d) => <Input placeholder="Warning" status="warning" disabled={d} style={{ width: 170 }} />} />
        <SRow label="filled error" id="in.filled-error" t="input" states={ST4} render={(d) => <Input placeholder="Filled error" variant="filled" status="error" disabled={d} style={{ width: 170 }} />} />
        <SRow label="underlined error" id="in.underlined-error" t="input" states={ST4} render={(d) => <Input placeholder="Underl. error" variant="underlined" status="error" disabled={d} style={{ width: 170 }} />} />
        <SRow label="prefix / suffix" id="in.affix" t="input" add={affixFocus} states={ST4} render={(d) => <Input placeholder="Affix" prefix={<UserOutlined />} suffix={<InfoCircleOutlined />} disabled={d} style={{ width: 170 }} />} />
        <SRow label="allowClear" id="in.clear" t="input" add={affixFocus} states={ST4} render={(d) => <Input defaultValue="Clear me" allowClear disabled={d} style={{ width: 170 }} />} />
        <SRow label="password" id="in.password" t="input" add={affixFocus} states={ST4} render={(d) => <Input.Password defaultValue="secret" disabled={d} style={{ width: 170 }} />} />
        <SRow label="addon" id="in.addon" t="input" states={ST4} render={(d) => <Input addonBefore="http://" addonAfter=".com" defaultValue="site" disabled={d} style={{ width: 190 }} />} />
        <SRow label="search" id="in.search" t="input" states={ST4} render={(d) => <Input.Search placeholder="Search" disabled={d} style={{ width: 170 }} />} />
        <SRow label="search button" id="in.search-btn" t=".ant-btn" states={ST4} render={(d) => <Input.Search placeholder="Search" enterButton disabled={d} style={{ width: 170 }} />} />
        <SRow label="textarea" id="in.textarea" t="textarea" states={ST4} render={(d) => <Input.TextArea rows={1} placeholder="TextArea" disabled={d} style={{ width: 170 }} />} />
        <SRow label="inputnumber" id="in.number" t="input" add={numFocus} states={ST4} render={(d) => <InputNumber defaultValue={3} disabled={d} />} />
        <SRow label="inputnumber filled" id="in.number-filled" t="input" add={numFocus} states={ST4} render={(d) => <InputNumber defaultValue={3} variant="filled" disabled={d} />} />
        <SRow label="number up-handler" id="in.number-up" t=".ant-input-number-action-up, .ant-input-number-handler-up" states={['rest', 'hover', 'active']} render={() => <InputNumber defaultValue={3} />} />
        <SRow label="number spinner" id="in.number-spinner" t="input" states={ST4} render={(d) => <InputNumber mode="spinner" defaultValue={3} disabled={d} style={{ width: 120 }} />} />
        <SRow label="select" id="in.select" t=".ant-select" add={selFocus} states={ST4} render={(d) => <Select defaultValue="lucy" options={selectOptions} disabled={d} style={{ width: 150 }} />} />
        <SRow label="select filled" id="in.select-filled" t=".ant-select" add={selFocus} states={ST4} render={(d) => <Select defaultValue="lucy" variant="filled" options={selectOptions} disabled={d} style={{ width: 150 }} />} />
        <SRow label="select clear" id="in.select-clear" t=".ant-select" states={['rest', 'hover']} render={() => <Select defaultValue="lucy" allowClear options={selectOptions} style={{ width: 150 }} />} />
        <SRow label="select multiple" id="in.select-multi" t=".ant-select" add={selFocus} states={ST4} render={(d) => <Select mode="multiple" defaultValue={['jack', 'lucy']} options={selectOptions} disabled={d} style={{ width: 180 }} />} />
      </Cell>

      <Cell title="Selection controls (forced :hover / :active / :focus-visible)" span={3}>
        <Head states={ST5} />
        <SRow label="checkbox" id="cb" t="input" states={ST5} render={(d) => <Checkbox disabled={d}>Checkbox</Checkbox>} />
        <SRow label="checkbox checked" id="cb.checked" t="input" states={ST5} render={(d) => <Checkbox checked disabled={d}>Checked</Checkbox>} />
        <SRow label="checkbox indeterminate" id="cb.ind" t="input" states={ST5} render={(d) => <Checkbox indeterminate disabled={d}>Indeterminate</Checkbox>} />
        <SRow label="radio" id="radio" t="input" states={ST5} render={(d) => <Radio disabled={d}>Radio</Radio>} />
        <SRow label="radio checked" id="radio.checked" t="input" states={ST5} render={(d) => <Radio checked disabled={d}>Checked</Radio>} />
        <SRow label="switch off" id="sw" t=".ant-switch" states={ST5} render={(d) => <Switch disabled={d} />} />
        <SRow label="switch on" id="sw.on" t=".ant-switch" states={ST5} render={(d) => <Switch defaultChecked disabled={d} />} />
        <SRow label="switch small on" id="sw.sm" t=".ant-switch" states={ST5} render={(d) => <Switch size="small" defaultChecked disabled={d} />} />
        <SRow label="radio button" id="rbtn" t=".ant-radio-button-wrapper:nth-child(1) input" states={ST5} render={(d) => <Radio.Group optionType="button" value="b" disabled={d} options={['Apple', { label: 'Pear', value: 'b' }]} />} />
        <SRow label="radio button checked" id="rbtn.checked" t=".ant-radio-button-wrapper:nth-child(2) input" states={ST5} render={(d) => <Radio.Group optionType="button" value="b" disabled={d} options={['Apple', { label: 'Pear', value: 'b' }]} />} />
        <SRow label="radio solid checked" id="rbtn.solid" t=".ant-radio-button-wrapper:nth-child(2) input" states={ST5} render={(d) => <Radio.Group optionType="button" buttonStyle="solid" value="b" disabled={d} options={['Apple', { label: 'Pear', value: 'b' }]} />} />
        <SRow label="slider" id="slider" t=".ant-slider-handle" states={ST5} render={(d) => <div style={{ width: 150 }}><Slider defaultValue={40} disabled={d} tooltip={{ open: false }} /></div>} />
        <SRow label="segmented item" id="seg" t=".ant-segmented-item:nth-child(1)" states={ST5} render={(d) => <Segmented options={['One', 'Two']} defaultValue="Two" disabled={d} />} />
        <SRow label="rate star" id="rate" t=".ant-rate-star:nth-child(4) > div" states={ST5} render={(d) => <Rate defaultValue={3} disabled={d} />} />
        <SRow label="checkable tag" id="tag.check" t=".ant-tag" states={ST5} render={(d) => <Tag.CheckableTag checked={false} disabled={d}>Tag</Tag.CheckableTag>} />
        <SRow label="checkable tag on" id="tag.checked" t=".ant-tag" states={ST5} render={(d) => <Tag.CheckableTag checked disabled={d}>Tag</Tag.CheckableTag>} />
      </Cell>

      <Cell title="Navigation & lists (forced states on one item)" span={3}>
        <Head states={NAV} />
        <SRow label="tabs (2nd tab)" id="tabs" t=".ant-tabs-tab:nth-child(2) .ant-tabs-tab-btn" states={NAV} render={() => <Tabs size="small" defaultActiveKey="1" items={[{ key: '1', label: 'Active' }, { key: '2', label: 'Tab 2' }]} />} />
        <SRow label="card tabs (2nd)" id="tabs.card" t=".ant-tabs-tab:nth-child(2) .ant-tabs-tab-btn" states={NAV} render={() => <Tabs type="card" size="small" defaultActiveKey="1" items={[{ key: '1', label: 'Active' }, { key: '2', label: 'Tab 2' }]} />} />
        <SRow label="pagination (3)" id="pg" t=".ant-pagination-item-3" states={NAV} render={() => <Pagination defaultCurrent={1} total={30} />} />
        <SRow label="pagination prev/next" id="pg.next" t=".ant-pagination-next" states={NAV} render={() => <Pagination defaultCurrent={1} total={30} />} />
        <SRow label="pagination active" id="pg.active" t=".ant-pagination-item-active" states={NAV} render={() => <Pagination defaultCurrent={1} total={20} />} />
        <SRow label="breadcrumb link" id="bc" t=".ant-breadcrumb-link a, li:nth-child(1) a" states={NAV} render={() => <Breadcrumb items={[{ title: 'Home', href: '#h' }, { title: 'Page' }]} />} />
        <SRow label="typography link" id="link" t="a" states={NAV} render={() => <Link href="#x">Link text</Link>} />
        <SRow label="steps clickable (3rd)" id="steps" t=".ant-steps-item:nth-child(3) .ant-steps-item-wrapper, .ant-steps-item:nth-child(3) [role=button]" states={NAV} render={() => <Steps size="small" current={1} onChange={() => {}} items={[{ title: 'A' }, { title: 'B' }, { title: 'C' }]} style={{ width: 190 }} />} />
        <SRow label="menu light item 2" id="menu" t=".ant-menu-item:nth-child(2)" states={NAV} render={() => <Menu mode="inline" selectedKeys={['1']} items={[{ key: '1', label: 'Selected', icon: <MailOutlined /> }, { key: '2', label: 'Item two', icon: <AppstoreOutlined /> }]} style={{ width: 170 }} />} />
        <SRow label="menu dark item 2" id="menu.dark" t=".ant-menu-item:nth-child(2)" states={NAV} render={() => <Menu mode="inline" theme="dark" selectedKeys={['1']} items={[{ key: '1', label: 'Selected', icon: <MailOutlined /> }, { key: '2', label: 'Item two', icon: <AppstoreOutlined /> }]} style={{ width: 170 }} />} />
        <SRow label="menu submenu title" id="menu.sub" t=".ant-menu-submenu-title" states={NAV} render={() => <Menu mode="inline" items={[{ key: 's', label: 'Submenu', icon: <SettingOutlined />, children: [{ key: 'c', label: 'Child' }] }]} style={{ width: 170 }} />} />
        <SRow label="menu horizontal item" id="menu.h" t=".ant-menu-item:nth-child(2)" states={NAV} render={() => <Menu mode="horizontal" selectedKeys={['1']} items={[{ key: '1', label: 'Sel' }, { key: '2', label: 'Item' }]} style={{ width: 190 }} />} />
        <SRow label="dropdown item 2" id="dd" t=".ant-dropdown-menu-item:nth-child(2)" states={NAV} render={() => <Dropdown._InternalPanelDoNotUseOrYouWillBeFired open menu={{ items: [{ key: '1', label: 'First item' }, { key: '2', label: 'Second item' }] }} />} />
        <SRow label="dropdown danger" id="dd.danger" t=".ant-dropdown-menu-item:nth-child(2)" states={NAV} render={() => <Dropdown._InternalPanelDoNotUseOrYouWillBeFired open menu={{ items: [{ key: '1', label: 'First item' }, { key: '2', label: 'Delete', danger: true }] }} />} />
        <SRow label="tree node" id="tree" t=".ant-tree-treenode:nth-child(2) .ant-tree-node-content-wrapper" states={NAV} render={() => <Tree defaultExpandedKeys={['a']} selectedKeys={['a']} treeData={[{ title: 'Selected node', key: 'a', children: [{ title: 'Child node', key: 'b' }] }]} />} />
        <SRow label="table row 1" id="table" t=".ant-table-tbody > tr:nth-child(1) > td:nth-child(2)" states={NAV} render={() => <Table size="small" columns={tableColumns.slice(0, 2)} dataSource={tableData.slice(0, 2)} pagination={false} style={{ width: 200 }} />} />
        <SRow label="table sorter th" id="table.th" t=".ant-table-thead th:nth-child(1)" states={NAV} render={() => <Table size="small" columns={tableColumns.slice(1, 2)} dataSource={tableData.slice(0, 1)} pagination={false} style={{ width: 120 }} />} />
        <SRow label="collapse header" id="collapse" t=".ant-collapse-header" states={NAV} render={() => <Collapse size="small" items={[{ key: '1', label: 'Header', children: 'x' }]} style={{ width: 180 }} />} />
        <SRow label="card hoverable" id="card" t=".ant-card" states={NAV} render={() => <Card hoverable size="small" style={{ width: 150 }}>Hoverable</Card>} />
        <SRow label="alert close" id="alert" t=".ant-alert-close-icon" states={NAV} render={() => <Alert type="info" title="Closable" closable style={{ width: 160 }} />} />
        <SRow label="modal close" id="modal" t=".ant-modal-close" states={NAV} render={() => <div style={{ width: 150, height: 60, position: 'relative', overflow: 'hidden' }}><Modal._InternalPanelDoNotUseOrYouWillBeFired title="Title" footer={null} style={{ width: 150 }} /></div>} />
        <SRow label="float button" id="fab" t=".ant-float-btn" states={NAV} render={() => <FloatButton._InternalPanelDoNotUseOrYouWillBeFired icon={<QuestionCircleOutlined />} />} />
        <SRow label="float primary" id="fab.primary" t=".ant-float-btn" states={NAV} render={() => <FloatButton._InternalPanelDoNotUseOrYouWillBeFired type="primary" icon={<QuestionCircleOutlined />} />} />
        <SRow label="select option 2" id="sel.option" t=".ant-select-item-option:nth-child(2)" add={(s) => (s === 'hover' ? 'ant-select-item-option-active@.ant-select-item-option:nth-child(2)' : undefined)} states={['rest', 'hover']} render={() => <div style={{ width: 160 }}><Select._InternalPanelDoNotUseOrYouWillBeFired open defaultValue="jack" options={selectOptions.slice(0, 3)} style={{ width: 160 }} /></div>} />
      </Cell>
    </div>
  );
}
