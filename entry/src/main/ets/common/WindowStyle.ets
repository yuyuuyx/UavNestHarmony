import window from '@ohos.window';

/**
 * 沉浸式窗口样式：内容延伸到状态栏 / 底部导航条，系统栏透明，
 * 并按明暗主题调整状态栏图标颜色，避免上下出现突兀的空白条。
 */
export class WindowStyle {
  /** 全屏布局 + 透明系统栏；dark 为 true 时状态栏图标用白色。 */
  static apply(win: window.Window, dark: boolean): void {
    try {
      win.setWindowLayoutFullScreen(true).catch(() => {
      });
      const props: window.SystemBarProperties = {
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        statusBarContentColor: dark ? '#FFFFFF' : '#000000',
        navigationBarContentColor: dark ? '#FFFFFF' : '#000000',
        isStatusBarLightIcon: dark,
        isNavigationBarLightIcon: dark
      };
      win.setWindowSystemBarProperties(props).catch(() => {
      });
    } catch (e) {
      // 窗口尚未就绪时忽略，稍后 onPageShow 会再次应用
    }
  }

  /** 用与页面一致的底色填充窗口，避免启动瞬间闪白。 */
  static setBackground(win: window.Window, color: string): void {
    try {
      win.setWindowBackgroundColor(color);
    } catch (e) {
    }
  }
}