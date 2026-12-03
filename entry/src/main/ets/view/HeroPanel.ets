import { I18n } from '../i18n/I18n';
import { paletteOf } from '../theme/Palette';
import { LogoMark } from './Common';

/** 横屏宽屏时左侧的品牌主题区（对应 Web 版 .hero-panel）。 */
@Component
export struct HeroPanel {
  @StorageProp('theme') theme: string = 'light';
  @StorageProp('lang') lang: string = 'zh';
  @Prop titleKey: string = 'app.name';
  @Prop subKey: string = 'app.subtitle';

  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  @Builder
  featureRow(titleKey: string, descKey: string) {
    Row({ space: 12 }) {
      Row()
        .width(9)
        .height(9)
        .borderRadius(5)
        .backgroundColor(paletteOf(this.theme).primarySoft)
        .shadow({ radius: 5, color: 'rgba(47,128,237,0.28)', offsetX: 0, offsetY: 0 })
      Column() {
        Text(this.t(titleKey))
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(paletteOf(this.theme).heroFeatureTitle)
        Text(this.t(descKey))
          .fontSize(11)
          .fontColor(paletteOf(this.theme).heroFeatureSub)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .alignItems(VerticalAlign.Center)
  }

  build() {
    Column() {
      LogoMark({ logoWidth: 108 })
      Text(this.t(this.titleKey))
        .fontSize(40)
        .fontWeight(FontWeight.Bold)
        .fontColor(paletteOf(this.theme).heroTitle)
        .letterSpacing(1)
        .lineHeight(48)
        .margin({ top: 12, bottom: 8 })
      Text(this.t(this.subKey))
        .fontSize(16)
        .letterSpacing(3)
        .fontColor(paletteOf(this.theme).heroSub)
        .margin({ bottom: 18 })
      Text(this.t('hero.desc'))
        .fontSize(13)
        .lineHeight(25)
        .fontColor(paletteOf(this.theme).heroDesc)
        .margin({ bottom: 26 })

      Column({ space: 14 }) {
        this.featureRow('hero.f1', 'hero.f1d')
        this.featureRow('hero.f2', 'hero.f2d')
        this.featureRow('hero.f3', 'hero.f3d')
      }
      .alignItems(HorizontalAlign.Start)

      Text(this.t('hero.foot'))
        .fontSize(10)
        .letterSpacing(2.4)
        .fontColor(paletteOf(this.theme).heroFoot)
        .margin({ top: 28 })
    }
    .width('100%')
    .constraintSize({ maxWidth: 520 })
    .alignItems(HorizontalAlign.Start)
  }
}