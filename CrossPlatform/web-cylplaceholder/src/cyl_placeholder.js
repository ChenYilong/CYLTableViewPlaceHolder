// [CN] CYLPlaceholderView 的网页版本：自定义元素 <cyl-placeholder>。普通脚本，不是 ES 模块，因此在 file:// 页面（WKWebView）里也能加载。
// [EN] The web version of CYLPlaceholderView: the custom element <cyl-placeholder>. A classic script, not an ES module,
//      so it also loads in a file:// page (WKWebView).
(function () {
  'use strict';
  if (typeof customElements === 'undefined' || customElements.get('cyl-placeholder')) return;

  const style = `
    :host { display: flex; box-sizing: border-box; min-height: 320px; padding: 24px 32px;
      align-items: center; justify-content: center; text-align: center; font-family: system-ui, sans-serif; }
    :host([hidden]) { display: none; }
    [hidden] { display: none !important; }
    .stack { display: flex; flex-direction: column; align-items: center; max-width: 320px; }
    img { width: 96px; height: 96px; object-fit: contain; }
    .spinner { width: 32px; height: 32px; border: 3px solid #8e8e9355; border-top-color: #8e8e93; border-radius: 50%;
      animation: spin 0.9s linear infinite; }
    @keyframes spin { to { transform: rotate(360deg); } }
    @media (prefers-reduced-motion: reduce) { .spinner { animation: none; } }
    /* CanvasText follows the page's color-scheme, not the OS setting alone: a light page stays readable in OS dark mode. */
    .title { margin: 12px 0 0; font-size: 1em; font-weight: 400; color: var(--cyl-placeholder-title-color, CanvasText); }
    .hint { margin: 8px 0 0; font-size: 0.875em; color: var(--cyl-placeholder-text-color, CanvasText); opacity: 0.7; }
    button { margin-top: 16px; min-width: 140px; min-height: 44px; padding: 0 20px; border: 0; border-radius: 22px;
      font: inherit; color: #ffffff; background: var(--cyl-placeholder-tint-color, #0066cc); cursor: pointer; }
    button[aria-disabled="true"] { opacity: 0.5; cursor: default; }
    @supports (font: -apple-system-body) { :host { font: -apple-system-body; font-family: -apple-system, sans-serif; } }
  `;

  /**
   * [CN] 图标、标题、说明和按钮组成的占位视图。属性：image、heading、hint、button-title、loading。点击按钮派发 cylaction 事件。
   * [EN] A placeholder of an icon, a title, a hint and a button. Attributes: image, heading, hint, button-title,
   *      loading. The button dispatches a cylaction event.
   */
  class CYLPlaceholderElement extends HTMLElement {
    static get observedAttributes() {
      return ['image', 'heading', 'hint', 'button-title', 'loading'];
    }

    constructor() {
      super();
      this.attachShadow({ mode: 'open' });
      const make = (tag, name, parent) => {
        const node = document.createElement(tag);
        if (name) {
          node.className = name;
          node.setAttribute('part', name);
        }
        parent.appendChild(node);
        return node;
      };
      const css = document.createElement('style');
      css.textContent = style;
      this.shadowRoot.appendChild(css);
      this.stack = make('div', 'stack', this.shadowRoot);
      this.spinner = make('span', 'spinner', this.stack);
      this.spinner.setAttribute('aria-hidden', 'true');
      this.icon = make('img', 'image', this.stack);
      this.icon.alt = '';
      // One status node for the element's life, so a screen reader announces its changes. It holds the texts only.
      this.status = make('div', '', this.stack);
      this.status.setAttribute('role', 'status');
      this.titleLine = make('h2', 'title', this.status);
      this.hintLine = make('p', 'hint', this.status);
      this.button = make('button', 'button', this.stack);
      this.button.type = 'button';
      this.button.addEventListener('click', () => {
        if (this.hasAttribute('loading')) return;
        this.dispatchEvent(new CustomEvent('cylaction', { bubbles: true, composed: true }));
      });
    }

    connectedCallback() {
      this.render();
    }

    attributeChangedCallback() {
      if (this.isConnected) this.render();
    }

    // Only texts, visibility and the icon's address change. textContent, never innerHTML: the texts may come from a server.
    render() {
      const loading = this.hasAttribute('loading');
      const show = (node, value) => {
        const text = value || '';
        node.hidden = !text;
        if (node.textContent !== text) node.textContent = text;
      };
      this.spinner.hidden = !loading;
      const image = loading ? null : this.getAttribute('image');
      this.icon.hidden = !image;
      if (image && this.icon.getAttribute('src') !== image) this.icon.src = image;
      show(this.titleLine, this.getAttribute('heading'));
      show(this.hintLine, loading ? null : this.getAttribute('hint'));
      show(this.button, this.getAttribute('button-title'));
      // aria-disabled, not disabled: a disabled or hidden button would drop the focus it has.
      this.button.setAttribute('aria-disabled', String(loading));
    }
  }

  customElements.define('cyl-placeholder', CYLPlaceholderElement);
})();
