// [EN] The example's one place for its look (docs/instructions/examples.md, "Liquid Glass first, a flat switch, and the
//      page gradient"), as the iOS example's CYLScenarioStyle: Liquid Glass or flat for the tag list and the tab bar
//      together, and the two-color gradient with its two waves behind the tab pages (CYLExampleBackdrop). The colors are
//      color resources, pale in resources/base and deep in resources/dark, so they follow the system appearance while
//      the app runs; nothing forces an appearance.
// [CN] 示例外观的唯一设置处：液态玻璃或扁平样式（标签列表与 TabBar 一起切换），以及标签页背后的双色渐变与两道波浪。颜色使用资源，
//      浅色模式为浅底、深色模式为深底，随系统外观即时切换，从不强制某一种外观。
import { CYLTagBackgroundStyle } from 'cyl-collection-view-classify-menu';
import { CYLTabBarStyleType } from 'cyl-tab-bar-controller';

/** The AppStorage key of the switch. Kept in memory only, so every launch starts in Liquid Glass. */
export const EXAMPLE_FLAT_KEY: string = 'cylExampleFlat';

export function isFlat(): boolean {
  return AppStorage.get<boolean>(EXAMPLE_FLAT_KEY) === true;
}

export function setFlat(flat: boolean): void {
  AppStorage.setOrCreate<boolean>(EXAMPLE_FLAT_KEY, flat);
}

export function tagBackgroundStyle(): CYLTagBackgroundStyle {
  return isFlat() ? CYLTagBackgroundStyle.flat : CYLTagBackgroundStyle.liquidGlass;
}

export function tabBarStyleType(flat: boolean): CYLTabBarStyleType {
  return flat ? CYLTabBarStyleType.FlatDesign : CYLTabBarStyleType.LiquidGlass;
}

/**
 * One wave: `level` is its middle line as a part of the height, `length` its wavelength as a part of the width,
 * `period` the milliseconds it takes to move by one wavelength; `upper` picks the wave color.
 */
export class Wave {
  upper: boolean;
  level: number;
  amplitude: number;
  length: number;
  period: number;
  movesRight: boolean;

  constructor(upper: boolean, level: number, amplitude: number, length: number, period: number, movesRight: boolean) {
    this.upper = upper;
    this.level = level;
    this.amplitude = amplitude;
    this.length = length;
    this.period = period;
    this.movesRight = movesRight;
  }
}

/** The two waves, kept in the lower part so the title and the status bar stay on the plain gradient. */
export const WAVES: Wave[] = [
  new Wave(true, 0.60, 28, 1.0, 9000, false),
  new Wave(false, 0.76, 22, 0.75, 7000, true),
];

/** The SVG path of a wave (vp), one wavelength wider than the view so that moving it by one wavelength has no seam. */
export function wavePath(wave: Wave, width: number, height: number): string {
  const wavelength = width * wave.length;
  if (wavelength <= 0 || height <= 0) {
    return '';
  }
  const middle = height * wave.level;
  const end = width + wavelength + 4;
  // Path commands are in px.
  const parts: string[] = [`M0 ${vp2px(height)}`];
  for (let x = 0; x <= end; x += 4) {
    parts.push(`L${vp2px(x)} ${vp2px(middle + wave.amplitude * Math.sin(2 * Math.PI * x / wavelength))}`);
  }
  parts.push(`L${vp2px(end)} ${vp2px(height)}`, 'Z');
  return parts.join(' ');
}

/**
 * The page background behind the tab pages. The waves run on ArkUI's animation system, only while the view is on
 * screen, and start again each time it comes back (after a return from the background too).
 */
@Component
export struct CYLExampleBackdrop {
  @State private viewWidth: number = 0;
  @State private viewHeight: number = 0;
  @State private running: boolean = false;

  @Builder
  private wave(wave: Wave) {
    Stack({ alignContent: Alignment.TopStart }) {
      Path()
        .commands(wavePath(wave, this.viewWidth, this.viewHeight))
        .fill(wave.upper ? $r('app.color.cyl_wave_upper') : $r('app.color.cyl_wave_lower'))
        .strokeWidth(0)
        .width(this.viewWidth * (1 + wave.length) + 4)
        .height(this.viewHeight)
        .translate({
          x: wave.movesRight ? (this.running ? 0 : -this.viewWidth * wave.length) :
            (this.running ? -this.viewWidth * wave.length : 0)
        })
        .animation(this.running ?
          { duration: wave.period, curve: Curve.Linear, iterations: -1 } : { duration: 0 })
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      if (this.viewWidth > 0) {
        this.wave(WAVES[0])
        this.wave(WAVES[1])
      }
    }
    .width('100%')
    .height('100%')
    .clip(true)
    .linearGradient({
      direction: GradientDirection.RightBottom,
      colors: [[$r('app.color.cyl_gradient_start'), 0], [$r('app.color.cyl_gradient_end'), 1]]
    })
    .hitTestBehavior(HitTestMode.None)
    .accessibilityLevel('no-hide-descendants')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .onAreaChange((_old: Area, area: Area) => {
      this.viewWidth = area.width as number;
      this.viewHeight = area.height as number;
    })
    .onVisibleAreaChange([0.0, 0.01], (visible: boolean, ratio: number) => {
      if (!visible || ratio <= 0) {
        this.running = false;
        return;
      }
      // After the paths are laid out at the start position.
      setTimeout(() => this.running = true, 100);
    })
  }
}
