# 发布到各平台 / Publishing the platforms

<!-- bound-classes: none -->

| 中文 | English |
| --- | --- |
| 模仿 CYLDeallocBlockExecutor 的 `docs/Publishing-Platforms.md`（分支 `feat/platform-publish`），改成本仓库的包、密钥和步骤。GitHub 上的名字（密钥、环境、变量、工作流）与兄弟仓库保持一致：同名同义，不另起名字。 | Modeled on `docs/Publishing-Platforms.md` of CYLDeallocBlockExecutor (branch `feat/platform-publish`), rewritten for this repository's packages, secrets and steps. The names on GitHub (secrets, environment, variables, workflows) match the sibling repository: same name, same meaning, no new names. |
| **状态（2026-12-07）：iOS 由标签自动发布；其余平台还没有上传到任何注册中心，也没有自动化脚本和工作流。** 发布、注册名字和创建密钥由 owner 做；注册中心里的版本不能替换。 | **Status (2026-12-07): iOS is published by the tag; no other platform has been uploaded to any registry, and there is no script or workflow for them yet.** Publishing, registering names and creating secrets are the owner's; a registry version can never be replaced. |

## 发布到哪里 / What is published where

| 平台 / Platform | 注册中心 / Registry | 包 / Package | 状态 / State |
| --- | --- | --- | --- |
| iOS（SwiftPM） | 镜像仓库 `ChenYilong/CYLTableViewPlaceHolder-Swift` | `CYLTableViewPlaceHolder-Swift`，标签 = podspec 的 `s.version`（现在 `2.0.1`；镜像上只有 `2.0.0`） / tag = podspec `s.version` (now `2.0.1`; the mirror has only `2.0.0`) | 自动：`release.yml`，密钥 `SWIFT_MIRROR_TOKEN` / automatic: `release.yml`, secret `SWIFT_MIRROR_TOKEN` |
| iOS（GitHub release、Carthage） | GitHub release | `CYLTableViewPlaceHolder.xcframework.zip` | 自动：`release.yml` / automatic: `release.yml` |
| iOS（CocoaPods） | trunk | `CYLTableViewPlaceHolder` | **不可用：** trunk 自 2026-12-02 起只读；`release.yml` 的 trunk 步骤默认跳过，仅当仓库变量 `CYL_TRUNK_PUSH` 为 `1` 才运行 / **not possible:** trunk has been read-only since 2026-12-02; the trunk step of `release.yml` is skipped unless the repository variable `CYL_TRUNK_PUSH` is `1` |
| Android | Maven Central（Central Portal） | `io.github.chenyilong:cyltableviewplaceholder` 和 / and `io.github.chenyilong:cyltableviewplaceholder-refresh`，版本默认 / default version `0.1.0`（`-PcylPlaceholderVersion`） | 未接线 / not wired |
| React Native | npm | `react-native-cylplaceholder`（`0.0.1`） | 未接线 / not wired |
| 微信小程序 / Mini Program | npm | `cyl-placeholder-miniprogram`（`0.2.0`） | 未接线 / not wired |
| Flutter | pub.dev | `flutter_cylplaceholder`（`0.0.1`，现为 `publish_to: none`） / now `publish_to: none` | 未接线 / not wired |
| HarmonyOS | OpenHarmony 三方库中心（ohpm） | `cylplaceholder`（`0.1.0`） | 手工 / by hand |

| 中文 | English |
| --- | --- |
| "Gradle" 使用者从 Maven Central 取 Android 包，不需要 Gradle 插件门户的密钥（那只用于 Gradle 插件）。 | "Gradle" users take the Android package from Maven Central, so no Gradle Plugin Portal key is needed (that portal is only for Gradle plugins). |
| 名字检查（2026-12-07，注册中心返回 404 即空闲）：npm `react-native-cylplaceholder`、`cyl-placeholder-miniprogram` 空闲；pub.dev `flutter_cylplaceholder` 空闲；Maven Central 的 `io/github/chenyilong/` 已存在（只有 `cyl-dealloc-block-executor-core` 与 `-android`），`cyltableviewplaceholder` 目录不存在。名字可能被别人抢先，先注册。 | Names checked on 2026-12-07 (free means the registry answered 404): npm `react-native-cylplaceholder` and `cyl-placeholder-miniprogram` are free; pub.dev `flutter_cylplaceholder` is free; the Maven Central path `io/github/chenyilong/` exists (only `cyl-dealloc-block-executor-core` and `-android`), the `cyltableviewplaceholder` directory does not. Anyone can take a name first: register early. |

## 卡点：先发布 CYLTabBarController 的包 / Blockers: CYLTabBarController's packages come first

| 中文 | English |
| --- | --- |
| 本库依赖 CYLTabBarController 的模块，而这些模块还没有出现在各注册中心，所以下面的包现在即使上传也无法被使用者解析。 | This library depends on CYLTabBarController modules that are not on the registries yet, so the packages below could not be resolved by users even if uploaded now. |
| Android：POM 依赖 `io.github.chenyilong:cyltabbarcontroller-animateditem` 和 `cyltabbarcontroller-badge`；2026-12-07 Maven Central 的该 group 下只有 Dealloc 的两个模块。 | Android: the POM depends on `io.github.chenyilong:cyltabbarcontroller-animateditem` and `cyltabbarcontroller-badge`; on 2026-12-07 that group on Maven Central has only the two Dealloc modules. |
| Flutter：`pubspec.yaml` 用 git 依赖 `flutter_cyltabbar`（按 commit）。pub.dev 不接受带 git 依赖的包，所以要等 `flutter_cyltabbar` 先发布到 pub.dev，再改成版本依赖，并去掉 `publish_to: none`。 | Flutter: `pubspec.yaml` takes `flutter_cyltabbar` by git commit. pub.dev does not accept a package with a git dependency, so `flutter_cyltabbar` has to be on pub.dev first; then switch to a version dependency and remove `publish_to: none`. |
| React Native：`peerDependencies` 里有 `react-native-cyltabbar`（`*`），iOS podspec 依赖 `CYLTableViewPlaceHolder`（trunk 只读，使用者要按 `:git` 与 `:tag` 引入）。 | React Native: `peerDependencies` has `react-native-cyltabbar` (`*`); the iOS podspec depends on `CYLTableViewPlaceHolder` (trunk is read-only, so users name it with `:git` and `:tag`). |
| HarmonyOS：`oh-package.json5` 依赖 `file:../cylanimateditem` 与 `file:../cylbadge`。本机没有 DevEco 和 ohpm，`file:` 依赖能否发布**未验证**；预计要先发布这两个包。 | HarmonyOS: `oh-package.json5` depends on `file:../cylanimateditem` and `file:../cylbadge`. This machine has no DevEco or ohpm, so whether `file:` dependencies can be published is **UNVERIFIED**; expect those two packages to be published first. |
| 需要 CYLTabBarController 会话告知：各包的发布时间与坐标（见它的发布文档）。 | Ask the CYLTabBarController session for the date and coordinates of each package (see its publishing document). |

## GitHub 上的密钥、环境和变量 / Secrets, environment and variables on GitHub

| 中文 | English |
| --- | --- |
| 与 CYLDeallocBlockExecutor、CYLTabBarController 同名同义。放在仓库（Settings > Secrets and variables > Actions）或环境 `release`；带 `environment: release` 的任务两处都能读到，所以已在仓库级设置的密钥不用改。环境（Settings > Environments，自己做必需审批人）只在不可逆上传前加一道审批。再加一条标签规则（Settings > Rules），只有你能创建 `x.y.z` 标签。 | Same names and meaning as CYLDeallocBlockExecutor and CYLTabBarController. Put them in the repository (Settings > Secrets and variables > Actions) or in the environment `release`; a job with `environment: release` reads both, so secrets already set at repository level need no change. The environment (Settings > Environments, yourself as required reviewer) only adds an approval before irreversible uploads. Add a tag ruleset (Settings > Rules) so that only you can create `x.y.z` tags. |

| 名字 / Name | 类型 / Kind | 内容 / What | 用于 / Needed for | 状态 / State |
| --- | --- | --- | --- | --- |
| `SWIFT_MIRROR_TOKEN` | 密钥 / secret | 细粒度令牌，只对 `ChenYilong/CYLTableViewPlaceHolder-Swift` 有 contents: write / fine-grained token, contents: write on `ChenYilong/CYLTableViewPlaceHolder-Swift` only | iOS 镜像 / iOS mirror | `release.yml` 读取它，旧名 `SPM_MIRROR_TOKEN` 作后备 / read by `release.yml`, the old name `SPM_MIRROR_TOKEN` is the fallback |
| `CYL_TRUNK_PUSH` | 变量 / variable | `1` 才运行 trunk 步骤 / `1` runs the trunk step | CocoaPods | 不设置（trunk 只读） / leave unset (trunk is read-only) |
| `COCOAPODS_TRUNK_TOKEN` | 密钥 / secret | trunk 令牌 / trunk token | CocoaPods | 现在用不上 / unused now |
| `MAVEN_CENTRAL_USERNAME` | 密钥 / secret | Central Portal 用户令牌的用户名一半 / username half of the Portal user token | Android | 待创建，可与兄弟仓库用同一个值 / to create, the value can be the sibling's |
| `MAVEN_CENTRAL_PASSWORD` | 密钥 / secret | 用户令牌的密码一半 / password half | Android | 同上 / same |
| `SIGNING_KEY` | 密钥 / secret | 带 ASCII 保护的私有 PGP 密钥（`gpg --armor --export-secret-keys <id>`） / armored private PGP key | Android | 同上 / same |
| `SIGNING_PASSWORD` | 密钥 / secret | 密钥口令 / the key's passphrase | Android | 同上 / same |
| `NPM_TOKEN` | 密钥 / secret | npm 细粒度令牌，读写，绕过 2FA / granular token, read and write, bypassing 2FA | npm，直到配置好 trusted publisher / until a trusted publisher exists | 待创建 / to create |
| 环境 / environment `release` | 环境 / environment | 必需审批人：你自己 / required reviewer: yourself | 所有不可逆上传 / every irreversible upload | 待创建（首次运行时 GitHub 会创建） / to create (GitHub creates it on the first run) |

| 中文 | English |
| --- | --- |
| 其余不需要：npm（首次发布之后）与 pub.dev 用 GitHub 的 OIDC 令牌（任务要有 `id-token: write`）；JitPack 不需要密钥。GitHub 的密钥只能写不能读回，所以签名密钥要从拥有它的电脑再导出一次。 | Nothing else: npm (after the first publish) and pub.dev use GitHub's OIDC token (the job needs `id-token: write`); JitPack needs no secret. A GitHub secret can only be written, never read back, so the signing key has to be exported again from the computer that holds it. |
| **Maven Central 必须签名**：缺少 `.asc` 的文件会被拒绝；用户令牌只表示谁在上传。找回兄弟仓库用的密钥：`gpg --list-secret-keys --keyid-format long`，`gpg --armor --export-secret-keys <KEY_ID>`，公钥用 `gpg --keyserver hkps://keyserver.ubuntu.com --send-keys <KEY_ID>` 上传（用 `hkps://`，走 443 端口；无法联网时在 https://keyserver.ubuntu.com/#submitKey 粘贴公钥）。不要提交或打印私钥。这台 Mac 没有 `gpg`，也没有现成的密钥（见 CYLDeallocBlockExecutor 同名文档的检查）。 | **Maven Central requires signatures**: a file without its `.asc` is refused; the user token only says who uploads. To find the key the sibling repositories use: `gpg --list-secret-keys --keyid-format long`, `gpg --armor --export-secret-keys <KEY_ID>`, and upload the public key with `gpg --keyserver hkps://keyserver.ubuntu.com --send-keys <KEY_ID>` (use `hkps://`, port 443; without network access paste the public key at https://keyserver.ubuntu.com/#submitKey). Never commit or print the private key. This Mac has no `gpg` and no key (see the check in the same-named CYLDeallocBlockExecutor document). |

## 各平台注册 / Registration, per platform

| 平台 / Platform | 步骤 / Steps |
| --- | --- |
| Maven Central（Android） | 1. 兄弟仓库已用 `io.github.chenyilong`：命名空间、用户令牌和签名密钥是按账号而不是按仓库的，直接复用。2. 否则：https://central.sonatype.com 用 GitHub 登录，Namespaces 添加 `io.github.chenyilong`，按提示创建验证仓库后验证，再删除。3. Account > Generate User Token，得到 `MAVEN_CENTRAL_USERNAME` 与 `MAVEN_CENTRAL_PASSWORD`。4. 首次用 `publishingType=USER_MANAGED`：部署停在 Portal，等你按 Publish。**本仓库的 Gradle 文件只有 `maven-publish`（`publishToMavenLocal`），没有签名和 Central 上传**；要接线时参考 CYLDeallocBlockExecutor 的 `scripts/publish-platforms.sh`，并且前提是 CYLTabBarController 的两个依赖已在 Central。 / 1. The sibling repositories already use `io.github.chenyilong`: namespace, user token and signing key are per account, not per repository, so reuse them. 2. Otherwise: sign in at https://central.sonatype.com with GitHub, add the namespace `io.github.chenyilong`, create the verification repository it names, verify, then delete it. 3. Account > Generate User Token gives `MAVEN_CENTRAL_USERNAME` and `MAVEN_CENTRAL_PASSWORD`. 4. The first upload uses `publishingType=USER_MANAGED`: the deployment waits in the Portal until you press Publish. **This repository's Gradle files have only `maven-publish` (`publishToMavenLocal`), no signing and no Central upload**; to wire it, follow CYLDeallocBlockExecutor's `scripts/publish-platforms.sh`, and only after CYLTabBarController's two dependencies are on Central. |
| npm（React Native、小程序 / Mini Program） | 1. 创建 npm 账号，开 2FA，创建细粒度令牌（读写）作 `NPM_TOKEN`。2. 首次发布时包还不存在，无法配置 trusted publisher，所以首次用 `NPM_TOKEN`。3. 首次发布成功后：npmjs.com > 包 > Settings > Trusted Publisher：GitHub Actions，用户 `ChenYilong`，仓库 `CYLTableViewPlaceHolder`，工作流文件 `publish-platforms.yml`（兄弟仓库同名；本仓库还没有这个文件），环境 `release`；然后删除 `NPM_TOKEN`。要求 npm 11.5.1+、Node 22.14+、GitHub 托管运行器，`repository.url` 等于 GitHub 仓库；`actions/setup-node` 不要设 `registry-url`（它会设 `NODE_AUTH_TOKEN` 而破坏 OIDC）。4. 两个 `package.json` 都有 `repository`，且没有 `private`；小程序包的 `repository.directory` 已指向子目录。 / 1. Create an npm account with 2FA and a granular token (read and write) as `NPM_TOKEN`. 2. The first publish cannot use a trusted publisher (the package does not exist yet), so it uses `NPM_TOKEN`. 3. After the first publish: npmjs.com > the package > Settings > Trusted Publisher: GitHub Actions, user `ChenYilong`, repository `CYLTableViewPlaceHolder`, workflow file `publish-platforms.yml` (same name as the sibling; this repository does not have the file yet), environment `release`; then delete `NPM_TOKEN`. Needs npm 11.5.1+, Node 22.14+, GitHub-hosted runners, `repository.url` equal to the GitHub repository; do not give `actions/setup-node` a `registry-url` (it sets `NODE_AUTH_TOKEN` and defeats OIDC). 4. Both `package.json` files have `repository` and no `private`; the Mini Program package's `repository.directory` already names its subfolder. |
| pub.dev（Flutter） | 1. 用 Google 账号登录 https://pub.dev，首个版本手工发布：`dart pub publish`（先 `--dry-run`）。2. 包页面 > Admin > Automated publishing：GitHub Actions，仓库 `ChenYilong/CYLTableViewPlaceHolder`，标签模式 `{{version}}`（我们的标签是不带前缀的 `x.y.z`；无前缀的模式**未验证**），并要求环境 `release`。3. 前提见"卡点"：先去掉 git 依赖和 `publish_to: none`。因为任何能推送匹配标签的人都能发布，所以保留标签规则。 / 1. Sign in at https://pub.dev with a Google account; publish the first version by hand: `dart pub publish` (with `--dry-run` first). 2. Package page > Admin > Automated publishing: GitHub Actions, repository `ChenYilong/CYLTableViewPlaceHolder`, tag pattern `{{version}}` (our tags are bare `x.y.z`; a pattern without a prefix is **UNVERIFIED**), and require the environment `release`. 3. Prerequisite from "Blockers": drop the git dependency and `publish_to: none` first. Anyone who can push a matching tag can publish, so keep the tag ruleset. |
| HarmonyOS（ohpm） | 不进 CI：HAR 用 DevEco Studio 构建，`ohpm publish` 交互式询问私钥口令，我没找到非交互的文档方式。每个版本手工做一次：在 OpenHarmony 三方库中心注册，`ssh-keygen -m PEM -t RSA -b 4096`（口令不能为空），在个人中心上传公钥，`ohpm config set key_path <私钥>`，`ohpm config set publish_id <id>`，构建 HAR，设置版本，`ohpm publish <har>`，之后人工审核。**未验证**：本机没有 DevEco 和 ohpm。 / Not in CI: the HAR is built with DevEco Studio and `ohpm publish` asks for the private key's passphrase interactively; I found no documented non-interactive way. By hand, once per version: register at the OpenHarmony third-party library center, `ssh-keygen -m PEM -t RSA -b 4096` (the passphrase must not be empty), upload the public key in the personal center, `ohpm config set key_path <private key>`, `ohpm config set publish_id <id>`, build the HAR, set its version, `ohpm publish <har>`; a manual review follows. **UNVERIFIED**: no DevEco or ohpm on this machine. |

## 发布顺序 / Release order

| 中文 | English |
| --- | --- |
| 1. **iOS（现在就能做）**：在干净的 `origin/master` 上运行 `scripts/release-tag.sh <x.y.z>`（`x.y.z` 等于 podspec 的 `s.version`）：先给镜像打标签，再给本仓库打标签，推送标签后 `release.yml` 运行（`spm-check`、`mirror`、`tags`、GitHub release、Carthage 包）。发布标签总是两个仓库一起（owner 规则，2026-12-06）。检查：`scripts/release-tag.sh --check <x.y.z>`。 | 1. **iOS (possible now):** on a clean `origin/master` run `scripts/release-tag.sh <x.y.z>` (`x.y.z` equals the podspec `s.version`): it tags the mirror first, then this repository, and the tag push runs `release.yml` (`spm-check`, `mirror`, `tags`, GitHub release, Carthage package). A release tag always goes to both repositories (owner's rule, 2026-12-06). Check with `scripts/release-tag.sh --check <x.y.z>`. |
| 2. **等 CYLTabBarController 的包上线**（见"卡点"），再做其余平台。 | 2. **Wait for CYLTabBarController's packages** (see "Blockers") before the other platforms. |
| 3. **创建密钥和环境**（上表）；注册名字；首次发布前确认名字仍空闲。 | 3. **Create the secrets and the environment** (table above); register the names; check again before the first publish that they are still free. |
| 4. **加工作流和脚本**：`publish-platforms.yml` 与 `scripts/publish-platforms.sh` 还不存在，写法参考 CYLDeallocBlockExecutor 的同名文件（每个平台先问注册中心版本是否已存在，已存在就跳过，所以失败的平台可以用同一个标签重跑）。代理会话推送不了工作流文件（缺少 `workflow` 权限），所以工作流放在 `docs/todo/` 里，由 owner 用 GitHub 的 "Add file" 放进 `.github/workflows/`；标签推送运行的是被标记提交里的工作流文件，所以它必须在被标记的提交里。 | 4. **Add the workflow and script:** `publish-platforms.yml` and `scripts/publish-platforms.sh` do not exist yet; follow the same-named files of CYLDeallocBlockExecutor (each platform first asks its registry whether the version exists and skips it if so, so a failed platform can be re-run with the same tag). Agent sessions cannot push workflow files (no `workflow` scope), so the workflow goes in `docs/todo/` and the owner puts it in `.github/workflows/` with GitHub's "Add file"; a tag push runs the workflow file of the tagged commit, so it must be in the tagged commit. |
| 5. **读运行结果**：Maven Central 的部署停在 Portal，VALIDATED 之后按 Publish；npm 首次成功后配置 trusted publisher 并删除 `NPM_TOKEN`；pub.dev 首个版本手工；HarmonyOS 手工。 | 5. **Read the run:** the Maven Central deployment waits in the Portal, press Publish once it shows VALIDATED; after the first npm publish configure the trusted publisher and delete `NPM_TOKEN`; the first pub.dev version by hand; HarmonyOS by hand. |
| 6. **发布之后**：`docs/Android-Port.md`、`README.md` 的安装说明写上新坐标；CocoaPods 使用者的 Podfile 示例保持 `:git` 与 `:tag`。 | 6. **Afterwards:** write the new coordinates into the install notes of `docs/Android-Port.md` and `README.md`; the CocoaPods Podfile example keeps `:git` and `:tag`. |

## 已核实与未核实 / Checked and unchecked

| 中文 | English |
| --- | --- |
| 已核实（2026-12-07）：注册中心里的名字空闲（上面的 404）；Maven Central 上没有 CYLTabBarController 的 `animateditem` 与 `badge`；各 `package.json`、`pubspec.yaml`、`oh-package.json5` 的名字和版本；`release.yml` 里的密钥名、变量名和任务（`spm-check`、`mirror`、`tags`）；镜像仓库现有标签只有 `2.0.0`。 | Checked (2026-12-07): the names are free on the registries (the 404s above); CYLTabBarController's `animateditem` and `badge` are not on Maven Central; the names and versions in each `package.json`, `pubspec.yaml` and `oh-package.json5`; the secret names, variable names and jobs in `release.yml` (`spm-check`, `mirror`, `tags`); the mirror has only the tag `2.0.0`. |
| **未核实：** 签名（本机没有 `gpg`）、上传到 Central Portal、npm 与 pub.dev 的首次发布、pub.dev 无前缀标签模式、HarmonyOS 的全部步骤、`file:` 依赖能否发布、两个 Gradle 模块在 Central 上的 POM 校验。尚未运行过任何发布工作流。 | **Unchecked:** signing (no `gpg` on this machine), the upload to the Central Portal, the first npm and pub.dev publishes, pub.dev's prefix-less tag pattern, every HarmonyOS step, whether `file:` dependencies can be published, the POM validation of the two Gradle modules on Central. No publishing workflow has run yet. |

## 需要 owner 决定 / Decisions for the owner

| 中文 | English |
| --- | --- |
| 1. 包名：npm `react-native-cylplaceholder`、`cyl-placeholder-miniprogram`，pub.dev `flutter_cylplaceholder`，Maven `io.github.chenyilong:cyltableviewplaceholder`（和 `-refresh`）。首次发布之后无法改名。 | 1. The names: npm `react-native-cylplaceholder` and `cyl-placeholder-miniprogram`, pub.dev `flutter_cylplaceholder`, Maven `io.github.chenyilong:cyltableviewplaceholder` (and `-refresh`). A name cannot be changed after the first publish. |
| 2. 版本号：Android 默认 `0.1.0`，React Native `0.0.1`，小程序 `0.2.0`，Flutter `0.0.1`，HarmonyOS `0.1.0`，iOS `2.0.1`。是否统一成同一个版本号（默认：不统一，各包按自己的版本）。 | 2. Versions: Android default `0.1.0`, React Native `0.0.1`, Mini Program `0.2.0`, Flutter `0.0.1`, HarmonyOS `0.1.0`, iOS `2.0.1`. Whether to unify them (default: no, each package keeps its own version). |
| 3. 是否现在就发布 iOS 的 `2.0.1`（镜像目前停在 `2.0.0`）：默认是，只需要 `scripts/release-tag.sh 2.0.1`。 | 3. Whether to release iOS `2.0.1` now (the mirror stops at `2.0.0`): default yes, with `scripts/release-tag.sh 2.0.1` only. |
