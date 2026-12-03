import { LogEntry, LogKind } from '../model/Models';
import { I18n } from '../i18n/I18n';
import { Palette } from '../theme/Palette';

function pad2(n: number): string {
  return n < 10 ? '0' + n.toString() : n.toString();
}

/** yyyy-MM-dd HH:mm:ss，对应 Web 版 toLocaleString 的展示效果。 */
export function formatTime(ts: number): string {
  const d: Date = new Date(ts);
  return d.getFullYear().toString() + '-' + pad2(d.getMonth() + 1) + '-' + pad2(d.getDate()) +
    ' ' + pad2(d.getHours()) + ':' + pad2(d.getMinutes()) + ':' + pad2(d.getSeconds());
}

/** 内置账号的中文名按当前语言显示。 */
export function displayName(name: string, lang?: string): string {
  const current: string = lang === undefined ? I18n.current() : lang;
  if (name === '系统管理员') {
    return I18n.t('role.admin', current);
  }
  if (name === '普通用户') {
    return I18n.t('role.user', current);
  }
  return name;
}

/** 日志的标题与详情文案（按当前语言实时生成）。 */
export class LogText {
  static action(entry: LogEntry, lang?: string): string {
    return I18n.t('log.' + entry.kind, lang);
  }

  static detail(entry: LogEntry, lang?: string): string {
    const key: string = 'log.' + entry.kind + 'Detail';
    if (entry.kind === LogKind.LoginFail) {
      return I18n.tp2(key, 'username', entry.arg1, 'reason', I18n.t(entry.arg2, lang), lang);
    }
    if (entry.kind === LogKind.LoginSuccess) {
      return I18n.tp(key, 'role', I18n.t(entry.arg1, lang), lang);
    }
    if (entry.kind === LogKind.Register) {
      return I18n.tp(key, 'username', entry.arg1, lang);
    }
    if (entry.kind === LogKind.Feature) {
      return I18n.tp(key, 'label', I18n.t(entry.arg1, lang), lang);
    }
    if (entry.kind === LogKind.Edit) {
      const parts: string[] = [];
      if (entry.arg2 === '1') {
        parts.push(I18n.t('log.usernameChanged', lang));
      }
      if (entry.arg3 === '1') {
        parts.push(I18n.t('log.passwordChanged', lang));
      }
      const changes: string = parts.length === 0 ? I18n.t('log.unchanged', lang) : parts.join(I18n.t('ui.listSep', lang));
      return I18n.tp2(key, 'username', entry.arg1, 'changes', changes, lang);
    }
    return I18n.t(key, lang);
  }

  static color(entry: LogEntry, p: Palette): string {
    if (entry.kind === LogKind.LoginSuccess) {
      return p.success;
    }
    if (entry.kind === LogKind.LoginFail) {
      return p.danger;
    }
    if (entry.kind === LogKind.Register) {
      return p.info;
    }
    return p.primary;
  }
}