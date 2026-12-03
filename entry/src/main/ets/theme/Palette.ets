/**
 * 主题调色板：与 Web 版 styles.css 的浅色 / 深色两套配色一一对应。
 * ArkUI 中颜色以字符串形式传入，切换主题时整体替换调色板对象即可。
 */
export class Palette {
  /** 页面底色（背景图加载前的兜底色）。 */
  pageBg: string = '#e9eef9';
  /** 背景图上的遮罩色，深色模式下压暗背景。 */
  scrim: string = 'rgba(0,0,0,0)';

  ink: string = '#1e293b';
  inkStrong: string = '#1e293b';
  muted: string = '#64748b';
  faint: string = '#93a5b9';

  primary: string = '#2563eb';
  primaryDark: string = '#1d4ed8';
  primarySoft: string = '#60a5fa';
  danger: string = '#dc2626';
  success: string = '#14966b';
  info: string = '#12a9bd';

  shellBg: string = 'rgba(255,255,255,0.32)';
  shellBorder: string = 'rgba(255,255,255,0.9)';
  shellShadow: string = 'rgba(75,100,160,0.16)';

  cardBg: string = 'rgba(255,255,255,0.62)';
  cardBorder: string = 'rgba(255,255,255,0.9)';

  inputBg: string = 'rgba(255,255,255,0.58)';
  inputBorder: string = 'rgba(255,255,255,0.92)';
  inputFocusBorder: string = '#60a5fa';
  placeholder: string = '#94a3b8';
  divider: string = 'rgba(255,255,255,0.72)';

  iconBg: string = '#eaf3ff';
  iconFg: string = '#2563eb';

  welcomeBg: string = 'rgba(241,251,246,0.8)';
  welcomeBorder: string = '#cfe9dd';
  welcomeTitle: string = '#14674c';
  welcomeText: string = '#4c7b68';

  tableHeadBg: string = 'rgba(244,248,253,0.8)';
  tableHeadText: string = '#5d7794';
  statStrong: string = '#24466d';

  ghostBg: string = 'rgba(255,255,255,0.62)';
  ghostBorder: string = 'rgba(255,255,255,0.9)';
  ghostText: string = '#475569';

  outlineBg: string = 'rgba(255,255,255,0.62)';
  outlineBorder: string = 'rgba(37,99,235,0.5)';
  outlineText: string = '#2563eb';

  modalScrim: string = 'rgba(18,40,70,0.32)';
  modalBg: string = 'rgba(255,255,255,0.96)';

  heroTitle: string = '#1b3b6f';
  heroSub: string = '#416394';
  heroDesc: string = '#45658c';
  heroFoot: string = '#8aa1bd';
  heroFeatureTitle: string = '#1e3d68';
  heroFeatureSub: string = '#6d86a6';

  iconBtnBg: string = 'rgba(255,255,255,0.72)';
  iconBtnBorder: string = 'rgba(148,163,184,0.45)';
  iconBtnText: string = '#475569';

  toastBg: string = 'rgba(15,23,42,0.9)';
  toastText: string = '#ffffff';
}

function darkPalette(): Palette {
  const p: Palette = new Palette();
  p.pageBg = '#0b1220';
  p.scrim = 'rgba(2,6,23,0.62)';

  p.ink = '#e2e8f0';
  p.inkStrong = '#f1f5f9';
  p.muted = '#94a3b8';
  p.faint = '#64748b';

  p.primary = '#60a5fa';
  p.primaryDark = '#93c5fd';
  p.primarySoft = '#93c5fd';
  p.danger = '#f87171';
  p.success = '#4ade80';
  p.info = '#22d3ee';

  p.shellBg = 'rgba(15,23,42,0.72)';
  p.shellBorder = 'rgba(148,163,184,0.28)';
  p.shellShadow = 'rgba(0,0,0,0.45)';

  p.cardBg = 'rgba(30,41,59,0.65)';
  p.cardBorder = 'rgba(148,163,184,0.25)';

  p.inputBg = 'rgba(30,41,59,0.72)';
  p.inputBorder = 'rgba(148,163,184,0.28)';
  p.inputFocusBorder = '#60a5fa';
  p.placeholder = '#94a3b8';
  p.divider = 'rgba(148,163,184,0.22)';

  p.iconBg = 'rgba(37,99,235,0.2)';
  p.iconFg = '#93c5fd';

  p.welcomeBg = 'rgba(20,83,61,0.35)';
  p.welcomeBorder = 'rgba(74,222,128,0.25)';
  p.welcomeTitle = '#86efac';
  p.welcomeText = '#bbf7d0';

  p.tableHeadBg = 'rgba(30,41,59,0.9)';
  p.tableHeadText = '#cbd5e1';
  p.statStrong = '#e2e8f0';

  p.ghostBg = 'rgba(30,41,59,0.7)';
  p.ghostBorder = 'rgba(148,163,184,0.3)';
  p.ghostText = '#cbd5e1';

  p.outlineBg = 'rgba(30,41,59,0.7)';
  p.outlineBorder = 'rgba(96,165,250,0.6)';
  p.outlineText = '#bfdbfe';

  p.modalScrim = 'rgba(0,0,0,0.55)';
  p.modalBg = 'rgba(15,23,42,0.96)';

  p.heroTitle = '#f1f5f9';
  p.heroSub = '#cbd5e1';
  p.heroDesc = '#cbd5e1';
  p.heroFoot = '#94a3b8';
  p.heroFeatureTitle = '#f1f5f9';
  p.heroFeatureSub = '#cbd5e1';

  p.iconBtnBg = 'rgba(15,23,42,0.78)';
  p.iconBtnBorder = 'rgba(148,163,184,0.3)';
  p.iconBtnText = '#cbd5e1';

  p.toastBg = 'rgba(226,232,240,0.94)';
  p.toastText = '#0f172a';
  return p;
}

const LIGHT: Palette = new Palette();
const DARK: Palette = darkPalette();

export function paletteOf(theme: string): Palette {
  return theme === 'dark' ? DARK : LIGHT;
}

export function isDark(theme: string): boolean {
  return theme === 'dark';
}