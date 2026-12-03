import { I18n } from '../i18n/I18n';
import { BrandBlock, OutlineButton, PrimaryButton } from './Common';

/** 入口主页：只有登录与注册两个按钮。 */
@Component
export struct LandingView {
  @StorageProp('appWide') wide: boolean = false;
  @StorageProp('lang') lang: string = 'zh';
  onLogin: () => void = () => {
  };
  onRegister: () => void = () => {
  };

  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  build() {
    Column() {
      if (!this.wide) {
        BrandBlock({ titleKey: 'app.name', subtitleKey: 'app.subtitle' })
      }

      Column({ space: 12 }) {
        PrimaryButton({
          label: this.t('landing.login'),
          onTap: () => this.onLogin()
        })
        OutlineButton({
          label: this.t('landing.register'),
          onTap: () => this.onRegister()
        })
      }
      .width('100%')
      .margin({ top: this.wide ? 36 : 0, bottom: this.wide ? 24 : 0 })
    }
    .width('100%')
  }
}