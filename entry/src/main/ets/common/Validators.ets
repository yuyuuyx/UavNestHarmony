/**
 * 表单校验：返回空串表示通过，否则返回错误文案 key。
 * 与 Web 版 validateUsername / validatePassword 规则一致。
 */
export class Validators {
  static username(value: string): string {
    const v: string = value.trim();
    if (v === '') {
      return 'err.usernameEmpty';
    }
    if (v.length < 3 || v.length > 20) {
      return 'err.usernameLen';
    }
    if (!/^[A-Za-z0-9_]+$/.test(v)) {
      return 'err.usernameFormat';
    }
    return '';
  }

  static password(value: string, allowSpace?: boolean): string {
    const allow: boolean = allowSpace === undefined ? true : allowSpace;
    if (value === '') {
      return 'err.passwordEmpty';
    }
    if (!allow && /\s/.test(value)) {
      return 'err.passwordSpace';
    }
    if (value.length < 6) {
      return 'err.passwordMin';
    }
    if (value.length > 32) {
      return 'err.passwordMax';
    }
    return '';
  }

  static confirm(value: string, password: string): string {
    if (value === '') {
      return 'err.confirmEmpty';
    }
    if (value !== password) {
      return 'err.confirmMismatch';
    }
    return '';
  }
}