import { Permission, Role } from '../model/Models';
import { I18n } from '../i18n/I18n';
import { paletteOf } from '../theme/Palette';
import { displayName, formatTime } from '../common/Format';
import { PageHeader } from './Common';

/** 首页功能入口。 */
class HomeEntry {
  action: string = '';
  icon: string = '';
  titleKey: string = '';
  descKey: string = '';
  permission: string = '';
}

function buildEntries(): HomeEntry[] {
  const list: HomeEntry[] = [];

  const monitor: HomeEntry = new HomeEntry();
  monitor.action = Permission.MONITOR;
  monitor.icon = '◎';
  monitor.titleKey = 'home.monitor';
  monitor.descKey = 'home.monitorDesc';
  monitor.permission = Permission.MONITOR;
  list.push(monitor);

  const control: HomeEntry = new HomeEntry();
  control.action = Permission.CONTROL;
  control.icon = '⌘';
  control.titleKey = 'home.control';
  control.descKey = 'home.controlDesc';
  control.permission = Permission.CONTROL;
  list.push(control);

  const config: HomeEntry = new HomeEntry();
  config.action = Permission.CONFIG;
  config.icon = '⚙';
  config.titleKey = 'home.config';
  config.descKey = 'home.adminOnly';
  config.permission = Permission.CONFIG;
  list.push(config);

  const logs: HomeEntry = new HomeEntry();
  logs.action = Permission.LOGS;
  logs.icon = '☰';
  logs.titleKey = 'logs.title';
  logs.descKey = 'home.adminOnly';
  logs.permission = Permission.LOGS;
  list.push(logs);

  const users: HomeEntry = new HomeEntry();
  users.action = Permission.USERS;
  users.icon = '♙';
  users.titleKey = 'home.users';
  users.descKey = 'home.usersDesc';
  users.permission = Permission.USERS;
  list.push(users);

  return list;
}

/** 首页：欢迎卡、账号概览、按权限过滤的功能入口。 */
@Component
export struct HomeView {
  @StorageProp('theme') theme: string = 'light';
  @StorageProp('lang') lang: string = 'zh';

  @Prop username: string = '';
  @Prop name: string = '';
  @Prop role: Role = Role.User;
  @Prop loginAt: number = 0;
  @Prop permissions: string[] = [];

  onLogout: () => void = () => {
  };
  onEntry: (action: string) => void = () => {
  };

  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  private tp(key: string, name: string, value: string): string {
    return I18n.tp(key, name, value, this.lang);
  }

  private visibleEntries(): HomeEntry[] {
    const list: HomeEntry[] = [];
    for (const entry of buildEntries()) {
      if (this.permissions.includes(entry.permission)) {
        list.push(entry);
      }
    }
    return list;
  }

  @Builder
  statRow(kind: string) {
    Row() {
      Text(this.t(this.statLabelKey(kind)))
        .fontSize(12)
        .fontColor(paletteOf(this.theme).muted)
      Blank()
      Text(this.statValueText(kind))
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor(paletteOf(this.theme).statStrong)
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .borderRadius(10)
    .backgroundColor(paletteOf(this.theme).cardBg)
    .border({ width: 1, color: paletteOf(this.theme).cardBorder })
  }

  private statLabelKey(kind: string): string {
    if (kind === 'account') {
      return 'home.account';
    }
    if (kind === 'role') {
      return 'home.role';
    }
    return 'home.loginTime';
  }

  private statValueText(kind: string): string {
    if (kind === 'account') {
      return this.username + this.t('ui.roleSep') + displayName(this.name, this.lang);
    }
    if (kind === 'role') {
      return I18n.roleLabel(this.role, this.lang);
    }
    return formatTime(this.loginAt);
  }

  @Builder
  entryButton(entry: HomeEntry) {
    Row({ space: 8 }) {
      Row() {
        Text(entry.icon)
          .fontSize(15)
          .fontColor(paletteOf(this.theme).iconFg)
      }
      .width(28)
      .height(28)
      .borderRadius(8)
      .backgroundColor(paletteOf(this.theme).iconBg)
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(this.t(entry.titleKey))
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor(paletteOf(this.theme).ink)
        Text(this.t(entry.descKey))
          .fontSize(10)
          .fontColor(paletteOf(this.theme).muted)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('48%')
    .padding(11)
    .borderRadius(10)
    .backgroundColor(paletteOf(this.theme).cardBg)
    .border({ width: 1, color: paletteOf(this.theme).cardBorder })
    .margin({ top: 9 })
    .onClick(() => this.onEntry(entry.action))
  }

  build() {
    Column() {
      PageHeader({
        eyebrowKey: 'home.eyebrow',
        titleKey: 'home.title',
        actionLabel: this.t('home.logout'),
        onAction: () => this.onLogout()
      })

      Row({ space: 13 }) {
        Row() {
          Text('✓')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }
        .width(34)
        .height(34)
        .borderRadius(17)
        .backgroundColor(paletteOf(this.theme).success)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(this.t('home.welcomeTitle'))
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(paletteOf(this.theme).welcomeTitle)
          Text(this.tp('home.welcomeDesc', 'name', displayName(this.name, this.lang)))
            .fontSize(12)
            .lineHeight(19)
            .fontColor(paletteOf(this.theme).welcomeText)
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .padding(18)
      .borderRadius(13)
      .backgroundColor(paletteOf(this.theme).welcomeBg)
      .border({ width: 1, color: paletteOf(this.theme).welcomeBorder })
      .alignItems(VerticalAlign.Center)

      Column({ space: 9 }) {
        this.statRow('account')
        this.statRow('role')
        this.statRow('time')
      }
      .width('100%')
      .margin({ top: 14 })

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
        ForEach(this.visibleEntries(), (entry: HomeEntry) => {
          this.entryButton(entry)
        }, (entry: HomeEntry) => entry.action)
      }
      .width('100%')
      .margin({ top: 7 })

      Text(this.t('home.tip'))
        .width('100%')
        .fontSize(11)
        .textAlign(TextAlign.Center)
        .fontColor(paletteOf(this.theme).faint)
        .margin({ top: 18 })
    }
    .width('100%')
  }
}