import { Account, Role } from '../model/Models';
import { I18n } from '../i18n/I18n';
import { paletteOf } from '../theme/Palette';
import { Validators } from '../common/Validators';
import { GhostButton, InputField, PrimaryButton } from './Common';

/** 管理员修改账号弹窗。 */
@Component
export struct EditDialog {
  @StorageProp('theme') theme: string = 'light';
  @StorageProp('lang') lang: string = 'zh';
  @Prop accountId: string = '';
  @Prop users: Account[] = [];

  onCancel: () => void = () => {
  };
  onSave: (username: string, password: string) => string = () => '';

  @State username: string = '';
  @State password: string = '';
  @State originalUsername: string = '';
  @State role: Role = Role.User;
  @State usernameError: string = '';
  @State passwordError: string = '';
  @State message: string = '';

  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  private tp2(key: string, n1: string, v1: string, n2: string, v2: string): string {
    return I18n.tp2(key, n1, v1, n2, v2, this.lang);
  }

  aboutToAppear(): void {
    for (const account of this.users) {
      if (account.id === this.accountId) {
        this.username = account.username;
        this.password = account.password;
        this.originalUsername = account.username;
        this.role = account.role;
        break;
      }
    }
  }

  private submit(): void {
    this.usernameError = '';
    this.passwordError = '';
    this.message = '';

    const name: string = this.username.trim();
    let usernameError: string = Validators.username(name);
    if (usernameError === '') {
      for (const account of this.users) {
        if (account.id !== this.accountId && account.username.toLowerCase() === name.toLowerCase()) {
          usernameError = 'err.usernameTaken';
          break;
        }
      }
    }
    const passwordError: string = Validators.password(this.password);
    if (usernameError !== '' || passwordError !== '') {
      this.usernameError = usernameError;
      this.passwordError = passwordError;
      return;
    }

    const error: string = this.onSave(name, this.password);
    if (error !== '') {
      this.message = error;
    }
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(paletteOf(this.theme).modalScrim)
        .onClick(() => this.onCancel())

      Column() {
        Text(this.t('modal.title'))
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor(paletteOf(this.theme).inkStrong)

        Text(this.tp2('modal.editHint', 'username', this.originalUsername, 'role', I18n.roleLabel(this.role, this.lang)))
          .fontSize(12)
          .fontColor(paletteOf(this.theme).muted)
          .margin({ top: 5, bottom: 16 })

        InputField({
          value: this.username,
          placeholder: this.t('modal.username'),
          showLabel: true,
          labelText: this.t('modal.username'),
          compact: true,
          maxLen: 20,
          errorText: this.usernameError === '' ? '' : this.t(this.usernameError),
          onValueChange: (value: string) => {
            this.username = value;
            this.usernameError = '';
          }
        })

        InputField({
          value: this.password,
          placeholder: this.t('modal.password'),
          showLabel: true,
          labelText: this.t('modal.password'),
          compact: true,
          maxLen: 32,
          errorText: this.passwordError === '' ? '' : this.t(this.passwordError),
          onValueChange: (value: string) => {
            this.password = value;
            this.passwordError = '';
          }
        })

        Text(this.message === '' ? '' : this.t(this.message))
          .width('100%')
          .height(18)
          .fontSize(11)
          .fontColor(paletteOf(this.theme).danger)
          .margin({ top: 2 })

        Row({ space: 10 }) {
          Blank()
          GhostButton({
            label: this.t('modal.cancel'),
            onTap: () => this.onCancel()
          })
          PrimaryButton({
            label: this.t('modal.save'),
            compact: true,
            onTap: () => this.submit()
          })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .margin({ top: 6 })
      }
      .width('86%')
      .constraintSize({ maxWidth: 400 })
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 24, right: 24, top: 22, bottom: 18 })
      .borderRadius(16)
      .backgroundColor(paletteOf(this.theme).modalBg)
      .shadow({ radius: 60, color: 'rgba(15,45,85,0.22)', offsetX: 0, offsetY: 24 })
    }
    .width('100%')
    .height('100%')
  }
}