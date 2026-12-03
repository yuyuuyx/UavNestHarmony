import { Palette, paletteOf } from '../theme/Palette';
import { I18n } from '../i18n/I18n';

/** 品牌 Logo（无人机剪影）。 */
@Component
export struct LogoMark {
  @Prop logoWidth: number = 76;

  build() {
    Image($r('app.media.drone_logo'))
      .width(this.logoWidth)
      .aspectRatio(580 / 270)
      .objectFit(ImageFit.Contain)
      .draggable(false)
  }
}

/** 品牌文案区：Logo + 主标题 + 副标题。 */
@Component
export struct BrandBlock {
  @StorageProp('theme') theme: string = 'light';
  @StorageProp('lang') lang: string = 'zh';
  @Prop titleKey: string = 'app.name';
  @Prop subtitleKey: string = 'app.subtitle';
  @Prop logoWidth: number = 76;

  /** 读取 this.lang，让语言切换能触发本组件重绘。 */
  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  build() {
    Column() {
      LogoMark({ logoWidth: this.logoWidth })
      Text(this.t(this.titleKey))
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor(paletteOf(this.theme).inkStrong)
        .letterSpacing(0.5)
        .margin({ top: 13 })
        .textAlign(TextAlign.Center)
      Text(this.t(this.subtitleKey))
        .fontSize(13)
        .fontColor(paletteOf(this.theme).muted)
        .letterSpacing(1.4)
        .margin({ top: 5 })
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .margin({ top: 22, bottom: 26 })
  }
}

/** 右上角：明暗主题 / 中英文切换。 */
@Component
export struct SettingsBar {
  @StorageProp('theme') theme: string = 'light';
  @StorageProp('lang') lang: string = 'zh';
  @Prop topInset: number = 0;
  onToggleTheme: () => void = () => {
  };
  onToggleLang: () => void = () => {
  };

  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  build() {
    Row({ space: 6 }) {
      Row() {
        Image(this.theme === 'dark' ? $r('app.media.ic_theme_sun') : $r('app.media.ic_theme_moon'))
          .width(19)
          .height(19)
          .objectFit(ImageFit.Contain)
          .draggable(false)
      }
      .width(36)
      .height(36)
      .justifyContent(FlexAlign.Center)
      .borderRadius(10)
      .backgroundColor(paletteOf(this.theme).iconBtnBg)
      .border({ width: 1, color: paletteOf(this.theme).iconBtnBorder })
      .onClick(() => this.onToggleTheme())

      Row() {
        Text(this.t('lang.short'))
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor(paletteOf(this.theme).iconBtnText)
      }
      .height(36)
      .padding({ left: 9, right: 9 })
      .justifyContent(FlexAlign.Center)
      .borderRadius(10)
      .backgroundColor(paletteOf(this.theme).iconBtnBg)
      .border({ width: 1, color: paletteOf(this.theme).iconBtnBorder })
      .onClick(() => this.onToggleLang())
    }
    .margin({ top: 12 + this.topInset, right: 14 })
  }
}

/** 主按钮（登录 / 注册），支持加载态。 */
@Component
export struct PrimaryButton {
  @Prop label: string = '';
  @Prop loading: boolean = false;
  @Prop compact: boolean = false;
  @Prop disabled: boolean = false;
  onTap: () => void = () => {
  };

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Text(this.label)
        .fontSize(this.compact ? 12 : 17)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .letterSpacing(this.compact ? 0.6 : 3)
        .visibility(this.loading ? Visibility.Hidden : Visibility.Visible)
      if (this.loading) {
        LoadingProgress()
          .width(18)
          .height(18)
          .color('#FFFFFF')
      }
    }
    .width(this.compact ? 104 : '100%')
    .height(this.compact ? 38 : 50)
    .borderRadius(this.compact ? 19 : 25)
    .linearGradient({
      angle: 90,
      colors: [['#1e6fe8', 0], ['#3b9cf6', 0.52], ['#1e6fe8', 1]]
    })
    .shadow({
      radius: this.compact ? 10 : 26,
      color: 'rgba(30,111,232,0.32)',
      offsetX: 0,
      offsetY: this.compact ? 4 : 12
    })
    .opacity(this.loading ? 0.75 : (this.disabled ? 0.45 : 1))
    .onClick(() => {
      if (!this.loading && !this.disabled) {
        this.onTap();
      }
    })
  }
}

/** 次按钮（注册入口）。 */
@Component
export struct OutlineButton {
  @StorageProp('theme') theme: string = 'light';
  @Prop label: string = '';
  onTap: () => void = () => {
  };

  build() {
    Text(this.label)
      .width('100%')
      .height(50)
      .textAlign(TextAlign.Center)
      .fontSize(17)
      .fontWeight(FontWeight.Bold)
      .letterSpacing(3)
      .fontColor(paletteOf(this.theme).outlineText)
      .backgroundColor(paletteOf(this.theme).outlineBg)
      .borderRadius(25)
      .border({ width: 1, color: paletteOf(this.theme).outlineBorder })
      .shadow({ radius: 24, color: 'rgba(37,99,235,0.12)', offsetX: 0, offsetY: 10 })
      .onClick(() => this.onTap())
  }
}

/** 轻量按钮（返回首页 / 退出登录 / 清空日志等）。 */
@Component
export struct GhostButton {
  @StorageProp('theme') theme: string = 'light';
  @Prop label: string = '';
  @Prop danger: boolean = false;
  onTap: () => void = () => {
  };

  build() {
    Text(this.label)
      .fontSize(12)
      .fontColor(this.danger ? paletteOf(this.theme).danger : paletteOf(this.theme).ghostText)
      .padding({ left: 12, right: 12, top: 7, bottom: 7 })
      .borderRadius(9)
      .backgroundColor(paletteOf(this.theme).ghostBg)
      .border({ width: 1, color: paletteOf(this.theme).ghostBorder })
      .onClick(() => this.onTap())
  }
}

/** 左上角返回按钮。 */
@Component
export struct BackButton {
  @StorageProp('theme') theme: string = 'light';
  @Prop label: string = '';
  onTap: () => void = () => {
  };

  build() {
    Row({ space: 4 }) {
      Text('‹')
        .fontSize(22)
        .fontColor(paletteOf(this.theme).ghostText)
      Text(this.label)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(paletteOf(this.theme).ghostText)
    }
    .padding({ left: 8, right: 10, top: 4, bottom: 6 })
    .borderRadius(10)
    .onClick(() => this.onTap())
  }
}

/** 胶囊输入框，带错误提示与密码显隐。 */
@Component
export struct InputField {
  @StorageProp('theme') theme: string = 'light';
  @Prop value: string = '';
  @Prop placeholder: string = '';
  @Prop isPassword: boolean = false;
  /** 为 true 时禁止输入空白字符（注册密码用）。 */
  @Prop forbidSpace: boolean = false;
  @Prop errorText: string = '';
  @Prop maxLen: number = 32;
  @Prop compact: boolean = false;
  @Prop showLabel: boolean = false;
  @Prop labelText: string = '';
  onValueChange: (value: string) => void = () => {
  };

  @State focused: boolean = false;
  @State reveal: boolean = false;

  /** 密码显隐图标：隐藏时显示带斜线的「闭眼」，显示时显示睁眼。 */
  private eyeIcon(): Resource {
    if (this.reveal) {
      return this.theme === 'dark' ? $r('app.media.ic_eye_dark') : $r('app.media.ic_eye_light');
    }
    return this.theme === 'dark' ? $r('app.media.ic_eye_off_dark') : $r('app.media.ic_eye_off_light');
  }

  build() {
    Column() {
      if (this.showLabel && this.labelText !== '') {
        Text(this.labelText)
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(paletteOf(this.theme).muted)
          .margin({ bottom: 7 })
          .width('100%')
      }

      Row() {
        TextInput({ text: this.value, placeholder: this.placeholder })
          .type(this.isPassword ? (this.reveal ? InputType.Normal : InputType.Password) : InputType.Normal)
          // 密码模式自带 ASCII 过滤器，默认会过滤空格；这里按需覆盖：注册密码禁空格，其余放行。
          .inputFilter(this.forbidSpace ? '[^\\s]' : '[\\s\\S]')
          .showPasswordIcon(false)
          .maxLength(this.maxLen)
          .height('100%')
          .layoutWeight(1)
          .padding({ left: this.compact ? 14 : 21, right: 4 })
          .borderRadius(0)
          .backgroundColor(Color.Transparent)
          .fontSize(14)
          .fontColor(paletteOf(this.theme).ink)
          .caretColor(paletteOf(this.theme).primary)
          .placeholderColor(paletteOf(this.theme).placeholder)
          .placeholderFont({ size: 14 })
          .onChange((v: string) => this.onValueChange(v))
          .onFocus(() => {
            this.focused = true;
          })
          .onBlur(() => {
            this.focused = false;
          })

        if (this.isPassword) {
          Row() {
            Image(this.eyeIcon())
              .width(20)
              .height(20)
              .objectFit(ImageFit.Contain)
              .draggable(false)
          }
          .width(40)
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.reveal = !this.reveal;
          })
        }
      }
      .width('100%')
      .height(this.compact ? 44 : 50)
      .borderRadius(this.compact ? 12 : 25)
      .backgroundColor(this.compact ? paletteOf(this.theme).cardBg : paletteOf(this.theme).inputBg)
      .border({
        width: 1,
        color: this.errorText !== '' ? paletteOf(this.theme).danger :
          (this.focused ? paletteOf(this.theme).inputFocusBorder : paletteOf(this.theme).inputBorder)
      })
      .clip(true)

      Text(this.errorText)
        .width('100%')
        .height(15)
        .fontSize(11)
        .fontColor(paletteOf(this.theme).danger)
        .margin({ top: 4, left: 6 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}

/** 底部浮层提示。 */
@Component
export struct ToastView {
  @StorageProp('theme') theme: string = 'light';
  @Prop text: string = '';

  build() {
    Text(this.text)
      .fontSize(13)
      .fontColor(paletteOf(this.theme).toastText)
      .padding({ left: 16, right: 16, top: 10, bottom: 10 })
      .backgroundColor(paletteOf(this.theme).toastBg)
      .borderRadius(20)
      .shadow({ radius: 16, color: 'rgba(0,0,0,0.18)', offsetX: 0, offsetY: 6 })
      .margin({ bottom: 56 })
      .constraintSize({ maxWidth: '86%' })
      .textAlign(TextAlign.Center)
  }
}

/** 页面小标题（eyebrow）+ 主标题。 */
@Component
export struct PageHeader {
  @StorageProp('theme') theme: string = 'light';
  @StorageProp('lang') lang: string = 'zh';
  @Prop eyebrowKey: string = '';
  @Prop titleKey: string = '';
  @Prop actionLabel: string = '';
  onAction: () => void = () => {
  };

  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  build() {
    Row() {
      Column() {
        if (this.eyebrowKey !== '') {
          Text(this.t(this.eyebrowKey))
            .fontSize(12)
            .fontColor(paletteOf(this.theme).muted)
            .margin({ bottom: 5 })
        }
        Text(this.t(this.titleKey))
          .fontSize(23)
          .fontWeight(FontWeight.Bold)
          .fontColor(paletteOf(this.theme).inkStrong)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (this.actionLabel !== '') {
        GhostButton({ label: this.actionLabel, onTap: () => this.onAction() })
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .margin({ bottom: 18 })
  }
}