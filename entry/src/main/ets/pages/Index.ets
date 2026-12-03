import window from '@ohos.window';
import {
  Account,
  LogEntry,
  LogKind,
  Permission,
  permissionsFor,
  Session,
  ViewKind
} from '../model/Models';
import { Repository } from '../service/Repository';
import { I18n } from '../i18n/I18n';
import { paletteOf } from '../theme/Palette';
import { HeroPanel } from '../view/HeroPanel';
import { LandingView } from '../view/LandingView';
import { LoginView } from '../view/LoginView';
import { RegisterView } from '../view/RegisterView';
import { HomeView } from '../view/HomeView';
import { LogsView } from '../view/LogsView';
import { UsersView } from '../view/UsersView';
import { EditDialog } from '../view/EditDialog';
import { SettingsBar, ToastView } from '../view/Common';
import { WindowStyle } from '../common/WindowStyle';

/**
 * 应用唯一页面：承担 Web 版 index.html 中六个 section 的切换与全部业务动作。
 * 主题 / 语言 / 会话 / 账号 / 日志与 Web 版保持一致，只是存储换成了 Preferences。
 */
@Entry
@Component
struct Index {
  @StorageLink('theme') theme: string = 'light';
  @StorageLink('lang') lang: string = 'zh';
  @StorageProp('appWide') wide: boolean = false;

  @State view: ViewKind = ViewKind.Landing;
  @State signedIn: boolean = false;
  @State session: Session = new Session();
  @State users: Account[] = [];
  @State logs: LogEntry[] = [];
  @State toastText: string = '';
  @State editId: string = '';
  @State loginPrefillUser: string = '';
  @State loginPrefillPass: string = '';
  @State loginInfo: string = '';
  /** 状态栏 / 底部导航条避让高度（vp）。 */
  @State safeTop: number = 0;
  @State safeBottom: number = 0;

  private scroller: Scroller = new Scroller();
  private toastTimer: number = -1;
  private mainWindow: window.Window | null = null;

  /* ---------------- 生命周期 ---------------- */

  aboutToAppear(): void {
    this.theme = Repository.theme === 'dark' ? 'dark' : 'light';
    this.lang = Repository.lang === 'en' ? 'en' : 'zh';
    I18n.setLang(this.lang);
    AppStorage.setOrCreate('theme', this.theme);

    this.users = Repository.cloneUsers();
    if (Repository.getLogs().length === 0) {
      Repository.addLog(LogKind.SystemStart, 'system');
    }
    this.logs = Repository.cloneLogs();

    const restored: Session | null = Repository.getSession();
    if (restored !== null) {
      this.session = restored;
      this.signedIn = true;
      this.view = ViewKind.Home;
    } else {
      this.session = new Session();
      this.signedIn = false;
      this.view = ViewKind.Landing;
    }

    this.bindWindow();
  }

  aboutToDisappear(): void {
    if (this.toastTimer !== -1) {
      clearTimeout(this.toastTimer);
      this.toastTimer = -1;
    }
    if (this.mainWindow !== null) {
      try {
        this.mainWindow.off('windowSizeChange');
      } catch (e) {
      }
      this.mainWindow = null;
    }
  }

  /** 页面真正显示后再校准一次窗口尺寸（横竖屏切换、分屏都会触发）。 */
  onPageShow(): void {
    if (this.mainWindow === null) {
      this.bindWindow();
    }
  }

  onBackPress(): boolean {
    if (this.editId !== '') {
      this.editId = '';
      return true;
    }
    if (this.view === ViewKind.Home || this.view === ViewKind.Logs ||
      this.view === ViewKind.Users) {
      if (this.signedIn && this.view === ViewKind.Home) {
        return false;
      }
      this.go(this.view === ViewKind.Home ? ViewKind.Landing : ViewKind.Home);
      return true;
    }
    if (this.view === ViewKind.Login || this.view === ViewKind.Register) {
      this.go(ViewKind.Landing);
      return true;
    }
    return false;
  }

  /* ---------------- 窗口宽度（横屏宽屏时显示 Hero 区） ---------------- */

  private bindWindow(): void {
    try {
      const baseContext = this.getUIContext().getHostContext();
      if (baseContext === undefined) {
        return;
      }
      window.getLastWindow(baseContext).then((win: window.Window) => {
        this.mainWindow = win;
        WindowStyle.setBackground(win, paletteOf(this.theme).pageBg);
        WindowStyle.apply(win, this.theme === 'dark');
        const rect: window.Rect = win.getWindowProperties().windowRect;
        this.updateWide(rect.width, rect.height);
        this.updateInsets(win);
        win.on('windowSizeChange', (size: window.Size) => {
          this.updateWide(size.width, size.height);
          this.updateInsets(win);
        });
      }).catch(() => {
      });
    } catch (e) {
    }
  }

  /** 读取状态栏 / 导航条避让高度，换算成 vp 供页面 padding 使用。 */
  private updateInsets(win: window.Window): void {
    try {
      const avoid: window.AvoidArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
      this.safeTop = this.getUIContext().px2vp(avoid.topRect.height);
      this.safeBottom = this.getUIContext().px2vp(avoid.bottomRect.height);
    } catch (e) {
    }
  }

  private updateWide(widthPx: number, heightPx: number): void {
    const width: number = this.getUIContext().px2vp(widthPx);
    const height: number = this.getUIContext().px2vp(heightPx);
    AppStorage.setOrCreate('appWide', width >= 720 && width > height);
  }

  /* ---------------- 通用 ---------------- */

  private go(next: ViewKind): void {
    if (this.view === ViewKind.Login && next !== ViewKind.Login) {
      this.loginInfo = '';
    }
    this.view = next;
    try {
      this.scroller.scrollEdge(Edge.Top);
    } catch (e) {
    }
  }

  private toast(text: string): void {
    this.toastText = text;
    if (this.toastTimer !== -1) {
      clearTimeout(this.toastTimer);
    }
    this.toastTimer = setTimeout(() => {
      this.toastText = '';
      this.toastTimer = -1;
    }, 2600);
  }

  private toggleTheme(): void {
    const next: string = this.theme === 'dark' ? 'light' : 'dark';
    this.theme = next;
    Repository.setTheme(next);
    if (this.mainWindow !== null) {
      WindowStyle.setBackground(this.mainWindow, paletteOf(next).pageBg);
      WindowStyle.apply(this.mainWindow, next === 'dark');
    }
  }

  private toggleLang(): void {
    const next: string = this.lang === 'zh' ? 'en' : 'zh';
    I18n.setLang(next);
    this.lang = next;
    Repository.setLang(next);
  }

  private hasPermission(permission: string): boolean {
    return permissionsFor(this.session.role).includes(permission);
  }

  private labelKeyOf(action: string): string {
    if (action === Permission.MONITOR) {
      return 'home.monitor';
    }
    if (action === Permission.CONTROL) {
      return 'home.control';
    }
    if (action === Permission.CONFIG) {
      return 'home.config';
    }
    if (action === Permission.LOGS) {
      return 'label.logs';
    }
    return 'label.users';
  }

  /* ---------------- 登录 / 注册 / 退出 ---------------- */

  private doLogin(username: string, password: string, remember: boolean): string {
    const error: string = Repository.login(username, password, remember);
    this.users = Repository.cloneUsers();
    this.logs = Repository.cloneLogs();
    if (error !== '') {
      return error;
    }
    const session: Session | null = Repository.getSession();
    if (session !== null) {
      this.session = session.clone();
    }
    this.signedIn = true;
    this.loginInfo = '';
    this.loginPrefillUser = '';
    this.loginPrefillPass = '';
    this.go(ViewKind.Home);
    return '';
  }

  private doRegister(username: string, password: string): string {
    const error: string = Repository.register(username, password);
    if (error !== '') {
      return error;
    }
    this.users = Repository.cloneUsers();
    this.logs = Repository.cloneLogs();
    this.loginPrefillUser = username;
    this.loginPrefillPass = password;
    this.loginInfo = 'msg.registered';
    this.go(ViewKind.Login);
    return '';
  }

  private doLogout(): void {
    Repository.logout();
    this.signedIn = false;
    this.session = new Session();
    this.logs = Repository.cloneLogs();
    this.users = Repository.cloneUsers();
    this.editId = '';
    this.loginInfo = '';
    this.loginPrefillUser = '';
    this.loginPrefillPass = '';
    this.go(ViewKind.Landing);
  }

  /* ---------------- 首页入口 ---------------- */

  private handleEntry(action: string): void {
    if (action === Permission.LOGS) {
      if (!this.hasPermission(Permission.LOGS)) {
        this.toast(I18n.tp('toast.noPermission', 'label', I18n.t('label.logs')));
        return;
      }
      this.logs = Repository.cloneLogs();
      this.go(ViewKind.Logs);
      return;
    }
    if (action === Permission.USERS) {
      if (!this.hasPermission(Permission.USERS)) {
        this.toast(I18n.tp('toast.noPermission', 'label', I18n.t('label.users')));
        return;
      }
      this.users = Repository.cloneUsers();
      this.go(ViewKind.Users);
      return;
    }
    const labelKey: string = this.labelKeyOf(action);
    if (!this.hasPermission(action)) {
      this.toast(I18n.tp('toast.noPermission', 'label', I18n.t(labelKey)));
      return;
    }
    Repository.addLog(LogKind.Feature, this.session.username, labelKey);
    this.logs = Repository.cloneLogs();
    this.toast(I18n.tp('toast.pending', 'label', I18n.t(labelKey)));
  }

  /* ---------------- 日志 / 用户管理 ---------------- */

  private confirmClearLogs(): void {
    this.getUIContext().showAlertDialog({
      title: I18n.t('ui.confirmTitle'),
      message: I18n.t('msg.clearLogsConfirm'),
      primaryButton: {
        value: I18n.t('ui.cancel'),
        action: () => {
        }
      },
      secondaryButton: {
        value: I18n.t('ui.confirm'),
        fontColor: paletteOf(this.theme).danger,
        action: () => {
          Repository.clearLogs(this.session.username);
          this.logs = Repository.cloneLogs();
        }
      }
    });
  }

  private confirmResetDemo(): void {
    this.getUIContext().showAlertDialog({
      title: I18n.t('ui.confirmTitle'),
      message: I18n.t('msg.resetConfirm'),
      primaryButton: {
        value: I18n.t('ui.cancel'),
        action: () => {
        }
      },
      secondaryButton: {
        value: I18n.t('ui.confirm'),
        fontColor: paletteOf(this.theme).danger,
        action: () => {
          Repository.resetDemo();
          Repository.addLog(LogKind.SystemStart, 'system');
          this.users = Repository.cloneUsers();
          this.logs = Repository.cloneLogs();
          this.session = new Session();
          this.signedIn = false;
          this.editId = '';
          this.loginInfo = '';
          this.loginPrefillUser = '';
          this.loginPrefillPass = '';
          this.go(ViewKind.Landing);
          this.toast(I18n.t('msg.resetToast'));
        }
      }
    });
  }

  private saveEdit(accountId: string, username: string, password: string): string {
    const error: string = Repository.updateAccount(accountId, username, password);
    if (error !== '') {
      return error;
    }
    this.users = Repository.cloneUsers();
    this.logs = Repository.cloneLogs();
    const session: Session | null = Repository.getSession();
    if (session !== null) {
      this.session = session.clone();
    }
    this.editId = '';
    this.toast(I18n.t('toast.saved'));
    return '';
  }

  /* ---------------- Hero 文案 ---------------- */

  private heroTitleKey(): string {
    if (this.view === ViewKind.Register) {
      return 'hero.register';
    }
    if (this.view === ViewKind.Home) {
      return 'hero.home';
    }
    if (this.view === ViewKind.Logs) {
      return 'hero.logs';
    }
    if (this.view === ViewKind.Users) {
      return 'hero.users';
    }
    return 'app.name';
  }

  private heroSubKey(): string {
    if (this.view === ViewKind.Register) {
      return 'hero.registerSub';
    }
    if (this.view === ViewKind.Home) {
      return 'hero.homeSub';
    }
    if (this.view === ViewKind.Logs) {
      return 'hero.logsSub';
    }
    if (this.view === ViewKind.Users) {
      return 'hero.usersSub';
    }
    return 'app.subtitle';
  }

  /* ---------------- 界面 ---------------- */

  @Builder
  bgArt() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image($r('app.media.background'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .interpolation(ImageInterpolation.High)
        .draggable(false)
      if (this.theme === 'dark') {
        Row()
          .width('100%')
          .height('100%')
          .backgroundColor(paletteOf(this.theme).scrim)
      }
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  @Builder
  shell() {
    Column() {
      if (this.view === ViewKind.Landing) {
        LandingView({
          onLogin: () => this.go(ViewKind.Login),
          onRegister: () => this.go(ViewKind.Register)
        })
      } else if (this.view === ViewKind.Login) {
        LoginView({
          prefillUser: this.loginPrefillUser,
          prefillPass: this.loginPrefillPass,
          infoMessage: this.loginInfo,
          demoAccounts: this.users,
          onBack: () => this.go(ViewKind.Landing),
          onGoRegister: () => this.go(ViewKind.Register),
          onResetDemo: () => this.confirmResetDemo(),
          tryLogin: (username: string, password: string, remember: boolean) =>
          this.doLogin(username, password, remember)
        })
      } else if (this.view === ViewKind.Register) {
        RegisterView({
          onBack: () => this.go(ViewKind.Landing),
          onGoLogin: () => this.go(ViewKind.Login),
          checkTaken: (username: string) => Repository.isUsernameTaken(username, ''),
          tryRegister: (username: string, password: string) => this.doRegister(username, password)
        })
      } else if (this.view === ViewKind.Home) {
        HomeView({
          username: this.session.username,
          name: this.session.name,
          role: this.session.role,
          loginAt: this.session.loginAt,
          permissions: permissionsFor(this.session.role),
          onLogout: () => this.doLogout(),
          onEntry: (action: string) => this.handleEntry(action)
        })
      } else if (this.view === ViewKind.Logs) {
        LogsView({
          logs: this.logs,
          username: this.session.username,
          onBack: () => this.go(ViewKind.Home),
          onClear: () => this.confirmClearLogs()
        })
      } else {
        UsersView({
          users: this.users,
          onBack: () => this.go(ViewKind.Home),
          onEdit: (id: string) => {
            this.editId = id;
          }
        })
      }
    }
    .width(this.wide ? 430 : '100%')
    .constraintSize({ maxWidth: this.wide ? 430 : 470 })
    .padding({
      left: this.wide ? 30 : 26,
      right: this.wide ? 30 : 26,
      top: this.wide ? 26 : 32,
      bottom: this.wide ? 22 : 26
    })
    .backgroundColor(paletteOf(this.theme).shellBg)
    .borderRadius(this.wide ? 22 : 26)
    .border({ width: 1, color: paletteOf(this.theme).shellBorder })
    .shadow({
      radius: 70,
      color: paletteOf(this.theme).shellShadow,
      offsetX: 0,
      offsetY: 24
    })
    .backdropBlur(20)
  }

  @Builder
  content() {
    Scroll(this.scroller) {
      if (this.wide) {
        Row({ space: 48 }) {
          Column() {
            HeroPanel({
              titleKey: this.heroTitleKey(),
              subKey: this.heroSubKey()
            })
          }
          .layoutWeight(1)
          .constraintSize({ maxWidth: 520 })
          .alignItems(HorizontalAlign.Start)

          this.shell()
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .padding({ left: 42, right: 42, top: 22 + this.safeTop, bottom: 22 + this.safeBottom })
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Center)
      } else {
        Column() {
          this.shell()
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .padding({ left: 14, right: 14, top: 24 + this.safeTop, bottom: 24 + this.safeBottom })
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.None)
  }

  @Builder
  toastLayer() {
    Stack({ alignContent: Alignment.Bottom }) {
      ToastView({ text: this.toastText })
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.None)
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      this.bgArt()

      Stack({ alignContent: Alignment.TopEnd }) {
        this.content()
        SettingsBar({
          topInset: this.safeTop,
          onToggleTheme: () => this.toggleTheme(),
          onToggleLang: () => this.toggleLang()
        })
      }
      .width('100%')
      .height('100%')

      if (this.editId !== '') {
        EditDialog({
          accountId: this.editId,
          users: this.users,
          onCancel: () => {
            this.editId = '';
          },
          onSave: (username: string, password: string) => this.saveEdit(this.editId, username, password)
        })
      }

      if (this.toastText !== '') {
        this.toastLayer()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(paletteOf(this.theme).pageBg)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}