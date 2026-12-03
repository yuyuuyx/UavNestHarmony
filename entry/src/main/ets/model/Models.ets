/**
 * 数据模型：账号、登录会话、操作日志。
 * 与 Web 版的 localStorage 数据结构保持一致，便于对照。
 */

export enum Role {
  Admin = 'admin',
  User = 'user'
}

/** 六个界面（对应 Web 版的六个 section）。 */
export enum ViewKind {
  Landing = 0,
  Login = 1,
  Register = 2,
  Home = 3,
  Logs = 4,
  Users = 5
}

/** 日志类型：既用于配色，也用于文案 key 的拼接。 */
export enum LogKind {
  SystemStart = 'systemStart',
  LoginFail = 'loginFail',
  LoginSuccess = 'loginSuccess',
  Register = 'register',
  Feature = 'feature',
  Clear = 'clear',
  Edit = 'edit',
  Logout = 'logout'
}

export class Permission {
  static readonly MONITOR: string = 'monitor';
  static readonly CONTROL: string = 'control';
  static readonly CONFIG: string = 'config';
  static readonly LOGS: string = 'logs';
  static readonly USERS: string = 'users';
}

/** 角色对应的功能权限。 */
export function permissionsFor(role: Role): string[] {
  if (role === Role.Admin) {
    return [Permission.MONITOR, Permission.CONTROL, Permission.CONFIG, Permission.LOGS, Permission.USERS];
  }
  return [Permission.MONITOR, Permission.CONTROL];
}

export class Account {
  id: string = '';
  username: string = '';
  password: string = '';
  name: string = '';
  role: Role = Role.User;
  createdAt: number = 0;

  clone(): Account {
    const a: Account = new Account();
    a.id = this.id;
    a.username = this.username;
    a.password = this.password;
    a.name = this.name;
    a.role = this.role;
    a.createdAt = this.createdAt;
    return a;
  }
}

export class Session {
  id: string = '';
  username: string = '';
  name: string = '';
  role: Role = Role.User;
  loginAt: number = 0;
  expiresAt: number = 0;

  clone(): Session {
    const s: Session = new Session();
    s.id = this.id;
    s.username = this.username;
    s.name = this.name;
    s.role = this.role;
    s.loginAt = this.loginAt;
    s.expiresAt = this.expiresAt;
    return s;
  }
}

export class LogEntry {
  id: string = '';
  time: number = 0;
  actor: string = '';
  kind: LogKind = LogKind.SystemStart;
  arg1: string = '';
  arg2: string = '';
  arg3: string = '';

  clone(): LogEntry {
    const e: LogEntry = new LogEntry();
    e.id = this.id;
    e.time = this.time;
    e.actor = this.actor;
    e.kind = this.kind;
    e.arg1 = this.arg1;
    e.arg2 = this.arg2;
    e.arg3 = this.arg3;
    return e;
  }
}

/* ---------- 反序列化用的松类型 ---------- */

export interface AccountJson {
  id?: string;
  username?: string;
  password?: string;
  name?: string;
  role?: string;
  createdAt?: number;
}

export interface SessionJson {
  id?: string;
  username?: string;
  name?: string;
  role?: string;
  loginAt?: number;
  expiresAt?: number;
}

export interface LogJson {
  id?: string;
  time?: number;
  actor?: string;
  kind?: string;
  arg1?: string;
  arg2?: string;
  arg3?: string;
}

export function roleOf(raw: string | undefined): Role {
  return raw === 'admin' ? Role.Admin : Role.User;
}

export function accountFromJson(raw: AccountJson): Account {
  const a: Account = new Account();
  a.id = typeof raw.id === 'string' ? raw.id : '';
  a.username = typeof raw.username === 'string' ? raw.username : '';
  a.password = typeof raw.password === 'string' ? raw.password : '';
  a.name = typeof raw.name === 'string' ? raw.name : '';
  a.role = roleOf(raw.role);
  a.createdAt = typeof raw.createdAt === 'number' ? raw.createdAt : 0;
  return a;
}

export function sessionFromJson(raw: SessionJson): Session {
  const s: Session = new Session();
  s.id = typeof raw.id === 'string' ? raw.id : '';
  s.username = typeof raw.username === 'string' ? raw.username : '';
  s.name = typeof raw.name === 'string' ? raw.name : '';
  s.role = roleOf(raw.role);
  s.loginAt = typeof raw.loginAt === 'number' ? raw.loginAt : 0;
  s.expiresAt = typeof raw.expiresAt === 'number' ? raw.expiresAt : 0;
  return s;
}

export function logFromJson(raw: LogJson): LogEntry {
  const e: LogEntry = new LogEntry();
  e.id = typeof raw.id === 'string' ? raw.id : '';
  e.time = typeof raw.time === 'number' ? raw.time : 0;
  e.actor = typeof raw.actor === 'string' ? raw.actor : '';
  e.kind = logKindOf(raw.kind);
  e.arg1 = typeof raw.arg1 === 'string' ? raw.arg1 : '';
  e.arg2 = typeof raw.arg2 === 'string' ? raw.arg2 : '';
  e.arg3 = typeof raw.arg3 === 'string' ? raw.arg3 : '';
  return e;
}

export function logKindOf(raw: string | undefined): LogKind {
  if (raw === LogKind.LoginFail) {
    return LogKind.LoginFail;
  }
  if (raw === LogKind.LoginSuccess) {
    return LogKind.LoginSuccess;
  }
  if (raw === LogKind.Register) {
    return LogKind.Register;
  }
  if (raw === LogKind.Feature) {
    return LogKind.Feature;
  }
  if (raw === LogKind.Clear) {
    return LogKind.Clear;
  }
  if (raw === LogKind.Edit) {
    return LogKind.Edit;
  }
  if (raw === LogKind.Logout) {
    return LogKind.Logout;
  }
  return LogKind.SystemStart;
}