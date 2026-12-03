import UIAbility from '@ohos.app.ability.UIAbility';
import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import Want from '@ohos.app.ability.Want';
import window from '@ohos.window';
import hilog from '@ohos.hilog';
import { Repository } from '../service/Repository';
import { WindowStyle } from '../common/WindowStyle';

const DOMAIN: number = 0x0000;
const TAG: string = 'UavNest';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, 'EntryAbility onCreate');
  }

  /**
   * 先把 Preferences 中的数据（账号 / 会话 / 日志 / 主题 / 语言）读入内存，
   * 再加载页面，保证首屏渲染时数据已就绪。
   */
  onWindowStageCreate(windowStage: window.WindowStage): void {
    Repository.init(this.context).then(() => {
      this.loadIndex(windowStage);
    }).catch(() => {
      this.loadIndex(windowStage);
    });
  }

  private loadIndex(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, TAG, 'Succeeded in loading the content.');
      try {
        const win: window.Window = windowStage.getMainWindowSync();
        const dark: boolean = Repository.theme === 'dark';
        WindowStyle.setBackground(win, dark ? '#0b1220' : '#e9eef9');
        WindowStyle.apply(win, dark);
      } catch (e) {
        hilog.error(DOMAIN, TAG, 'Failed to apply immersive window style.');
      }
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'EntryAbility onWindowStageDestroy');
  }

  onForeground(): void {
  }

  onBackground(): void {
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'EntryAbility onDestroy');
  }
}