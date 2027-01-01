// CYLRefreshView: the ArkUI half of CYLRefresh. `CYLRefreshContainer` wraps a List / Scroll / Grid (its `content`)
// and plays the iOS scroll view: it reports the content's Scroller offset to a CYLRefreshScrollViewModel and drives
// the pull from a parallel PanGesture at the edges (the content must use `.edgeEffect(EdgeEffect.None)`, so the
// container, not the spring effect, draws the over-scroll). The header is drawn above the content, a back footer
// below it, a trailer after a horizontal content; an auto footer is a list item: put `CYLRefreshFooterView` last.
//
//   CYLRefreshContainer({ scrollView: this.sv, scroller: this.scroller }) {
//     List({ scroller: this.scroller }) { ... ListItem() { CYLRefreshFooterView({ scrollView: this.sv }) } }
//       .edgeEffect(EdgeEffect.None)
//   }
import {
  CYLRefreshActivityIndicatorModel,
  cylAutoFooterItemShown,
  CYLRefreshAutoFooterModel,
  CYLRefreshBackFooterModel,
  CYLRefreshComponentModel,
  CYLRefreshHeaderModel,
  CYLRefreshImageViewModel,
  CYLRefreshLabel,
  CYLRefreshScrollViewModel,
  CYLRefreshTrailerModel
} from './CYLRefreshComponent';
import {
  CYLRefreshAnimationHeaderModel,
  CYLRefreshAutoAnimationFooterModel,
  CYLRefreshAutoNormalFooterModel,
  CYLRefreshAutoStateFooterModel,
  CYLRefreshBackAnimationFooterModel,
  CYLRefreshBackNormalFooterModel,
  CYLRefreshBackStateFooterModel,
  CYLRefreshCupertinoFooterModel,
  CYLRefreshCupertinoHeaderModel,
  CYLRefreshFrames,
  CYLRefreshNormalHeaderModel,
  CYLRefreshNormalTrailerModel,
  CYLRefreshStateHeaderModel,
  CYLRefreshStateTrailerModel
} from './CYLRefreshClassics';
import {
  CYLRefreshFooterYFor,
  CYLRefreshHeaderClipHeightFor,
  CYLRefreshHeaderHeightFor,
  CYLRefreshHeaderYFor,
  CYLRefreshScrollMode,
  CYLRefreshState
} from './CYLRefreshConst';
import { CYLRefreshBallPulseFooterModel } from './drawn/CYLRefreshBallPulse';
import { CYLRefreshBallPulseView } from './drawn/CYLRefreshBallPulseView';
import { CYLRefreshBundle } from './CYLRefreshBundle';
import { CYLRefreshImage } from './CYLRefreshImage';
import { CYLRefreshIconEngine, CYLRefreshIconViewModel } from './CYLRefreshIconView';
import { CYLPlaceholderAnimationContent, CYLPlaceholderAnimationContentView } from '../CYLPlaceholderAnimation';
import { CYLRefreshDrawnView, cylRefreshDrawnStyle } from './drawn/CYLRefreshDrawnView';
import {
  CYLRefreshRiveViewBuilder,
  CYLRefreshRiveViewBuilderType,
  cylRefreshRiveCanDraw,
  cylRefreshRiveHeader
} from './drawn/CYLRefreshRiveView';

/** The share of the finger's travel that moves the content past an edge (UIScrollView's rubber band). */
const CYLRefreshPullDamping: number = 0.5;

@Builder
function cylRefreshEmptyBuilder() {
}

// MARK: - What a control shows (read by the views)

function cylStateLabel(c: CYLRefreshComponentModel): CYLRefreshLabel | null {
  if (c instanceof CYLRefreshStateHeaderModel) {
    return (c as CYLRefreshStateHeaderModel).stateLabel;
  }
  if (c instanceof CYLRefreshAutoStateFooterModel) {
    return (c as CYLRefreshAutoStateFooterModel).stateLabel;
  }
  if (c instanceof CYLRefreshBackStateFooterModel) {
    return (c as CYLRefreshBackStateFooterModel).stateLabel;
  }
  if (c instanceof CYLRefreshStateTrailerModel) {
    return (c as CYLRefreshStateTrailerModel).stateLabel;
  }
  return null;
}

function cylTimeLabel(c: CYLRefreshComponentModel): CYLRefreshLabel | null {
  if (c instanceof CYLRefreshStateHeaderModel) {
    const label = (c as CYLRefreshStateHeaderModel).lastUpdatedTimeLabel;
    return label.hidden ? null : label;
  }
  return null;
}

function cylArrow(c: CYLRefreshComponentModel): CYLRefreshImageViewModel | null {
  if (c instanceof CYLRefreshNormalHeaderModel) {
    return (c as CYLRefreshNormalHeaderModel).arrowView;
  }
  if (c instanceof CYLRefreshBackNormalFooterModel) {
    return (c as CYLRefreshBackNormalFooterModel).arrowView;
  }
  if (c instanceof CYLRefreshNormalTrailerModel) {
    return (c as CYLRefreshNormalTrailerModel).arrowView;
  }
  return null;
}

function cylArrowSource(c: CYLRefreshComponentModel, arrow: CYLRefreshImageViewModel): CYLRefreshImage {
  if (arrow.image !== null) {
    return arrow.image;
  }
  return c instanceof CYLRefreshTrailerModel ? CYLRefreshBundle.cyl_trailArrowImage() : CYLRefreshBundle.cyl_arrowImage();
}

function cylSpinner(c: CYLRefreshComponentModel): CYLRefreshActivityIndicatorModel | null {
  if (c instanceof CYLRefreshNormalHeaderModel) {
    return (c as CYLRefreshNormalHeaderModel).loadingView;
  }
  if (c instanceof CYLRefreshAutoNormalFooterModel) {
    return (c as CYLRefreshAutoNormalFooterModel).loadingView;
  }
  if (c instanceof CYLRefreshBackNormalFooterModel) {
    return (c as CYLRefreshBackNormalFooterModel).loadingView;
  }
  if (c instanceof CYLRefreshCupertinoHeaderModel) {
    return (c as CYLRefreshCupertinoHeaderModel).activityIndicator;
  }
  if (c instanceof CYLRefreshCupertinoFooterModel) {
    return (c as CYLRefreshCupertinoFooterModel).activityIndicator;
  }
  return null;
}

/** The animation view of an animation control (it carries the frames), or null. */
function cylAnimationView(c: CYLRefreshComponentModel): CYLRefreshImageViewModel | null {
  if (c instanceof CYLRefreshAnimationHeaderModel) {
    return (c as CYLRefreshAnimationHeaderModel).animationView;
  }
  if (c instanceof CYLRefreshAutoAnimationFooterModel) {
    return (c as CYLRefreshAutoAnimationFooterModel).animationView;
  }
  if (c instanceof CYLRefreshBackAnimationFooterModel) {
    return (c as CYLRefreshBackAnimationFooterModel).animationView;
  }
  return null;
}

function cylFrames(c: CYLRefreshComponentModel): CYLRefreshFrames | null {
  if (c instanceof CYLRefreshAnimationHeaderModel) {
    return (c as CYLRefreshAnimationHeaderModel).frames;
  }
  if (c instanceof CYLRefreshAutoAnimationFooterModel) {
    return (c as CYLRefreshAutoAnimationFooterModel).frames;
  }
  if (c instanceof CYLRefreshBackAnimationFooterModel) {
    return (c as CYLRefreshBackAnimationFooterModel).frames;
  }
  return null;
}

function cylSideImage(c: CYLRefreshComponentModel): ResourceStr | null {
  if (c instanceof CYLRefreshStateHeaderModel) {
    return (c as CYLRefreshStateHeaderModel).cyl_resultImage;
  }
  if (c.state === CYLRefreshState.NoMoreData) {
    if (c instanceof CYLRefreshAutoNormalFooterModel) {
      return (c as CYLRefreshAutoNormalFooterModel).noMoreDataImage;
    }
    if (c instanceof CYLRefreshBackNormalFooterModel) {
      return (c as CYLRefreshBackNormalFooterModel).noMoreDataImage;
    }
  }
  return null;
}

function cylIconWidth(c: CYLRefreshComponentModel): number {
  if (c instanceof CYLRefreshNormalHeaderModel) {
    const w = (c as CYLRefreshNormalHeaderModel).iconSize.width;
    return w > 0 ? w : 15;
  }
  if (c instanceof CYLRefreshBackNormalFooterModel) {
    const w = (c as CYLRefreshBackNormalFooterModel).iconSize.width;
    return w > 0 ? w : 15;
  }
  return 15;
}

function cylIconHeight(c: CYLRefreshComponentModel): number {
  if (c instanceof CYLRefreshNormalHeaderModel) {
    const h = (c as CYLRefreshNormalHeaderModel).iconSize.height;
    return h > 0 ? h : 40;
  }
  if (c instanceof CYLRefreshBackNormalFooterModel) {
    const h = (c as CYLRefreshBackNormalFooterModel).iconSize.height;
    return h > 0 ? h : 40;
  }
  return 40;
}

function cylLabelInset(c: CYLRefreshComponentModel): number {
  if (c instanceof CYLRefreshStateHeaderModel) {
    return (c as CYLRefreshStateHeaderModel).labelLeftInset;
  }
  if (c instanceof CYLRefreshAutoStateFooterModel) {
    return (c as CYLRefreshAutoStateFooterModel).labelLeftInset;
  }
  if (c instanceof CYLRefreshBackStateFooterModel) {
    return (c as CYLRefreshBackStateFooterModel).labelLeftInset;
  }
  return 25;
}

function cylIconTrailing(c: CYLRefreshComponentModel): boolean {
  return c instanceof CYLRefreshStateHeaderModel && (c as CYLRefreshStateHeaderModel).iconOnTrailingSide;
}

function cylLabelColor(c: CYLRefreshComponentModel, label: CYLRefreshLabel): string {
  return c.colorAccent !== null ? c.colorAccent : label.textColor;
}

/**
 * Each frame's duration in ms for frames played in `duration` seconds; 0 means UIImageView's default of 1/30 s per
 * frame (iOS animationDuration 0).
 */
export function CYLRefreshFrameDuration(duration: number, count: number): number {
  if (count <= 0) {
    return 100;
  }
  return duration > 0 ? Math.max(16, duration * 1000 / count) : 1000 / 30;
}

function cylFrameInfos(frames: CYLRefreshFrames): ImageFrameInfo[] {
  const each = CYLRefreshFrameDuration(frames.duration, frames.images.length);
  return frames.images.map((src: CYLRefreshImage) => {
    const info: ImageFrameInfo = { src: src, duration: each };
    return info;
  });
}

function cylIconFrameInfos(icon: CYLRefreshIconViewModel): ImageFrameInfo[] {
  const current = icon.current;
  if (current === null || current.images.length === 0) {
    return [];
  }
  const each = Math.max(16, (current.duration > 0 ? current.duration : current.images.length * 0.1) * 1000 /
    current.images.length);
  return current.images.map((src: CYLRefreshImage) => {
    const info: ImageFrameInfo = { src: src, duration: each };
    return info;
  });
}

function cylIconFrame(icon: CYLRefreshIconViewModel): CYLRefreshImage {
  const current = icon.current;
  if (current === null || current.images.length === 0) {
    return '';
  }
  return current.images[Math.min(current.images.length - 1, Math.max(0, icon.frameIndex))];
}

/** Whether a control is drawn on a canvas (a drawn header, or a drawn footer showing its style). */
function cylDrawnShown(c: CYLRefreshComponentModel | null): boolean {
  const style = cylRefreshDrawnStyle(c);
  return style !== null && !style.hidden;
}

/** Whether a control is a Rive header, or a drawn footer showing one. */
function cylRiveShown(c: CYLRefreshComponentModel | null): boolean {
  const rive = cylRefreshRiveHeader(c);
  return rive !== null && !rive.hidden;
}

// MARK: - A custom control

/**
 * Draws a custom header / footer (iOS: a view subclassing the header or footer) with `builder`, given the control
 * model, and builds it again on each change of the model (`cyl_setNeedsLayout`, `hidden`) or of the scroll view.
 */
@Component
export struct CYLRefreshCustomControlView {
  scrollView: CYLRefreshScrollViewModel = new CYLRefreshScrollViewModel();
  /** 'header' or 'footer'. */
  role: string = 'header';
  builder: WrappedBuilder<[CYLRefreshComponentModel]> | null = null;
  @State private tick: number = 0;
  private listened: CYLRefreshComponentModel | null = null;
  private onChange: () => void = () => {
    this.follow();
    this.tick++;
  };

  aboutToAppear(): void {
    this.scrollView.addChangeListener(this.onChange);
    this.follow();
  }

  aboutToDisappear(): void {
    this.scrollView.removeChangeListener(this.onChange);
    if (this.listened !== null) {
      this.listened.removeChangeListener(this.onChange);
      this.listened = null;
    }
  }

  private current(): CYLRefreshComponentModel | null {
    return this.role === 'footer' ? this.scrollView.cyl_footer : this.scrollView.cyl_header;
  }

  private follow(): void {
    const c = this.current();
    if (c === this.listened) {
      return;
    }
    if (this.listened !== null) {
      this.listened.removeChangeListener(this.onChange);
    }
    if (c !== null) {
      c.addChangeListener(this.onChange);
    }
    this.listened = c;
  }

  build() {
    Stack() {
      if (this.builder !== null && this.current() !== null && !(this.current() as CYLRefreshComponentModel).hidden) {
        ForEach([this.tick], (n: number) => {
          (this.builder as WrappedBuilder<[CYLRefreshComponentModel]>).builder(
            this.current() as CYLRefreshComponentModel)
        }, (n: number) => String(n))
      }
    }
    .width('100%')
    .height('100%')
  }
}

// MARK: - One control

/**
 * Draws the header, footer or trailer of a scroll view model (`role`: 'header', 'footer' or 'trailer') with the
 * look of its class: state texts, last update time, arrow, spinner, frames or icon animation.
 */
@Component
export struct CYLRefreshComponentView {
  scrollView: CYLRefreshScrollViewModel = new CYLRefreshScrollViewModel();
  role: string = 'header';
  @State private tick: number = 0;
  private listened: CYLRefreshComponentModel | null = null;
  private onChange: () => void = () => {
    this.follow();
    this.tick++;
  };

  aboutToAppear(): void {
    this.scrollView.addChangeListener(this.onChange);
    this.follow();
  }

  aboutToDisappear(): void {
    this.scrollView.removeChangeListener(this.onChange);
    if (this.listened !== null) {
      this.listened.removeChangeListener(this.onChange);
      this.listened = null;
    }
  }

  private current(): CYLRefreshComponentModel | null {
    if (this.role === 'footer') {
      return this.scrollView.cyl_footer;
    }
    if (this.role === 'trailer') {
      return this.scrollView.cyl_trailer;
    }
    return this.scrollView.cyl_header;
  }

  private follow(): void {
    const c = this.current();
    if (c === this.listened) {
      return;
    }
    if (this.listened !== null) {
      this.listened.removeChangeListener(this.onChange);
    }
    if (c !== null) {
      c.addChangeListener(this.onChange);
    }
    this.listened = c;
  }

  private model(): CYLRefreshComponentModel | null {
    return this.tick >= 0 ? this.current() : null;
  }

  // The builders below take no parameters on purpose: an @Builder argument passed by value is not observed, so the
  // arrow never turned (nor did the icon follow the state). Reading shown() makes every change of tick redraw them.
  private shown(): CYLRefreshComponentModel {
    return this.model() as CYLRefreshComponentModel;
  }

  /** The icon's file when an Image draws it (GIF, SVG, still pictures), else null. */
  private imageIconPath(): string | null {
    const icon = this.shown().cyl_iconView.current;
    return icon !== null && icon.engine() === CYLRefreshIconEngine.Image ? icon.filePath : null;
  }

  @Builder
  sideIcon() {
    if (cylSideImage(this.shown()) !== null) {
      Image(cylSideImage(this.shown()) as ResourceStr).width(20).height(20).objectFit(ImageFit.Contain)
        .accessibilityLevel('no')
    } else if (cylFrames(this.shown()) !== null && (cylFrames(this.shown()) as CYLRefreshFrames).images.length > 0) {
      if ((cylFrames(this.shown()) as CYLRefreshFrames).animating) {
        ImageAnimator()
          .images(cylFrameInfos(cylFrames(this.shown()) as CYLRefreshFrames))
          .state(AnimationStatus.Running)
          .iterations(-1)
          .width(40)
          .height(40)
          .scale({ x: this.shown().cyl_flipScaleX(cylAnimationView(this.shown())) })
          .accessibilityLevel('no')
      } else {
        Image((cylFrames(this.shown()) as CYLRefreshFrames).images[(cylFrames(this.shown()) as CYLRefreshFrames).index])
          .width(40)
          .height(40)
          .objectFit(ImageFit.Contain)
          .scale({ x: this.shown().cyl_flipScaleX(cylAnimationView(this.shown())) })
          .accessibilityLevel('no')
      }
    } else if (cylSpinner(this.shown()) !== null && !(cylSpinner(this.shown()) as CYLRefreshActivityIndicatorModel).hidden) {
      if ((cylSpinner(this.shown()) as CYLRefreshActivityIndicatorModel).animating) {
        LoadingProgress()
          .width(24)
          .height(24)
          .color(this.shown().colorAccent !== null ? this.shown().colorAccent : (cylSpinner(this.shown()) as CYLRefreshActivityIndicatorModel).color)
          .accessibilityLevel('no')
      } else {
        LoadingProgress()
          .width(24)
          .height(24)
          .enableLoading(false)
          .opacity((cylSpinner(this.shown()) as CYLRefreshActivityIndicatorModel).progress)
          .color(this.shown().colorAccent !== null ? this.shown().colorAccent : (cylSpinner(this.shown()) as CYLRefreshActivityIndicatorModel).color)
          .accessibilityLevel('no')
      }
    } else if (cylArrow(this.shown()) !== null && !(cylArrow(this.shown()) as CYLRefreshImageViewModel).hidden) {
      Image(cylArrowSource(this.shown(), cylArrow(this.shown()) as CYLRefreshImageViewModel))
        .width(cylIconWidth(this.shown()))
        .height(cylIconHeight(this.shown()))
        .objectFit(ImageFit.Contain)
        .fillColor(this.shown().colorAccent !== null ? this.shown().colorAccent : '#5A5A5A')
        .rotate({ angle: (cylArrow(this.shown()) as CYLRefreshImageViewModel).rotation })
        .scale({ x: this.shown().cyl_flipScaleX(cylArrow(this.shown())) })
        .animation({ duration: this.shown().fastAnimationDuration * 1000 })
        .accessibilityLevel('no')
    }
  }

  @Builder
  iconView() {
    Column({ space: 4 }) {
      if (cylIconFrameInfos(this.shown().cyl_iconView).length > 0) {
        if (this.shown().cyl_iconView.playing) {
          ImageAnimator()
            .images(cylIconFrameInfos(this.shown().cyl_iconView))
            .state(AnimationStatus.Running)
            .iterations(-1)
            .width(this.shown().cyl_iconView.iconSize.width)
            .height(this.shown().cyl_iconView.iconSize.height)
            .accessibilityLevel('no')
        } else {
          Image(cylIconFrame(this.shown().cyl_iconView))
            .width(this.shown().cyl_iconView.iconSize.width)
            .height(this.shown().cyl_iconView.iconSize.height)
            .accessibilityLevel('no')
            .objectFit(ImageFit.Contain)
        }
      } else if (this.shown().cyl_iconView.placeholderView !== null) {
        // Lottie, PAG, Rive: the library's animation view, driven by the icon's playback policy.
        CYLPlaceholderAnimationContent({ view: this.shown().cyl_iconView.placeholderView as CYLPlaceholderAnimationContentView })
      } else if (this.imageIconPath() !== null) {
        Image(CYLRefreshBundle.animationSource(this.imageIconPath() as string))
          .width(this.shown().cyl_iconView.iconSize.width)
          .height(this.shown().cyl_iconView.iconSize.height)
          .objectFit(ImageFit.Contain)
          .accessibilityLevel('no')
      }
      if (this.shown().cyl_iconView.title !== null) {
        Text(this.shown().cyl_iconView.title).fontSize(this.shown().cyl_iconView.titleFont).fontColor(this.shown().cyl_iconView.titleColor)
      }
    }
    // iOS: VoiceOver reads the text from the one view that shows it (the icon's title), as one element.
    .accessibilityGroup(true)
  }

  build() {
    if (this.model() !== null) {
      Stack() {
        if (this.role !== 'trailer' && cylRiveShown(this.model())) {
          // The Rive view is the app's (the core depends on no animation library): the builder it registered.
          if (cylRefreshRiveCanDraw(this.model())) {
            (CYLRefreshRiveViewBuilder() as CYLRefreshRiveViewBuilderType).builder(this.scrollView, this.role)
          }
        } else if (this.role !== 'trailer' && cylDrawnShown(this.model())) {
          CYLRefreshDrawnView({ scrollView: this.scrollView, role: this.role })
        } else if (this.role === 'footer' && this.model() instanceof CYLRefreshBallPulseFooterModel) {
          CYLRefreshBallPulseView({ scrollView: this.scrollView })
        } else if (this.role === 'trailer') {
          Row({ space: 4 }) {
            if (cylArrow(this.model() as CYLRefreshComponentModel) !== null) {
              this.sideIcon()
            }
            if (cylStateLabel(this.model() as CYLRefreshComponentModel) !== null) {
              Text((cylStateLabel(this.model() as CYLRefreshComponentModel) as CYLRefreshLabel).text.split('').join('\n'))
                .fontSize((cylStateLabel(this.model() as CYLRefreshComponentModel) as CYLRefreshLabel).fontSize)
                .fontWeight(FontWeight.Bold)
                .fontColor(cylLabelColor(this.model() as CYLRefreshComponentModel,
                  cylStateLabel(this.model() as CYLRefreshComponentModel) as CYLRefreshLabel))
                .textAlign(TextAlign.Center)
                // iOS CYLRefreshStateTrailer flips its state label together with its rotation.
                .scale({ x: this.scrollView.flipsHorizontallyInOppositeLayoutDirection ? -1 : 1 })
            }
          }
          .height('100%')
          .justifyContent(FlexAlign.Center)
        } else if ((this.model() as CYLRefreshComponentModel).cyl_usesIconView &&
          !(this.model() as CYLRefreshComponentModel).cyl_iconView.hidden) {
          this.iconView()
        } else {
          Row({ space: cylLabelInset(this.model() as CYLRefreshComponentModel) }) {
            if (!cylIconTrailing(this.model() as CYLRefreshComponentModel)) {
              this.sideIcon()
            }
            Column({ space: 2 }) {
              if (cylStateLabel(this.model() as CYLRefreshComponentModel) !== null &&
                !(cylStateLabel(this.model() as CYLRefreshComponentModel) as CYLRefreshLabel).hidden) {
                Text((cylStateLabel(this.model() as CYLRefreshComponentModel) as CYLRefreshLabel).text)
                  .fontSize((cylStateLabel(this.model() as CYLRefreshComponentModel) as CYLRefreshLabel).fontSize)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(cylLabelColor(this.model() as CYLRefreshComponentModel,
                    cylStateLabel(this.model() as CYLRefreshComponentModel) as CYLRefreshLabel))
                  .scale({ x: (this.model() as CYLRefreshComponentModel).cyl_flipScaleX(
                    cylStateLabel(this.model() as CYLRefreshComponentModel)) })
                  .accessibilityRole(this.model() instanceof CYLRefreshAutoStateFooterModel ?
                    AccessibilityRoleType.BUTTON : AccessibilityRoleType.TEXT)
                  .onClick(() => {
                    const m = this.current();
                    if (m instanceof CYLRefreshAutoStateFooterModel) {
                      (m as CYLRefreshAutoStateFooterModel).stateLabelClick();
                    }
                  })
              }
              if (cylTimeLabel(this.model() as CYLRefreshComponentModel) !== null) {
                Text((cylTimeLabel(this.model() as CYLRefreshComponentModel) as CYLRefreshLabel).text)
                  .fontSize((cylTimeLabel(this.model() as CYLRefreshComponentModel) as CYLRefreshLabel).fontSize)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(cylLabelColor(this.model() as CYLRefreshComponentModel,
                    cylTimeLabel(this.model() as CYLRefreshComponentModel) as CYLRefreshLabel))
                  .margin({ top: (this.model() as CYLRefreshStateHeaderModel).titleTimeSpacing })
                  .scale({ x: (this.model() as CYLRefreshComponentModel).cyl_flipScaleX(
                    cylTimeLabel(this.model() as CYLRefreshComponentModel)) })
              }
            }
            .alignItems(HorizontalAlign.Center)
            if (cylIconTrailing(this.model() as CYLRefreshComponentModel)) {
              this.sideIcon()
            }
          }
          .justifyContent(FlexAlign.Center)
        }
      }
      .width('100%')
      .height('100%')
      .opacity((this.model() as CYLRefreshComponentModel).cyl_autoHidden ? 0 :
        (this.model() as CYLRefreshComponentModel).alpha)
      .visibility((this.model() as CYLRefreshComponentModel).hidden ? Visibility.Hidden : Visibility.Visible)
      // iOS: the state and time labels read as one element; what is not shown (hidden, auto-hidden) is not read either.
      .accessibilityGroup(true)
      .accessibilityLevel((this.model() as CYLRefreshComponentModel).hidden ||
        (this.model() as CYLRefreshComponentModel).cyl_autoHidden ? 'no-hide-descendants' : 'auto')
      .backgroundColor((this.model() as CYLRefreshComponentModel).colorPrimary !== null &&
        cylRefreshDrawnStyle(this.model()) === null ?
        (this.model() as CYLRefreshComponentModel).colorPrimary as string : Color.Transparent)
    }
  }
}

// MARK: - The auto footer item


/**
 * The scroll view's auto footer as the last item of the list (iOS: the auto footer sits after the content). It
 * reports how much of it is visible, which starts the automatic load (triggerAutomaticallyRefreshPercent).
 */
@Component
export struct CYLRefreshFooterView {
  scrollView: CYLRefreshScrollViewModel = new CYLRefreshScrollViewModel();
  /** Draws a custom auto footer (iOS: a view subclassing the auto footer), given the footer; null for the class's look. */
  footerBuilder: WrappedBuilder<[CYLRefreshComponentModel]> | null = null;
  /**
   * How much of the list's bottom a bar covers, vp: the item is then at least that tall, with the footer at its top, and
   * it stays while the footer is hidden. It replaces the list's `contentEndOffset`.
   */
  @Prop bottomOverlayInset: number = 0;
  @State private tick: number = 0;
  private listened: CYLRefreshComponentModel | null = null;
  private onChange: () => void = () => {
    this.follow();
    this.tick++;
  };

  aboutToAppear(): void {
    this.scrollView.addChangeListener(this.onChange);
    this.follow();
  }

  aboutToDisappear(): void {
    this.scrollView.removeChangeListener(this.onChange);
    if (this.listened !== null) {
      this.listened.removeChangeListener(this.onChange);
      this.listened = null;
    }
  }

  /** Follows the footer itself too, so setting its `hidden` removes or restores the item. */
  private follow(): void {
    const c = this.scrollView.cyl_footer;
    if (c === this.listened) {
      return;
    }
    if (this.listened !== null) {
      this.listened.removeChangeListener(this.onChange);
    }
    if (c !== null) {
      c.addChangeListener(this.onChange);
    }
    this.listened = c;
  }

  private footer(): CYLRefreshAutoFooterModel | null {
    const f = this.tick >= 0 ? this.scrollView.cyl_footer : null;
    return f instanceof CYLRefreshAutoFooterModel ? f as CYLRefreshAutoFooterModel : null;
  }

  build() {
    if (this.bottomOverlayInset > 0) {
      Column() {
        this.item()
      }
      .width('100%')
      .constraintSize({ minHeight: this.bottomOverlayInset })
    } else {
      this.item()
    }
  }

  @Builder
  private item() {
    if (cylAutoFooterItemShown(this.footer())) {
      Stack() {
        if (this.footerBuilder !== null) {
          CYLRefreshCustomControlView({ scrollView: this.scrollView, role: 'footer', builder: this.footerBuilder })
        } else {
          CYLRefreshComponentView({ scrollView: this.scrollView, role: 'footer' })
        }
      }
        .width('100%')
        .height((this.footer() as CYLRefreshAutoFooterModel).cyl_h)
        .onVisibleAreaChange([0, 0.25, 0.5, 0.75, 1.0], (visible: boolean, ratio: number) => {
          const f = this.footer();
          if (f !== null) {
            f.cyl_visibleRatioDidChange(visible ? ratio : 0);
          }
        })
    }
  }
}

// MARK: - The container

/**
 * The refresh container (the iOS scroll view with `cyl_header` / `cyl_footer` / `cyl_trailer`): wraps the content
 * built by `content`, which scrolls with `scroller` and has `.edgeEffect(EdgeEffect.None)`. `horizontal` makes the
 * pull horizontal (trailer). `secondaryHeaderBuilder` / `secondaryFooterBuilder` (wrapBuilder) draw the second floors while the
 * header's / back footer's `secondaryView` is set.
 */
@Component
export struct CYLRefreshContainer {
  scrollView: CYLRefreshScrollViewModel = new CYLRefreshScrollViewModel();
  scroller: Scroller = new Scroller();
  horizontal: boolean = false;
  /**
   * How much of the container's bottom a bar covers (a tab bar over the page), vp. That area is the back footer's: at
   * the end of the content the footer sits in it, and a pull brings it out above the bar. The content's own end inset
   * is the list's (`contentEndOffset`), and the two must be equal: the footer then stays flush under the last row.
   */
  @Prop bottomOverlayInset: number = 0;
  @BuilderParam content: () => void = cylRefreshEmptyBuilder;
  /** Draws the header's second floor (wrapBuilder of a global @Builder), or null. */
  secondaryHeaderBuilder: WrappedBuilder<[]> | null = null;
  /** Draws the back footer's second floor, or null. */
  secondaryFooterBuilder: WrappedBuilder<[]> | null = null;
  /**
   * Draws a custom header (iOS: a view subclassing the header) inside the header area, given the header model
   * (wrapBuilder of a global @Builder); null draws the header class's own look.
   */
  headerBuilder: WrappedBuilder<[CYLRefreshComponentModel]> | null = null;
  /** Draws a custom back footer inside the back footer area, given the footer model; null for the class's look. */
  footerBuilder: WrappedBuilder<[CYLRefreshComponentModel]> | null = null;
  @State private tick: number = 0;
  // The container's size: state, so the back footer (at viewH) and the trailer (at viewW) move once the layout knows it;
  // as plain fields the first layout's 0 stayed and the back footer was drawn over the top of the list.
  @State private viewW: number = 0;
  @State private viewH: number = 0;
  @State private atEnd: boolean = false;
  private contentW: number = 0;
  private contentH: number = 0;
  private baseTop: number = Number.NaN;
  private baseBottom: number = Number.NaN;
  private baseRight: number = Number.NaN;
  private fingerTop: number = 0;
  /** A drag that began while `interactionEnabled` was false is ignored until it ends. */
  private blocked: boolean = false;
  private fingerBottom: number = 0;
  private fingerRight: number = 0;
  private pollTimer: number = -1;
  /** True while a poll tick samples: a scroll request that tick makes must not restart the poll's count. */
  private sampling: boolean = false;
  private onChange: () => void = () => {
    this.tick++;
  };

  aboutToAppear(): void {
    const sv = this.scrollView;
    sv.addChangeListener(this.onChange);
    sv.animator = (duration: number, changes: () => void, completion: () => void) => {
      if (duration <= 0) {
        changes();
        completion();
        return;
      }
      this.getUIContext().animateTo({ duration: duration * 1000, curve: Curve.EaseInOut, onFinish: completion },
        changes);
    };
    sv.scrollRequest = (x: number, y: number) => {
      this.scroller.scrollTo({ xOffset: x, yOffset: y });
      // A scroll made by code (beginRefreshingWithDuration, the back footer) is sampled until it settles, as a fling is,
      // so atEnd is current when the footer is placed (Mac review item 5, owner decision on item 61).
      if (!this.sampling) {
        this.pollAfterRelease();
      }
    };
    sv.dataCountProvider = sv.dataCountProvider;
    sv.cyl_setWindow(true);
  }

  aboutToDisappear(): void {
    this.scrollView.removeChangeListener(this.onChange);
    this.scrollView.cyl_setWindow(false);
    this.scrollView.scrollRequest = null;
    if (this.pollTimer >= 0) {
      clearInterval(this.pollTimer);
      this.pollTimer = -1;
    }
  }

  /** Reads the Scroller and reports it (estimating the content size: exact at the end). */
  private sample(): void {
    const offset = this.scroller.currentOffset();
    const atEnd = this.scroller.isAtEnd();
    this.atEnd = atEnd;
    const x = Math.max(0, offset.xOffset);
    const y = Math.max(0, offset.yOffset);
    if (this.horizontal) {
      this.contentW = atEnd ? x + this.viewW : Math.max(this.contentW, x + this.viewW + 1);
      this.contentH = this.viewH;
    } else {
      this.contentH = atEnd ? y + this.viewH : Math.max(this.contentH, y + this.viewH + 1);
      this.contentW = this.viewW;
    }
    this.scrollView.cyl_reportScroll(x, y, this.viewW, this.viewH, this.contentW, this.contentH);
  }

  /** Keeps sampling while a fling or a scroll made by code settles, so an auto footer and `atEnd` see the end. */
  private pollAfterRelease(): void {
    if (this.pollTimer >= 0) {
      clearInterval(this.pollTimer);
    }
    let left = 15;
    let last = Number.NaN;
    const timer: number = setInterval(() => {
      this.sampling = true;
      this.sample();
      this.sampling = false;
      // A long fling is followed until it stops, so the footer knows whether the list rests at its end.
      const y = this.scroller.currentOffset().yOffset;
      left = y === last ? left - 1 : 15;
      last = y;
      if (left <= 0) {
        // This tick's own timer: a newer poll may already hold the field.
        clearInterval(timer);
        if (this.pollTimer === timer) {
          this.pollTimer = -1;
        }
      }
    }, 100);
    this.pollTimer = timer;
  }

  private panUpdate(event: GestureEvent): void {
    this.sample();
    const sv = this.scrollView;
    const atEnd = this.scroller.isAtEnd();
    if (this.horizontal) {
      const d = event.offsetX;
      if (sv.cyl_trailer !== null && atEnd && (d < 0 || this.fingerRight > 0)) {
        if (Number.isNaN(this.baseRight)) {
          this.baseRight = d;
        }
        this.fingerRight = Math.max(0, this.baseRight - d) * CYLRefreshPullDamping;
      } else {
        this.baseRight = Number.NaN;
        this.fingerRight = 0;
      }
      sv.cyl_panChanged(0, 0, this.fingerRight);
      return;
    }
    const d = event.offsetY;
    const atTop = sv.scrollerY <= 0.5;
    if (sv.cyl_header !== null && atTop && (d > 0 || this.fingerTop > 0)) {
      if (Number.isNaN(this.baseTop)) {
        this.baseTop = d;
      }
      this.fingerTop = Math.max(0, d - this.baseTop) * CYLRefreshPullDamping;
    } else {
      this.baseTop = Number.NaN;
      this.fingerTop = 0;
    }
    const back = sv.cyl_footer instanceof CYLRefreshBackFooterModel;
    if (back && this.fingerTop === 0 && atEnd && (d < 0 || this.fingerBottom > 0)) {
      if (Number.isNaN(this.baseBottom)) {
        this.baseBottom = d;
      }
      this.fingerBottom = Math.max(0, this.baseBottom - d) * CYLRefreshPullDamping;
    } else {
      this.baseBottom = Number.NaN;
      this.fingerBottom = 0;
    }
    sv.cyl_panChanged(this.fingerTop, this.fingerBottom, 0);
  }

  private panEnd(event: GestureEvent | null, cancelled: boolean): void {
    this.sample();
    this.baseTop = Number.NaN;
    this.baseBottom = Number.NaN;
    this.baseRight = Number.NaN;
    this.fingerTop = 0;
    this.fingerBottom = 0;
    this.fingerRight = 0;
    this.scrollView.cyl_panEnded(event !== null ? event.velocityX : 0, event !== null ? event.velocityY : 0, cancelled);
    this.pollAfterRelease();
  }

  private sv(): CYLRefreshScrollViewModel {
    return this.tick >= 0 ? this.scrollView : this.scrollView;
  }

  private headerHeight(h: CYLRefreshHeaderModel): number {
    return CYLRefreshHeaderHeightFor(h.scrollMode, this.sv().revealTop, h.cyl_h);
  }

  private headerY(h: CYLRefreshHeaderModel): number {
    return CYLRefreshHeaderYFor(h.scrollMode, this.sv().revealTop, h.cyl_h, h.ignoredScrollViewContentInsetTop,
      h.insetStart);
  }

  /** The height of the part of a Behind header that shows (`clipsWhenBehind`). */
  private behindClipHeight(h: CYLRefreshHeaderModel): number {
    return CYLRefreshHeaderClipHeightFor(h.scrollMode, h.clipsWhenBehind, this.sv().revealTop, h.cyl_h);
  }

  private headerSecondaryHeight(): number {
    const h = this.sv().cyl_header;
    return h !== null ? h.cyl_secondaryHeight : 0;
  }

  private footerSecondaryHeight(): number {
    const f = this.sv().cyl_footer;
    return f instanceof CYLRefreshBackFooterModel ? (f as CYLRefreshBackFooterModel).cyl_secondaryHeight : 0;
  }

  /** The header / back footer: the custom builder when set, else the control class's look. */
  @Builder
  controlView(role: string) {
    if ((role === 'footer' ? this.footerBuilder : this.headerBuilder) !== null) {
      CYLRefreshCustomControlView({ scrollView: this.scrollView, role: role,
        builder: role === 'footer' ? this.footerBuilder : this.headerBuilder })
    } else {
      CYLRefreshComponentView({ scrollView: this.scrollView, role: role })
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      if (this.sv().cyl_header !== null &&
        (this.sv().cyl_header as CYLRefreshHeaderModel).scrollMode === CYLRefreshScrollMode.Behind) {
        // clipsWhenBehind: an outer container as high as the revealed part clips; the header keeps its full height
        // inside it, aligned to the top, so the revealed part shows and the rest is cut off.
        Stack({ alignContent: Alignment.TopStart }) {
          Stack() { this.controlView('header') }
            .width('100%')
            .height((this.sv().cyl_header as CYLRefreshHeaderModel).cyl_h)
        }
        .width('100%')
        .height(this.behindClipHeight(this.sv().cyl_header as CYLRefreshHeaderModel))
        .clip(true)
        .position({ x: 0, y: (this.sv().cyl_header as CYLRefreshHeaderModel).insetStart })
      }
      if (this.sv().cyl_header !== null && (this.sv().cyl_header as CYLRefreshHeaderModel).secondaryView !== null) {
        Column() {
          if (this.secondaryHeaderBuilder !== null) {
            (this.secondaryHeaderBuilder as WrappedBuilder<[]>).builder()
          }
        }
        .width('100%')
        .height(this.headerSecondaryHeight())
        .position({ x: 0, y: this.sv().revealTop - this.headerSecondaryHeight() })
        .zIndex((this.sv().cyl_header as CYLRefreshHeaderModel).secondaryOpen ? 3 : 0)
      }
      Column() {
        this.content()
      }
      .width('100%')
      .height('100%')
      .translate({ x: -this.sv().revealRight, y: this.sv().revealTop - this.sv().revealBottom })
      .hitTestBehavior(this.sv().interactionEnabled ? HitTestMode.Default : HitTestMode.None)
      .zIndex(1)

      if (this.sv().cyl_header !== null &&
        (this.sv().cyl_header as CYLRefreshHeaderModel).scrollMode !== CYLRefreshScrollMode.Behind) {
        Stack() { this.controlView('header') }
          .width('100%')
          .height(this.headerHeight(this.sv().cyl_header as CYLRefreshHeaderModel))
          .position({ x: 0, y: this.headerY(this.sv().cyl_header as CYLRefreshHeaderModel) })
          .zIndex((this.sv().cyl_header as CYLRefreshHeaderModel).scrollMode === CYLRefreshScrollMode.Front ? 2 : 1)
      }
      if (this.sv().cyl_footer instanceof CYLRefreshBackFooterModel) {
        Stack() { this.controlView('footer') }
          .width('100%')
          .height((this.sv().cyl_footer as CYLRefreshBackFooterModel).cyl_h)
          .position({ x: 0, y: CYLRefreshFooterYFor(this.viewH, this.sv().revealBottom,
            (this.sv().cyl_footer as CYLRefreshBackFooterModel).insetStart, this.bottomOverlayInset, this.atEnd) })
          .zIndex(1)
        if ((this.sv().cyl_footer as CYLRefreshBackFooterModel).secondaryView !== null) {
          Column() {
            if (this.secondaryFooterBuilder !== null) {
              (this.secondaryFooterBuilder as WrappedBuilder<[]>).builder()
            }
          }
          .width('100%')
          .height(this.footerSecondaryHeight())
          // The footer's top, so the second floor moves with it above the overlay; never above the view's top.
          .position({ x: 0, y: Math.max(0,
            CYLRefreshFooterYFor(this.viewH, this.sv().revealBottom, 0, this.bottomOverlayInset, this.atEnd)) })
          .zIndex((this.sv().cyl_footer as CYLRefreshBackFooterModel).secondaryOpen ? 3 : 0)
        }
      }
      if (this.sv().cyl_trailer !== null) {
        CYLRefreshComponentView({ scrollView: this.scrollView, role: 'trailer' })
          .width((this.sv().cyl_trailer as CYLRefreshTrailerModel).cyl_w)
          .height('100%')
          .position({ x: this.viewW - this.sv().revealRight, y: 0 })
          .zIndex(1)
      }
    }
    .width('100%')
    .height('100%')
    .clip(true)
    .onAreaChange((oldValue: Area, newValue: Area) => {
      this.viewW = Number(newValue.width);
      this.viewH = Number(newValue.height);
      this.sample();
    })
    .parallelGesture(
      PanGesture({ direction: this.horizontal ? PanDirection.Horizontal : PanDirection.Vertical, distance: 2 })
        .onActionStart((event: GestureEvent) => {
          this.blocked = !this.scrollView.interactionEnabled;
          if (this.blocked) {
            return;
          }
          this.sample();
          this.scrollView.cyl_panBegan();
        })
        .onActionUpdate((event: GestureEvent) => {
          if (this.blocked) {
            return;
          }
          this.panUpdate(event);
        })
        .onActionEnd((event: GestureEvent) => {
          if (this.blocked) {
            this.blocked = false;
            return;
          }
          this.panEnd(event, false);
        })
        .onActionCancel(() => {
          if (this.blocked) {
            this.blocked = false;
            return;
          }
          this.panEnd(null, true);
        })
    )
  }
}
