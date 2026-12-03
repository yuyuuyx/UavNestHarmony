import { LogEntry } from '../model/Models';
import { I18n } from '../i18n/I18n';
import { paletteOf } from '../theme/Palette';
import { formatTime, LogText } from '../common/Format';
import { GhostButton, PageHeader } from './Common';

/** 后台日志（仅管理员）：操作留痕列表。 */
@Component
export struct LogsView {
  @StorageProp('theme') theme: string = 'light';
  @StorageProp('lang') lang: string = 'zh';
  @Prop logs: LogEntry[] = [];
  @Prop username: string = '';
  onBack: () => void = () => {
  };
  onClear: () => void = () => {
  };

  private t(key: string): string {
    return I18n.t(key, this.lang);
  }

  private tp2(key: string, n1: string, v1: string, n2: string, v2: string): string {
    return I18n.tp2(key, n1, v1, n2, v2, this.lang);
  }

  @Builder
  logItem(entry: LogEntry) {
    Column() {
      Row() {
        Text(formatTime(entry.time))
          .fontSize(11)
          .fontColor(paletteOf(this.theme).faint)
          .layoutWeight(1)
        Text(entry.actor)
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor(paletteOf(this.theme).statStrong)
      }
      .width('100%')

      Text(LogText.action(entry, this.lang))
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor(LogText.color(entry, paletteOf(this.theme)))
        .margin({ top: 4 })

      Text(LogText.detail(entry, this.lang))
        .fontSize(11)
        .lineHeight(18)
        .fontColor(paletteOf(this.theme).muted)
        .margin({ top: 2 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 11, right: 11, top: 10, bottom: 10 })
    .borderRadius(9)
    .backgroundColor(paletteOf(this.theme).cardBg)
    .border({ width: 1, color: paletteOf(this.theme).cardBorder })
  }

  build() {
    Column() {
      PageHeader({
        eyebrowKey: 'logs.eyebrow',
        titleKey: 'logs.title',
        actionLabel: this.t('logs.backHome'),
        onAction: () => this.onBack()
      })

      Row() {
        Text(this.tp2('logs.count', 'username', this.username, 'count', this.logs.length.toString()))
          .fontSize(12)
          .fontColor(paletteOf(this.theme).muted)
          .layoutWeight(1)
        GhostButton({
          label: this.t('logs.clear'),
          danger: true,
          onTap: () => this.onClear()
        })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .margin({ bottom: 10 })

      if (this.logs.length === 0) {
        Text(this.t('logs.empty'))
          .width('100%')
          .textAlign(TextAlign.Center)
          .fontSize(12)
          .fontColor(paletteOf(this.theme).muted)
          .padding({ top: 26, bottom: 26 })
          .borderRadius(10)
          .border({ width: 1, color: paletteOf(this.theme).cardBorder, style: BorderStyle.Dashed })
      } else {
        List({ space: 7 }) {
          ForEach(this.logs, (entry: LogEntry) => {
            ListItem() {
              this.logItem(entry)
            }
          }, (entry: LogEntry) => entry.id)
        }
        .width('100%')
        .height(330)
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
      }

      Text(this.t('logs.foot'))
        .width('100%')
        .fontSize(10)
        .textAlign(TextAlign.Center)
        .fontColor(paletteOf(this.theme).faint)
        .margin({ top: 18 })
    }
    .width('100%')
  }
}