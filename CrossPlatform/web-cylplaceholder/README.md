# cyl-placeholder-web

[CN] CYLTableViewPlaceHolder 占位视图的网页版本：自定义元素 `<cyl-placeholder>`，无依赖。尚未发布到 npm。
[EN] The web version of CYLTableViewPlaceHolder's placeholder view: the custom element `<cyl-placeholder>`, no dependencies. Not published to npm yet.

```html
<script src="node_modules/cyl-placeholder-web/src/cyl_placeholder.js"></script>
<cyl-placeholder heading="Your network isn't working well" hint="Check whether your phone is online"
                 button-title="Retry" image="node_modules/cyl-placeholder-web/src/images/cloud_off.png"></cyl-placeholder>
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
| `loading`：显示转圈与 `heading`，隐藏图标和说明；按钮保留焦点但停用（`aria-disabled`）。 | `loading`: a spinner and `heading`; no icon or hint; the button stays, keeps focus and is disabled (`aria-disabled`). |
| `hidden`：列表有数据时隐藏。 | `hidden`: set it while the list has rows. |
| 颜色变量：`--cyl-placeholder-title-color`、`--cyl-placeholder-text-color`、`--cyl-placeholder-tint-color`。 | Color variables: `--cyl-placeholder-title-color`, `--cyl-placeholder-text-color`, `--cyl-placeholder-tint-color`. |
| 核心图标随包发布在 `src/images/`（与 iOS 相同的文件），例如 `src/images/cloud_off.png`。 | The core icons ship in `src/images/` (the same files as iOS), for example `src/images/cloud_off.png`. |
| 图标与 iOS 文件一致，未修改：`src/images/<name>.png` 即 iOS 的 `CYLPlaceholder<Name>@2x.png`（`empty.png` 例外：它是 `CYLPlaceholderEmpty.png`，没有 `@2x`）。Material Design 图标为 Apache-2.0（`LICENSE.material-design-icons`、`NOTICE.material-design-icons`、`ICON-SOURCES.material-design-icons`）；`status_fail.png` 来自 CYLChatKit（MIT，`LICENSE.CYLChatKit`）；`empty.png` 来自 KLTableViewAndCollectionViewPlaceholder（MIT，`LICENSE.placeholder-third-party`）。 | The icons are unmodified iOS files: `src/images/<name>.png` is iOS `CYLPlaceholder<Name>@2x.png` (except `empty.png`, which is `CYLPlaceholderEmpty.png`, with no `@2x`). The Material Design icons are Apache-2.0 (`LICENSE.material-design-icons`, `NOTICE.material-design-icons`, `ICON-SOURCES.material-design-icons`); `status_fail.png` is from CYLChatKit (MIT, `LICENSE.CYLChatKit`); `empty.png` is from KLTableViewAndCollectionViewPlaceholder (MIT, `LICENSE.placeholder-third-party`). |
| 没有内置文字，默认也不设图标，由页面提供本地化内容。支持减弱动态效果、Apple 设备上的动态字体。深色页面上文字颜色跟随页面的 `color-scheme`，图片保持原样：随包图标多为黑色模板图，不会自动变色，需由页面处理（示例在系统深色时用 `cyl-placeholder::part(image) { filter: invert(1); }`）。 | No built-in texts and no default icon: the page supplies localized texts and picks the icon. Reduce Motion and Dynamic Type on Apple devices are supported. On a dark page the text colors follow the page's `color-scheme`, but the image is drawn as it is: most shipped icons are black template images and are not recolored, so the page does that (the example uses `cyl-placeholder::part(image) { filter: invert(1); }` when the system is dark). |

[CN] 浏览器里直接打开 `example/index.html` 即可试用。测试：`npm test`（需要 Chrome，没有则跳过）。
[EN] Open `example/index.html` in a browser to try it. Test: `npm test` (needs Chrome, skipped without it).

MIT, see [LICENSE](LICENSE).
