import React, {useEffect, useState} from 'react';
import {BackHandler, Pressable, SafeAreaView, StyleSheet, Text, View} from 'react-native';
import {isCYLRefreshContainerAvailable} from 'cyl-table-view-place-holder-react-native';
import ErrorPlaceholderPage from './pages/ErrorPlaceholderPage';
import HUDPage from './pages/HUDPage';
import PagingPage from './pages/PagingPage';
import PlaceholderStackPage from './pages/PlaceholderStackPage';
import RefreshPage from './pages/RefreshPage';
import RefreshStylesPage from './pages/RefreshStylesPage';
import SecondFloorPage from './pages/SecondFloorPage';

const SecondFloorFooterPage = () => <SecondFloorPage edge="footer" />;

/**
 * [EN] The demo menu: the pages of the Flutter example (`refresh_page`, `paging_page`, `error_placeholder_page`,
 *      `placeholder_stack_page`) that this package's native components can show, a HUD page, and the styles and second floor
 *      pages (the iOS and Android native containers both take the style and floor props; on Android the `rive` style is the
 *      classic one unless the app adds `:merged-rive`). The footer's second floor page is iOS only here: it sets no `footerStyle`,
 *      and Android's default footer (auto) has no floor.
 * [CN] 示例菜单：Flutter 示例中此包的原生组件能展示的页面，HUD 页，以及样式页与二楼页（iOS 与 Android 原生容器都支持样式与二楼属性；
 *      Android 上 App 未添加 `:merged-rive` 时，`rive` 样式显示为经典样式）。此示例的刷新尾二楼页仅限 iOS：它未设置 `footerStyle`，
 *      而 Android 的默认刷新尾（自动）没有二楼。
 */
const PAGES = [
  {key: 'refresh', title: 'Refresh (refresh_page)', Page: RefreshPage},
  {key: 'styles', title: 'Refresh styles', Page: RefreshStylesPage},
  {key: 'second', title: 'Second floor (secondary_page)', Page: SecondFloorPage},
  {key: 'secondfooter', title: 'Second floor, footer (iOS)', Page: SecondFloorFooterPage},
  {key: 'paging', title: 'Paging (paging_page)', Page: PagingPage},
  {key: 'error', title: 'Error placeholder (error_placeholder_page)', Page: ErrorPlaceholderPage},
  {key: 'stack', title: 'Placeholder stack (placeholder_stack_page)', Page: PlaceholderStackPage},
  {key: 'hud', title: 'HUD', Page: HUDPage},
];

export default function App() {
  const [current, setCurrent] = useState<string | null>(null);

  useEffect(() => {
    const subscription = BackHandler.addEventListener('hardwareBackPress', () => {
      if (current === null) return false;
      setCurrent(null);
      return true;
    });
    return () => subscription.remove();
  }, [current]);

  if (!isCYLRefreshContainerAvailable()) {
    return (
      <SafeAreaView style={styles.screen}>
        <Text style={styles.title}>No native CYLRefreshContainer in this build</Text>
      </SafeAreaView>
    );
  }

  const page = PAGES.find(p => p.key === current);
  return (
    <SafeAreaView style={styles.screen}>
      {page === undefined ? (
        <View>
          <Text style={styles.title}>CYLTableViewPlaceHolder demos</Text>
          {PAGES.map(p => (
            <Pressable key={p.key} accessibilityRole="button" style={styles.item} onPress={() => setCurrent(p.key)}>
              <Text style={styles.itemText}>{p.title}</Text>
            </Pressable>
          ))}
        </View>
      ) : (
        <>
          <Pressable accessibilityRole="button" onPress={() => setCurrent(null)}>
            <Text style={styles.back}>{'< Demos'}</Text>
          </Pressable>
          <page.Page />
        </>
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  screen: {flex: 1, backgroundColor: '#fff'},
  title: {fontSize: 20, fontWeight: '600', padding: 16},
  item: {padding: 16, borderBottomWidth: StyleSheet.hairlineWidth, borderColor: '#ccc'},
  itemText: {fontSize: 16},
  back: {fontSize: 16, color: '#0a58ca', paddingHorizontal: 16, paddingTop: 8},
});
