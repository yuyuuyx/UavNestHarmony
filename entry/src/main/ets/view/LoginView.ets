import { Account } from '../model/Models';
import { I18n } from '../i18n/I18n';
import { paletteOf } from '../theme/Palette';
import { Validators } from '../common/Validators';
import { Repository } from '../service/Repository';
import { BackButton, BrandBlock, InputField, PrimaryButton } from './Common';

/** 登录界面：账号 / 密码、记住登录、演示账号、协议入口。 */
@Component
export struct LoginView {
  @StorageProp('theme') theme: string = 'light';
  @StorageProp('lang') lang: string = 'zh';
  @StorageProp('appWide') wide: boolean = false;

  @Prop prefillUser: string = '';
  @Prop prefillPass: string = '';
  @Prop infoMessage: string = '';
  @Prop demoAccounts: Account[] = [];

  onBack: () => void = () => {
  };
  onGoRegister: () => void = () => {
  };
  onResetDemo: () => void = () => {
  };
  tryLogin: (username: string, password: string, remember: boolean) => string = () => '';

  @State username: string = '';
  @State password: string = '';
  @State usernameError: string = '';
  @State passwordError: string = '';
  @State message: string = '';
  @State messageInfo: boolean = false;
  @State loading: boolean = false;
  @State remember: boolean = true;
  /** 冷却剩余秒数；> 0 时禁止提交。 */
  @State lockSec: number = 0;
  /** 本次错误后还剩多少次尝试机会。 */
  @State attemptsLeft: number = 0;

  private lockTimer: number = -1;

  aboutToAppear(): void {
    this.username = this.prefillUser;
    this.password = this.prefillPass;
    if (this.infoMessage !== '') {
      this.message = this.infoMessage;
      this.messageInfo = true;
    }
    this.syncLock();
    if (this.lockSec > 0) {
      this.startLockTimer();
    }
  }

  aboutToDisappear(): void {
    this.stopLockTimer();
  }

  /* ---------------- 语言 ---------------- */

  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  /* ---------------- 登录失败冷却 ---------------- */

  private syncLock(): void {
    const remain: number = Repository.lockRemainingMs();
    this.lockSec = remain > 0 ? Math.ceil(remain / 1000) : 0;
    if (this.lockSec === 0) {
      this.attemptsLeft = Repository.remainingAttempts();
    }
  }

  private startLockTimer(): void {
    if (this.lockTimer !== -1) {
      return;
    }
    this.lockTimer = setInterval(() => {
      const before: number = this.lockSec;
      this.syncLock();
      if (before > 0 && this.lockSec === 0) {
        this.stopLockTimer();
        if (this.message === 'err.locked') {
          this.message = '';
        }
      }
    }, 1000);
  }

  private stopLockTimer(): void {
    if (this.lockTimer !== -1) {
      clearInterval(this.lockTimer);
      this.lockTimer = -1;
    }
  }

  private submit(): void {
    if (this.lockSec > 0) {
      this.message = 'err.locked';
      this.messageInfo = false;
      return;
    }
    this.usernameError = '';
    this.passwordError = '';
    this.message = '';
    this.messageInfo = false;
    const name: string = this.username.trim();
    const usernameError: string = Validators.username(name);
    const passwordError: string = Validators.password(this.password);
    if (usernameError !== '' || passwordError !== '') {
      this.usernameError = usernameError;
      this.passwordError = passwordError;
      return;
    }
    this.loading = true;
    setTimeout(() => {
      const error: string = this.tryLogin(name, this.password, this.remember);
      this.loading = false;
      if (error === '') {
        this.syncLock();
        return;
      }
      this.messageInfo = false;
      this.password = '';
      if (error === 'err.locked') {
        this.message = 'err.locked';
        this.syncLock();
        this.startLockTimer();
        return;
      }
      if (error === 'err.wrongPassword') {
        this.attemptsLeft = Repository.remainingAttempts();
        this.message = 'msg.attemptsLeft';
        return;
      }
      this.message = error;
    }, 450);
  }

  /** 提示行文案：冷却读秒、剩余次数都按当前语言实时拼装。 */
  private messageText(): string {
    if (this.message === '') {
      return '';
    }
    if (this.message === 'err.locked') {
      return I18n.tp('err.locked', 'sec', this.lockSec.toString(), this.lang);
    }
    if (this.message === 'msg.attemptsLeft') {
      return I18n.tp('msg.attemptsLeft', 'count', this.attemptsLeft.toString(), this.lang);
    }
    return this.t(this.message);
  }

  private fillDemo(account: Account): void {
    this.username = account.username;
    this.password = account.password;
    this.usernameError = '';
    this.passwordError = '';
    this.message = '';
  }

  /** 忘记密码 / 协议说明等纯提示信息。 */
  private showInfo(key: string): void {
    this.message = key;
    this.messageInfo = true;
  }

  private demoLabel(account: Account): string {
    return I18n.roleLabel(account.role, this.lang) + ' ' + account.username + ' / ' + account.password;
  }

  build() {
    Column() {
      Row() {
        BackButton({
          label: this.t('login.backHome'),
          onTap: () => this.onBack()
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)

      if (!this.wide) {
        BrandBlock({ titleKey: 'app.name', subtitleKey: 'app.subtitle' })
      }

      InputField({
        value: this.username,
        placeholder: this.t('login.account'),
        maxLen: 20,
        errorText: this.usernameError === '' ? '' : this.t(this.usernameError),
        onValueChange: (value: string) => {
          this.username = value;
          this.usernameError = '';
        }
      })

      InputField({
        value: this.password,
        placeholder: this.t('login.password'),
        isPassword: true,
        maxLen: 32,
        errorText: this.passwordError === '' ? '' : this.t(this.passwordError),
        onValueChange: (value: string) => {
          this.password = value;
          this.passwordError = '';
        }
      })

      Text(this.messageText())
        .width('100%')
        .constraintSize({ minHeight: 20 })
        .maxLines(2)
        .fontSize(12)
        .fontColor(this.messageInfo ? paletteOf(this.theme).primary : paletteOf(this.theme).danger)
        .margin({ top: 2, bottom: 8 })

      PrimaryButton({
        label: this.t('login.submit'),
        loading: this.loading,
        disabled: this.lockSec > 0,
        onTap: () => this.submit()
      })

      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center }) {
        Text(this.t('login.agreementPrefix'))
          .fontSize(11)
          .fontColor(paletteOf(this.theme).muted)
        Text(this.t('login.agreement'))
          .fontSize(11)
          .fontColor(paletteOf(this.theme).ink)
          .decoration({ type: TextDecorationType.Underline })
          .onClick(() => this.showInfo('msg.agreement'))
        Text(' ' + this.t('login.and') + ' ')
          .fontSize(11)
          .fontColor(paletteOf(this.theme).muted)
        Text(this.t('login.privacy'))
          .fontSize(11)
          .fontColor(paletteOf(this.theme).ink)
          .decoration({ type: TextDecorationType.Underline })
          .onClick(() => this.showInfo('msg.privacy'))
      }
      .width('100%')
      .margin({ top: 16 })

      Divider()
        .color(paletteOf(this.theme).divider)
        .strokeWidth(1)
        .margin({ top: 14, bottom: 12 })

      Column({ space: 10 }) {
        Row({ space: 6 }) {
          Checkbox({ name: 'remember', group: 'uavNest' })
            .select(this.remember)
            .selectedColor(paletteOf(this.theme).primary)
            .width(18)
            .height(18)
            .onChange((checked: boolean) => {
              this.remember = checked;
            })
          Text(this.t('login.remember'))
            .fontSize(11)
            .fontColor(paletteOf(this.theme).muted)
            .onClick(() => {
              this.remember = !this.remember;
            })
        }
        .alignItems(VerticalAlign.Center)

        Row({ space: 8 }) {
          Text(this.t('login.goRegister'))
            .fontSize(11)
            .fontColor(paletteOf(this.theme).primary)
            .onClick(() => this.onGoRegister())
          Text('·')
            .fontSize(11)
            .fontColor(paletteOf(this.theme).faint)
          Text(this.t('login.forgot'))
            .fontSize(11)
            .fontColor(paletteOf(this.theme).primary)
            .onClick(() => this.showInfo('msg.forgot'))
        }
        .alignItems(VerticalAlign.Center)

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center }) {
          Text(this.t('login.demoLabel'))
            .fontSize(11)
            .fontColor(paletteOf(this.theme).faint)
          ForEach(this.demoAccounts, (account: Account) => {
            Text(this.demoLabel(account))
              .fontSize(10)
              .fontColor(paletteOf(this.theme).muted)
              .padding({ left: 9, right: 9, top: 3, bottom: 3 })
              .borderRadius(12)
              .backgroundColor(paletteOf(this.theme).cardBg)
              .border({ width: 1, color: paletteOf(this.theme).cardBorder })
              .margin({ left: 6, top: 2 })
              .onClick(() => this.fillDemo(account))
          }, (account: Account) => account.id + '_' + account.username + '_' + account.password)
          Text(this.t('login.resetDemo'))
            .fontSize(11)
            .fontColor(paletteOf(this.theme).primary)
            .margin({ left: 8, top: 2 })
            .onClick(() => this.onResetDemo())
        }
        .width('100%')
      }
      .width('100%')
    }
    .width('100%')
    .padding({ top: this.wide ? 42 : 0 })
  }
}