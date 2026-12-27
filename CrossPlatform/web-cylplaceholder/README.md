# cyl-placeholder-web

[CN] CYLTableViewPlaceHolder 占位视图的网页版本：自定义元素 `<cyl-placeholder>`，无依赖。尚未发布到 npm。
[EN] The web version of CYLTableViewPlaceHolder's placeholder view: the custom element `<cyl-placeholder>`, no dependencies. Not published to npm yet.

```html
<script src="node_modules/cyl-placeholder-web/src/cyl_placeholder.js"></script>
<cyl-placeholder heading="Your network isn't working well" hint="Check whether your phone is online"
                 button-title="Retry" image="cloud-off.png"></cyl-placeholder>
<script>
  document.querySelector('cyl-placeholder').addEventListener('cylaction', () => { /* reload */ });
</script>
```

```js
// [CN] 打包工具中按副作用引入 / [EN] With a bundler, import for its side effect
import 'cyl-placeholder-web';
```

| 中文 | English |
| --- | --- |
| `image`：图标地址。作为装饰，读屏忽略。 | `image`: the icon's address. Decorative, hidden from screen readers. |
| `heading`：标题；`hint`：说明。 | `heading`: the title; `hint`: the second line. |
| `button-title`：按钮文字；点击派发 `cylaction` 事件。 | `button-title`: the button's text; a tap dispatches `cylaction`. |
| `loading`：显示转圈与 `heading`，隐藏图标、说明和按钮。 | `loading`: a spinner and `heading`; no icon, hint or button. |
| `hidden`：列表有数据时隐藏。 | `hidden`: set it while the list has rows. |
| 颜色变量：`--cyl-placeholder-title-color`、`--cyl-placeholder-text-color`、`--cyl-placeholder-tint-color`。 | Color variables: `--cyl-placeholder-title-color`, `--cyl-placeholder-text-color`, `--cyl-placeholder-tint-color`. |
| 没有内置文字和图标，由页面提供本地化内容。支持深色模式、减弱动态效果、Apple 设备上的动态字体。 | No built-in texts or icons: the page supplies localized ones. Dark mode, Reduce Motion and Dynamic Type on Apple devices are supported. |

[CN] 浏览器里直接打开 `example/index.html` 即可试用。测试：`npm test`（需要 Chrome，没有则跳过）。
[EN] Open `example/index.html` in a browser to try it. Test: `npm test` (needs Chrome, skipped without it).

MIT, see [LICENSE](LICENSE).
