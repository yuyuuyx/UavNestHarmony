import { Account } from '../model/Models';
import { I18n } from '../i18n/I18n';
import { paletteOf } from '../theme/Palette';
import { PageHeader } from './Common';

/** 用户管理（仅管理员）：账号列表，可进入修改弹窗。 */
@Component
export struct UsersView {
  @StorageProp('theme') theme: string = 'light';
  @StorageProp('lang') lang: string = 'zh';
  @Prop users: Account[] = [];
  onBack: () => void = () => {
  };
  onEdit: (id: string) => void = () => {
  };

  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  private tp(key: string, name: string, value: string): string {
    return I18n.tp(key, name, value, this.lang);
  }

  @Builder
  tableHead() {
    Row() {
      Text(this.t('users.colUser')).fontSize(10).fontWeight(FontWeight.Bold).fontColor(paletteOf(this.theme).tableHeadText).layoutWeight(1)
      Text(this.t('users.colPass')).fontSize(10).fontWeight(FontWeight.Bold).fontColor(paletteOf(this.theme).tableHeadText).layoutWeight(1)
      Text(this.t('users.colRole')).fontSize(10).fontWeight(FontWeight.Bold).fontColor(paletteOf(this.theme).tableHeadText).width(64)
      Text(this.t('users.colAction')).fontSize(10).fontWeight(FontWeight.Bold).fontColor(paletteOf(this.theme).tableHeadText).width(52)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .backgroundColor(paletteOf(this.theme).tableHeadBg)
  }

  @Builder
  userRow(account: Account) {
    Row() {
      Text(account.username)
        .fontSize(11)
        .fontColor(paletteOf(this.theme).ink)
        .layoutWeight(1)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(account.password)
        .fontSize(11)
        .fontColor(paletteOf(this.theme).ink)
        .layoutWeight(1)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(I18n.roleLabel(account.role, this.lang))
        .fontSize(11)
        .fontColor(paletteOf(this.theme).muted)
        .width(64)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Row() {
        Text(this.t('users.edit'))
          .fontSize(10)
          .fontColor(paletteOf(this.theme).primary)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(6)
          .backgroundColor(paletteOf(this.theme).ghostBg)
          .border({ width: 1, color: paletteOf(this.theme).ghostBorder })
          .onClick(() => this.onEdit(account.id))
      }
      .width(52)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .border({ width: { bottom: 1 }, color: { bottom: paletteOf(this.theme).cardBorder } })
  }

  build() {
    Column() {
      PageHeader({
        eyebrowKey: 'users.eyebrow',
        titleKey: 'users.title',
        actionLabel: this.t('users.backHome'),
        onAction: () => this.onBack()
      })

      Row() {
        Text(this.tp('users.count', 'count', this.users.length.toString()))
          .fontSize(12)
          .fontColor(paletteOf(this.theme).muted)
          .layoutWeight(1)
        Text(this.t('users.hint'))
          .fontSize(11)
          .fontColor(paletteOf(this.theme).faint)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .margin({ bottom: 10 })

      Column() {
        this.tableHead()
        ForEach(this.users, (account: Account) => {
          this.userRow(account)
        }, (account: Account) => account.id)
      }
      .width('100%')
      .borderRadius(10)
      .backgroundColor(paletteOf(this.theme).cardBg)
      .border({ width: 1, color: paletteOf(this.theme).cardBorder })
      .clip(true)

      Text(this.t('users.foot'))
        .width('100%')
        .fontSize(10)
        .lineHeight(16)
        .textAlign(TextAlign.Center)
        .fontColor(paletteOf(this.theme).faint)
        .margin({ top: 18 })
    }
    .width('100%')
  }
}