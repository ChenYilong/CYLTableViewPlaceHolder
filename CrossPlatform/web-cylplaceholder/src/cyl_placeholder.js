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
    .stack { display: flex; flex-direction: column; align-items: center; max-width: 320px; }
    img { width: 96px; height: 96px; object-fit: contain; }
    .spinner { width: 32px; height: 32px; border: 3px solid #8e8e9355; border-top-color: #8e8e93; border-radius: 50%;
      animation: spin 0.9s linear infinite; }
    @keyframes spin { to { transform: rotate(360deg); } }
    @media (prefers-reduced-motion: reduce) { .spinner { animation: none; } }
    .title { margin: 12px 0 0; font-size: 1em; font-weight: 400; color: var(--cyl-placeholder-title-color, #333333); }
    .hint { margin: 8px 0 0; font-size: 0.875em; color: var(--cyl-placeholder-text-color, #6c6c70); }
    button { margin-top: 16px; min-width: 140px; min-height: 44px; padding: 0 20px; border: 0; border-radius: 22px;
      font: inherit; color: #ffffff; background: var(--cyl-placeholder-tint-color, #0066cc); cursor: pointer; }
    @media (prefers-color-scheme: dark) {
      .title { color: var(--cyl-placeholder-title-color, #ffffff); }
      .hint { color: var(--cyl-placeholder-text-color, #98989f); }
    }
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
    }

    connectedCallback() {
      this.render();
    }

    attributeChangedCallback() {
      if (this.isConnected) this.render();
    }

    // Built with the DOM, never innerHTML: the texts may come from a server.
    render() {
      const loading = this.hasAttribute('loading');
      const stack = document.createElement('div');
      stack.className = 'stack';
      stack.setAttribute('part', 'stack');
      stack.setAttribute('role', 'status');
      stack.setAttribute('aria-busy', String(loading));
      const add = (tag, className, text) => {
        const node = document.createElement(tag);
        node.className = className;
        node.setAttribute('part', className);
        if (text) node.textContent = text;
        stack.appendChild(node);
        return node;
      };
      if (loading) {
        add('span', 'spinner').setAttribute('aria-hidden', 'true');
      } else if (this.getAttribute('image')) {
        const image = add('img', 'image');
        image.src = this.getAttribute('image');
        image.alt = '';
      }
      if (this.getAttribute('heading')) add('h2', 'title', this.getAttribute('heading'));
      if (!loading && this.getAttribute('hint')) add('p', 'hint', this.getAttribute('hint'));
      if (!loading && this.getAttribute('button-title')) {
        const button = add('button', 'button', this.getAttribute('button-title'));
        button.type = 'button';
        button.addEventListener('click', () => {
          this.dispatchEvent(new CustomEvent('cylaction', { bubbles: true, composed: true }));
        });
      }
      const css = document.createElement('style');
      css.textContent = style;
      this.shadowRoot.replaceChildren(css, stack);
    }
  }

  customElements.define('cyl-placeholder', CYLPlaceholderElement);
})();
