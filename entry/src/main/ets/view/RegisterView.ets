import { I18n } from '../i18n/I18n';
import { paletteOf } from '../theme/Palette';
import { Validators } from '../common/Validators';
import { BackButton, BrandBlock, InputField, PrimaryButton } from './Common';

/** 注册界面：普通用户注册。 */
@Component
export struct RegisterView {
  @StorageProp('theme') theme: string = 'light';
  @StorageProp('lang') lang: string = 'zh';
  @StorageProp('appWide') wide: boolean = false;

  onBack: () => void = () => {
  };
  onGoLogin: () => void = () => {
  };
  checkTaken: (username: string) => boolean = () => false;
  tryRegister: (username: string, password: string) => string = () => '';

  @State username: string = '';
  @State password: string = '';
  @State confirm: string = '';
  @State usernameError: string = '';
  @State passwordError: string = '';
  @State confirmError: string = '';
  @State message: string = '';

  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  private submit(): void {
    this.usernameError = '';
    this.passwordError = '';
    this.confirmError = '';
    this.message = '';

    const name: string = this.username.trim();
    let usernameError: string = Validators.username(name);
    if (usernameError === '' && this.checkTaken(name)) {
      usernameError = 'err.usernameTaken';
    }
    const passwordError: string = Validators.password(this.password, false);
    const confirmError: string = Validators.confirm(this.confirm, this.password);
    if (usernameError !== '' || passwordError !== '' || confirmError !== '') {
      this.usernameError = usernameError;
      this.passwordError = passwordError;
      this.confirmError = confirmError;
      return;
    }

    const error: string = this.tryRegister(name, this.password);
    if (error !== '') {
      this.message = error;
    }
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
        BrandBlock({ titleKey: 'hero.register', subtitleKey: 'app.subtitle' })
      }

      InputField({
        value: this.username,
        placeholder: this.t('reg.accountPh'),
        maxLen: 20,
        errorText: this.usernameError === '' ? '' : this.t(this.usernameError),
        onValueChange: (value: string) => {
          this.username = value;
          this.usernameError = '';
        }
      })

      InputField({
        value: this.password,
        placeholder: this.t('reg.passwordPh'),
        isPassword: true,
        forbidSpace: true,
        maxLen: 32,
        errorText: this.passwordError === '' ? '' : this.t(this.passwordError),
        onValueChange: (value: string) => {
          this.password = value;
          this.passwordError = '';
        }
      })

      InputField({
        value: this.confirm,
        placeholder: this.t('reg.confirm'),
        isPassword: true,
        forbidSpace: true,
        maxLen: 32,
        errorText: this.confirmError === '' ? '' : this.t(this.confirmError),
        onValueChange: (value: string) => {
          this.confirm = value;
          this.confirmError = '';
        }
      })

      Text(this.message === '' ? '' : this.t(this.message))
        .width('100%')
        .height(20)
        .fontSize(12)
        .fontColor(paletteOf(this.theme).danger)
        .margin({ top: 2, bottom: 8 })

      PrimaryButton({
        label: this.t('reg.submit'),
        onTap: () => this.submit()
      })

      Text(this.t('reg.hint'))
        .width('100%')
        .fontSize(11)
        .lineHeight(18)
        .textAlign(TextAlign.Center)
        .fontColor(paletteOf(this.theme).muted)
        .margin({ top: 16 })

      Divider()
        .color(paletteOf(this.theme).divider)
        .strokeWidth(1)
        .margin({ top: 14, bottom: 12 })

      Text(this.t('reg.goLogin'))
        .fontSize(11)
        .fontColor(paletteOf(this.theme).primary)
        .onClick(() => this.onGoLogin())
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .padding({ top: this.wide ? 42 : 0 })
  }
}