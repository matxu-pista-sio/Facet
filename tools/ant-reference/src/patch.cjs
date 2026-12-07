// SSR helpers so popups can be rendered inline in a static page.
// 1) @rc-component/portal renders nothing on the server -> render children inline.
// 2) @rc-component/select's useOpen forces open=false until mounted (SSR guard) -> honour `open`.
// Must be required before antd.
const React = require('react');
const portal = require('@rc-component/portal');

portal.default = function InlinePortal(props) {
  if (!props.open) return null;
  return React.createElement('div', { className: 'ssr-portal' }, props.children);
};

const useOpenMod = require('@rc-component/select/lib/hooks/useOpen');
const { useControlledState } = require('@rc-component/util');

useOpenMod.default = function useOpenSSR(defaultOpen, propOpen, onOpen, postOpen) {
  const [stateOpen] = useControlledState(defaultOpen, propOpen);
  const mergedOpen = postOpen(stateOpen);
  return [stateOpen, mergedOpen, () => {}, false];
};

module.exports = { patched: true };
