# 网页占位视图 / The web placeholder view

<!-- bound-classes: none -->

<!-- docs-navigation:start -->

| 中文 | English |
| --- | --- |
| [概述](#概述--overview) | [Overview](#概述--overview) |
| [在 iOS 示例里试用](#在-ios-示例里试用--try-it-in-the-ios-example) | [Try it in the iOS example](#在-ios-示例里试用--try-it-in-the-ios-example) |
| [待办](#待办--todo) | [TODO](#待办--todo) |

<!-- docs-navigation:end -->

## 概述 / Overview

| 中文 | English |
| --- | --- |
| `CrossPlatform/web-cylplaceholder` 是占位视图的网页版本：自定义元素 `<cyl-placeholder>`，一个无依赖的普通脚本，npm 包名 `cyl-placeholder-web`（尚未发布）。本版只做占位视图；HUD 与刷新没有网页版本。 | `CrossPlatform/web-cylplaceholder` is the web version of the placeholder view: the custom element `<cyl-placeholder>`, one classic script with no dependencies, npm name `cyl-placeholder-web` (not published). This version has the placeholder view only; the HUD and refresh have no web version. |
| 用法与属性见包内 [README](../CrossPlatform/web-cylplaceholder/README.md)。 | Usage and attributes are in the package's [README](../CrossPlatform/web-cylplaceholder/README.md). |

## 在 iOS 示例里试用 / Try it in the iOS example

| 中文 | English |
| --- | --- |
| `Examples/Example-Scenarios` 的场景页有一个 Web 分区，点 `cyl-placeholder` 打开示例页（WKWebView）。页面与脚本是工程的目录引用，不是副本；文字与图标来自核心的 bundle，跟随示例的语言。 | The Scenarios tab of `Examples/Example-Scenarios` has a Web section; `cyl-placeholder` opens the example page in a WKWebView. The page and the script are folder references of the project, not copies; the texts and the icon come from the core bundle and follow the example's language. |
| 列表为空时显示占位视图；“重试”先显示加载中，再出现数据并隐藏占位视图；“清空”让它再次出现。启动参数 `-CYLWebPlaceholderPage` 直接打开该页。 | An empty list shows the placeholder; Retry shows loading, then rows, and hides it; Clear brings it back. The launch argument `-CYLWebPlaceholderPage` opens the page. |

![Web placeholder view on an iOS 26.5 simulator: empty list, after Retry, after Clear, dark mode](https://raw.githubusercontent.com/ChenYilong/ChenYilong/master/CYLTableViewPlaceHolder/docs/assets/ios-26.5-iphone17pro-web-placeholder-725e829b-20261227-sheet.png)

## 待办 / TODO

| 中文 | English |
| --- | --- |
| TODO：35 个场景与本地化文字尚未进入网页包（核心图标已随包发布）；Android 与 HarmonyOS 的网页示例没有接入；VoiceOver 与大字号未检查；npm 发布等待 owner 同意。 | TODO: the 35 scenarios and localized texts are not in the web package (the core icons ship with it); the Android and HarmonyOS web demos do not host it; VoiceOver and large text sizes are not checked; publishing to npm waits for the owner's approval. |
