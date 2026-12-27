// The app shell of the iOS example (CYLScenarioAppDelegate + CYLScenarioTabBarController): CYLTabBarController (its
// HarmonyOS port, module cyltabbar) with five tabs (Scenarios, Animations, Flows, Feed, Refresh) tinted systemTeal and
// the raised teal plus button at index 3 (image 66, center Y -24) that presents the Publish page. The SF Symbols are
// replaced by the mini program's SVG icons. The bar starts in Liquid Glass (common/ExampleStyle.ets holds the switch),
// over the example's gradient with waves. Since 2026-12-11 iOS has four tabs (an iPhone's tab bar shows at most five
// items); Refresh is an entry of Scenarios there.
// Every pushed page lives on one NavPathStack (common/Routes.ets). Choosing a language rebuilds the whole interface
// and goes back to the first tab, as the iOS example's cyl_setRootViewControllerProvider does.
import { CYLPlaceholderSharedHUD } from 'cyl-table-view-place-holder';
import { EXAMPLE_GENERATION_KEY, applyStoredLanguage, effectiveLanguage, t } from '../common/L10n';
import { Route, RouteParam, pathStack, push } from '../common/Routes';
import { UiColor } from '../common/Ui';
import { CYLExampleBackdrop, EXAMPLE_FLAT_KEY, tabBarStyleType } from '../common/ExampleStyle';
import { ScenariosTab } from './ScenariosTab';
import { AnimationsTab } from './AnimationsTab';
import { FlowsTab } from './FlowsTab';
import { FeedTab } from './FeedTab';
import { RefreshTab } from './RefreshTab';
import { PublishPage } from './PublishPage';
import { ScenarioDetailPage } from './ScenarioDetailPage';
import { SupportPage } from './SupportPage';
import { ConfigurationPage } from './ConfigurationPage';
import { TextFilePage } from './TextFilePage';
import { AnimationDetailPage } from './AnimationDetailPage';
import { RiveInputsPage } from './RiveInputsPage';
import { FlowDetailPage } from './FlowDetailPage';
import { CollectionFlowPage } from './CollectionFlowPage';
import { StatusBarPage } from './StatusBarPage';
import { HUDPage } from './HUDPage';
import { HUDLifecyclePage } from './HUDLifecyclePage';
import { RefreshIconsPage } from './RefreshIconsPage';
import { RefreshIconDemoPage } from './RefreshIconDemoPage';
import { RefreshTablePage } from './RefreshTablePage';
import { RefreshTestPage } from './RefreshTestPage';
import { RefreshCollectionPage } from './RefreshCollectionPage';
import { RefreshWebPage } from './RefreshWebPage';
import { RefreshI18nPage } from './RefreshI18nPage';
import { RefreshStylesPage } from './RefreshStylesPage';
import { RefreshEasyPage } from './RefreshEasyPage';
import { CYLPlusButton, CYLTabBarController, CYLTabBarItemAttributes } from 'cyl-tab-bar-controller';

/** One tab: identifier, title key and the icons (rawfile/example/tab, from the mini program). */
class Tab {
  identifier: string;
  titleKey: string;
  icon: Resource;
  selectedIcon: Resource;

  constructor(identifier: string, titleKey: string, icon: Resource, selectedIcon: Resource) {
    this.identifier = identifier;
    this.titleKey = titleKey;
    this.icon = icon;
    this.selectedIcon = selectedIcon;
  }
}

const TABS: Tab[] = [
  new Tab('scenarios', 'CYLScenarioTabScenarios', $rawfile('example/tab/stack.svg'),
    $rawfile('example/tab/stack_selected.svg')),
  new Tab('animations', 'CYLScenarioTabAnimations', $rawfile('example/tab/sparkles.svg'),
    $rawfile('example/tab/sparkles_selected.svg')),
  new Tab('flows', 'CYLScenarioSectionFlows', $rawfile('example/tab/branch.svg'),
    $rawfile('example/tab/branch_selected.svg')),
  new Tab('feed', 'CYLScenarioTabFeed', $rawfile('example/tab/bubbles.svg'),
    $rawfile('example/tab/bubbles_selected.svg')),
  new Tab('refresh', 'CYLScenarioTabRefresh', $rawfile('example/tab/refresh.svg'),
    $rawfile('example/tab/refresh_selected.svg')),
];

/** The plus button (indexOfPlusButtonInTabBar 3, image 66, center Y -24). */
function plusButton(): CYLPlusButton {
  return {
    image: $rawfile('example/tab/plus.svg'),
    title: t('CYLScenarioActionPublish'),
    index: 3,
    imageSize: 66,
    centerYOffset: -24,
    identifier: 'plus',
  };
}

function tabAttributes(): CYLTabBarItemAttributes[] {
  return TABS.map((tab: Tab): CYLTabBarItemAttributes => {
    return {
      title: t(tab.titleKey), image: tab.icon, selectedImage: tab.selectedIcon, identifier: tab.identifier
    };
  });
}

@Entry
@Component
struct Index {
  @StorageLink(EXAMPLE_GENERATION_KEY) @Watch('onLanguageChanged') generation: number = 0;
  @StorageLink(EXAMPLE_FLAT_KEY) flat: boolean = false;
  @State selected: number = 0;
  private stack: NavPathStack = pathStack();

  aboutToAppear(): void {
    applyStoredLanguage(this.getUIContext().getHostContext()!);
    CYLPlaceholderSharedHUD().containerView = this.getUIContext();
  }

  /** setLanguage: back to the first tab, every page closed, every text rebuilt. */
  onLanguageChanged(): void {
    this.stack.clear(false);
    this.selected = 0;
  }

  @Builder
  routes(name: string, param: Object) {
    if (name === Route.Publish) {
      PublishPage()
    } else if (name === Route.ScenarioDetail) {
      ScenarioDetailPage({ param: param as RouteParam })
    } else if (name === Route.Support) {
      SupportPage()
    } else if (name === Route.Configuration) {
      ConfigurationPage({ param: param as RouteParam })
    } else if (name === Route.TextFile) {
      TextFilePage({ param: param as RouteParam })
    } else if (name === Route.AnimationDetail) {
      AnimationDetailPage({ param: param as RouteParam })
    } else if (name === Route.RiveInputs) {
      RiveInputsPage({ param: param as RouteParam })
    } else if (name === Route.FlowDetail) {
      FlowDetailPage({ param: param as RouteParam })
    } else if (name === Route.CollectionFlow) {
      CollectionFlowPage({ param: param as RouteParam })
    } else if (name === Route.StatusBar) {
      StatusBarPage({ param: param as RouteParam })
    } else if (name === Route.HUD) {
      HUDPage({ param: param as RouteParam })
    } else if (name === Route.HUDLifecycle) {
      HUDLifecyclePage({ param: param as RouteParam })
    } else if (name === Route.RefreshIcons) {
      RefreshIconsPage({ param: param as RouteParam })
    } else if (name === Route.RefreshIconDemo) {
      RefreshIconDemoPage({ param: param as RouteParam })
    } else if (name === Route.RefreshTable) {
      RefreshTablePage({ param: param as RouteParam })
    } else if (name === Route.RefreshTest) {
      RefreshTestPage({ param: param as RouteParam })
    } else if (name === Route.RefreshCollection) {
      RefreshCollectionPage({ param: param as RouteParam })
    } else if (name === Route.RefreshWeb) {
      RefreshWebPage({ param: param as RouteParam })
    } else if (name === Route.RefreshI18n) {
      RefreshI18nPage({ param: param as RouteParam })
    } else if (name === Route.RefreshStyles) {
      RefreshStylesPage({ param: param as RouteParam })
    } else if (name === Route.RefreshEasy) {
      RefreshEasyPage({ param: param as RouteParam })
    }
  }

  @Builder
  tabContent(identifier: string) {
    if (identifier === 'scenarios') {
      ScenariosTab()
    } else if (identifier === 'animations') {
      AnimationsTab()
    } else if (identifier === 'flows') {
      FlowsTab()
    } else if (identifier === 'feed') {
      FeedTab()
    } else {
      RefreshTab()
    }
  }

  @Builder
  shell() {
    Stack() {
      // The gradient and the waves lie behind the whole controller, so the Liquid Glass bar floats over them too.
      CYLExampleBackdrop()
      CYLTabBarController({
        tabBarStyleType: tabBarStyleType(this.flat),
        tabBarItemsAttributes: tabAttributes(),
        plusButton: plusButton(),
        selectedIndex: $selected,
        tintColor: UiColor.teal,
        unselectedColor: UiColor.gray,
        plusButtonAction: () => push(Route.Publish, new RouteParam()),
        pageBuilder: (index: number, identifier: string) => {
          this.tabContent(identifier)
        },
      })
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Navigation(this.stack) {
      // Keyed by the language generation and the style: either builds every tab again.
      ForEach([this.generation + (this.flat ? '-flat' : '-glass')], (key: string) => {
        this.shell()
      }, (key: string) => 'shell-' + key)
    }
    .hideTitleBar(true)
    .hideToolBar(true)
    .mode(NavigationMode.Stack)
    .navDestination(this.routes)
    .backgroundColor(UiColor.groupedBackground)
  }
}
