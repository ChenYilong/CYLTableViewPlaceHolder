// The words CYLBadge shows for the badge values "new" and "NEW", by supported language. HarmonyOS CYLBadge asks its host
// for them. Written by hand, not generated: Android needs no such keys, as its CYLBadge module localizes the two values
// itself, and these are the words of that module's resources (cyl_badge_new_lowercase, cyl_badge_new_uppercase) at the
// CYLTabBarController commit the Cartfile pins.
export class CYLPlaceholderBadgeWord {
  readonly lowercase: string;
  readonly uppercase: string;

  constructor(lowercase: string, uppercase: string) {
    this.lowercase = lowercase;
    this.uppercase = uppercase;
  }
}

export const CYLPlaceholderBadgeWords: Record<string, CYLPlaceholderBadgeWord> = {
  'en': new CYLPlaceholderBadgeWord('new', 'NEW'),
  'zh-Hans': new CYLPlaceholderBadgeWord('新', '新'),
  'zh-Hant': new CYLPlaceholderBadgeWord('新', '新'),
  'ja': new CYLPlaceholderBadgeWord('新着', '新着'),
  'ko': new CYLPlaceholderBadgeWord('새 글', '새 글'),
  'ru': new CYLPlaceholderBadgeWord('новое', 'НОВОЕ'),
  'uk': new CYLPlaceholderBadgeWord('нове', 'НОВЕ'),
};
