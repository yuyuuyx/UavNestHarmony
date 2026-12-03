import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import {
  Account,
  AccountJson,
  accountFromJson,
  LogEntry,
  logFromJson,
  LogJson,
  LogKind,
  Role,
  Session,
  SessionJson,
  sessionFromJson,
  permissionsFor
} from '../model/Models';

const KEY_SESSION: string = 'uavNest.session';
const KEY_USERS: string = 'uavNest.users';
const KEY_LOGS: string = 'uavNest.logs';
const KEY_THEME: string = 'uavNest.theme';
const KEY_LANG: string = 'uavNest.lang';
const KEY_FAILED: string = 'uavNest.failedCount';
const KEY_LOCK: string = 'uavNest.lockUntil';

const MAX_LOGS: number = 100;
const SESSION_HOURS: number = 12;

/**
 * 数据仓库：账号、会话、日志的持久化（Preferences）与业务规则。
 * 对应 Web 版 app.js 中的 localStorage 读写 + 登录/注册/改账号逻辑。
 * 所有数据在启动时一次性读入内存，之后同步读取、异步落盘。
 */
export class Repository {
  private static pref: preferences.Preferences | null = null;
  private static users: Account[] = [];
  private static logs: LogEntry[] = [];
  private static session: Session | null = null;
  /** 未勾选「记住登录状态」时的会话只存在于内存（等价于 sessionStorage）。 */
  private static memorySession: Session | null = null;

  /** 连续密码错误次数达到该值后进入冷却。 */
  static readonly MAX_FAILED_ATTEMPTS: number = 5;
  /** 冷却时长：60 秒。 */
  static readonly LOCK_DURATION_MS: number = 60 * 1000;

  private static failedAttempts: number = 0;
  private static lockUntil: number = 0;

  static theme: string = 'light';
  static lang: string = 'zh';
  static storageReady: boolean = false;

  /* ---------------- 初始化 ---------------- */

  static async init(context: common.UIAbilityContext): Promise<void> {
    try {
      Repository.pref = await preferences.getPreferences(context, { name: 'uavNest' });
    } catch (e) {
      Repository.pref = null;
    }
    Repository.theme = Repository.readString(KEY_THEME, 'light') === 'dark' ? 'dark' : 'light';
    Repository.lang = Repository.readString(KEY_LANG, 'zh') === 'en' ? 'en' : 'zh';
    Repository.failedAttempts = Repository.readNumber(KEY_FAILED, 0);
    Repository.lockUntil = Repository.readNumber(KEY_LOCK, 0);
    if (Repository.lockRemainingMs() === 0) {
      Repository.failedAttempts = 0;
      Repository.lockUntil = 0;
    }
    Repository.seedUsers();
    Repository.logs = Repository.readLogs();
    Repository.session = Repository.restoreSession();
    Repository.storageReady = true;
  }

  /* ---------------- 账号 ---------------- */

  static getUsers(): Account[] {
    return Repository.users;
  }

  static cloneUsers(): Account[] {
    const list: Account[] = [];
    for (const u of Repository.users) {
      list.push(u.clone());
    }
    return list;
  }

  static findUserById(id: string): Account | null {
    for (const u of Repository.users) {
      if (u.id === id) {
        return u;
      }
    }
    return null;
  }

  static isUsernameTaken(username: string, exceptId: string): boolean {
    const name: string = username.trim().toLowerCase();
    for (const u of Repository.users) {
      if (u.id !== exceptId && u.username.toLowerCase() === name) {
        return true;
      }
    }
    return false;
  }

  /** 注册普通用户；返回空串表示成功，否则返回错误文案 key。 */
  static register(username: string, password: string): string {
    if (Repository.isUsernameTaken(username, '')) {
      return 'err.usernameTaken';
    }
    const account: Account = new Account();
    account.id = 'u_' + Date.now();
    account.username = username;
    account.password = password;
    account.name = username;
    account.role = Role.User;
    account.createdAt = Date.now();
    Repository.users.push(account);
    Repository.persistUsers();
    Repository.addLog(LogKind.Register, username, username);
    return '';
  }

  /** 管理员保存账号修改；返回空串表示成功，否则返回错误文案 key。 */
  static updateAccount(id: string, username: string, password: string): string {
    const target: Account | null = Repository.findUserById(id);
    if (target === null) {
      return 'toast.notFoundRetry';
    }
    if (Repository.isUsernameTaken(username, id)) {
      return 'err.usernameTaken';
    }
    const oldUsername: string = target.username;
    const nameChanged: boolean = oldUsername !== username;
    const pwdChanged: boolean = target.password !== password;
    target.username = username;
    target.password = password;
    if (target.name === oldUsername) {
      target.name = username;
    }
    Repository.persistUsers();
    Repository.addLog(LogKind.Edit, nameChanged ? username : oldUsername, oldUsername,
      nameChanged ? '1' : '0', pwdChanged ? '1' : '0');
    if (Repository.session !== null && Repository.session.id === id) {
      Repository.syncSession(target);
    }
    return '';
  }

  static resetDemo(): void {
    Repository.users = [];
    Repository.logs = [];
    Repository.session = null;
    Repository.memorySession = null;
    Repository.failedAttempts = 0;
    Repository.lockUntil = 0;
    Repository.persistLimiter();
    Repository.seedUsers();
    Repository.persistLogs();
    Repository.removeKey(KEY_SESSION);
    Repository.removeKey(KEY_LOGS);
  }

  private static seedUsers(): void {
    let list: Account[] = [];
    const raw: string = Repository.readString(KEY_USERS, '');
    if (raw !== '') {
      try {
        const parsed: AccountJson[] = JSON.parse(raw) as AccountJson[];
        for (const item of parsed) {
          list.push(accountFromJson(item));
        }
      } catch (e) {
        list = [];
      }
    }

    for (const builtin of Repository.builtinAccounts()) {
      let hit: Account | null = null;
      for (const cur of list) {
        if (cur.id === builtin.id || cur.username === builtin.username) {
          hit = cur;
          break;
        }
      }
      if (hit === null) {
        list.push(builtin);
        continue;
      }
      hit.id = builtin.id;
      hit.role = builtin.role;
      if (hit.username.trim() === '') {
        hit.username = builtin.username;
      }
      if (hit.password === '') {
        hit.password = builtin.password;
      }
      if (hit.name.trim() === '') {
        hit.name = builtin.name;
      }
    }

    const clean: Account[] = [];
    for (let i: number = 0; i < list.length; i++) {
      const u: Account = list[i];
      if (u.username.trim() === '' || u.password === '') {
        continue;
      }
      if (u.id === '') {
        u.id = 'u' + i.toString() + '_' + Date.now().toString();
      }
      u.role = u.role === Role.Admin ? Role.Admin : Role.User;
      clean.push(u);
    }
    Repository.users = clean;
    Repository.persistUsers();
  }

  private static builtinAccounts(): Account[] {
    const admin: Account = new Account();
    admin.id = 'admin';
    admin.username = 'admin';
    admin.password = '123456';
    admin.name = '系统管理员';
    admin.role = Role.Admin;
    admin.createdAt = 0;

    const user: Account = new Account();
    user.id = 'user';
    user.username = 'user';
    user.password = '123456';
    user.name = '普通用户';
    user.role = Role.User;
    user.createdAt = 0;

    return [admin, user];
  }

  /* ---------------- 登录态 ---------------- */

  static getSession(): Session | null {
    return Repository.session;
  }

  /** 登录；返回空串表示成功，否则返回错误文案 key。 */
  static login(username: string, password: string, remember: boolean): string {
    if (Repository.lockRemainingMs() > 0) {
      return 'err.locked';
    }
    let account: Account | null = null;
    for (const u of Repository.users) {
      if (u.username.toLowerCase() === username.toLowerCase() && u.password === password) {
        account = u;
        break;
      }
    }
    if (account === null) {
      const exists: boolean = Repository.isUsernameTaken(username, '');
      Repository.failedAttempts = Repository.failedAttempts + 1;
      if (Repository.failedAttempts >= Repository.MAX_FAILED_ATTEMPTS) {
        Repository.failedAttempts = 0;
        Repository.lockUntil = Date.now() + Repository.LOCK_DURATION_MS;
        Repository.persistLimiter();
        Repository.addLog(LogKind.LoginFail, username, username, 'log.reasonLocked');
        return 'err.locked';
      }
      Repository.persistLimiter();
      Repository.addLog(LogKind.LoginFail, username, username,
        exists ? 'log.reasonWrong' : 'log.reasonNotFound');
      return exists ? 'err.wrongPassword' : 'err.notFound';
    }
    Repository.failedAttempts = 0;
    Repository.lockUntil = 0;
    Repository.persistLimiter();
    const session: Session = new Session();
    session.id = account.id;
    session.username = account.username;
    session.name = account.name;
    session.role = account.role;
    session.loginAt = Date.now();
    session.expiresAt = Date.now() + SESSION_HOURS * 60 * 60 * 1000;
    Repository.session = session;
    if (remember) {
      Repository.memorySession = null;
      Repository.writeString(KEY_SESSION, JSON.stringify(session));
    } else {
      Repository.memorySession = session;
      Repository.removeKey(KEY_SESSION);
    }
    Repository.addLog(LogKind.LoginSuccess, account.username,
      account.role === Role.Admin ? 'role.admin' : 'role.user');
    return '';
  }

  static logout(): void {
    if (Repository.session !== null) {
      Repository.addLog(LogKind.Logout, Repository.session.username);
    }
    Repository.session = null;
    Repository.memorySession = null;
    Repository.removeKey(KEY_SESSION);
  }

  private static syncSession(account: Account): void {
    if (Repository.session === null || Repository.session.id !== account.id) {
      return;
    }
    Repository.session.username = account.username;
    Repository.session.name = account.name;
    Repository.session.role = account.role;
    const isMemory: boolean = Repository.memorySession !== null;
    if (isMemory) {
      Repository.memorySession = Repository.session;
    } else {
      Repository.writeString(KEY_SESSION, JSON.stringify(Repository.session));
    }
  }

  private static restoreSession(): Session | null {
    if (Repository.memorySession !== null) {
      return Repository.memorySession;
    }
    const raw: string = Repository.readString(KEY_SESSION, '');
    if (raw === '') {
      return null;
    }
    let session: Session | null = null;
    try {
      session = sessionFromJson(JSON.parse(raw) as SessionJson);
    } catch (e) {
      session = null;
    }
    if (session === null) {
      Repository.removeKey(KEY_SESSION);
      return null;
    }
    if (session.username === '' || session.expiresAt <= 0 || Date.now() > session.expiresAt) {
      Repository.removeKey(KEY_SESSION);
      return null;
    }
    const account: Account | null = Repository.findUserById(session.id);
    if (account === null) {
      Repository.removeKey(KEY_SESSION);
      return null;
    }
    session.username = account.username;
    session.name = account.name;
    session.role = account.role;
    return session;
  }

  /* ---------------- 登录失败冷却 ---------------- */

  /** 剩余冷却毫秒数；0 表示可以继续尝试。 */
  static lockRemainingMs(): number {
    if (Repository.lockUntil > Date.now()) {
      return Repository.lockUntil - Date.now();
    }
    if (Repository.lockUntil !== 0) {
      Repository.lockUntil = 0;
      Repository.failedAttempts = 0;
      Repository.persistLimiter();
    }
    return 0;
  }

  /** 冷却结束前还剩多少次尝试机会。 */
  static remainingAttempts(): number {
    const left: number = Repository.MAX_FAILED_ATTEMPTS - Repository.failedAttempts;
    return left > 0 ? left : 0;
  }

  private static persistLimiter(): void {
    Repository.writeNumber(KEY_FAILED, Repository.failedAttempts);
    Repository.writeNumber(KEY_LOCK, Repository.lockUntil);
  }

  /* ---------------- 日志 ---------------- */

  static getLogs(): LogEntry[] {
    return Repository.logs;
  }

  static cloneLogs(): LogEntry[] {
    const list: LogEntry[] = [];
    for (const e of Repository.logs) {
      list.push(e.clone());
    }
    return list;
  }

  static addLog(kind: LogKind, actor: string, arg1: string = '', arg2: string = '', arg3: string = ''): void {
    const entry: LogEntry = new LogEntry();
    entry.id = 'l' + Date.now().toString() + '_' + Math.floor(Math.random() * 10000).toString();
    entry.time = Date.now();
    entry.actor = actor;
    entry.kind = kind;
    entry.arg1 = arg1;
    entry.arg2 = arg2;
    entry.arg3 = arg3;
    Repository.logs.unshift(entry);
    if (Repository.logs.length > MAX_LOGS) {
      Repository.logs = Repository.logs.slice(0, MAX_LOGS);
    }
    Repository.persistLogs();
  }

  static clearLogs(actor: string): void {
    Repository.logs = [];
    Repository.addLog(LogKind.Clear, actor);
  }

  private static readLogs(): LogEntry[] {
    const raw: string = Repository.readString(KEY_LOGS, '');
    if (raw === '') {
      return [];
    }
    try {
      const parsed: LogJson[] = JSON.parse(raw) as LogJson[];
      const list: LogEntry[] = [];
      for (const item of parsed) {
        list.push(logFromJson(item));
      }
      return list;
    } catch (e) {
      return [];
    }
  }

  /* ---------------- 主题与语言 ---------------- */

  static setTheme(theme: string): void {
    Repository.theme = theme === 'dark' ? 'dark' : 'light';
    Repository.writeString(KEY_THEME, Repository.theme);
  }

  static setLang(lang: string): void {
    Repository.lang = lang === 'en' ? 'en' : 'zh';
    Repository.writeString(KEY_LANG, Repository.lang);
  }

  /* ---------------- 存储底层 ---------------- */

  static readString(key: string, defValue: string): string {
    if (Repository.pref === null) {
      return defValue;
    }
    try {
      const value: preferences.ValueType = Repository.pref.getSync(key, defValue);
      return typeof value === 'string' ? value : defValue;
    } catch (e) {
      return defValue;
    }
  }

  private static writeString(key: string, value: string): void {
    if (Repository.pref === null) {
      return;
    }
    try {
      Repository.pref.putSync(key, value);
      Repository.pref.flush();
    } catch (e) {
      // 存储不可用时保持内存态即可
    }
  }

  static readNumber(key: string, defValue: number): number {
    if (Repository.pref === null) {
      return defValue;
    }
    try {
      const value: preferences.ValueType = Repository.pref.getSync(key, defValue);
      return typeof value === 'number' ? value : defValue;
    } catch (e) {
      return defValue;
    }
  }

  private static writeNumber(key: string, value: number): void {
    if (Repository.pref === null) {
      return;
    }
    try {
      Repository.pref.putSync(key, value);
      Repository.pref.flush();
    } catch (e) {
      // ignore
    }
  }

  private static removeKey(key: string): void {
    if (Repository.pref === null) {
      return;
    }
    try {
      Repository.pref.deleteSync(key);
      Repository.pref.flush();
    } catch (e) {
      // ignore
    }
  }

  private static persistUsers(): void {
    Repository.writeString(KEY_USERS, JSON.stringify(Repository.users));
  }

  private static persistLogs(): void {
    Repository.writeString(KEY_LOGS, JSON.stringify(Repository.logs));
  }
}