import { Role } from '../model/Models';

/**
 * 中英文案字典与切换工具（对应 Web 版 i18n.js）。
 * 采用「key, value 交替数组」构建 Map，避免 ArkTS 的对象字面量索引限制。
 */

function buildMap(pairs: string[]): Map<string, string> {
  const map: Map<string, string> = new Map<string, string>();
  for (let i: number = 0; i + 1 < pairs.length; i += 2) {
    map.set(pairs[i], pairs[i + 1]);
  }
  return map;
}

const ZH: Map<string, string> = buildMap([
  'app.title', '登录 · 无人机机巢管控系统',
  'app.name', '无人机机巢管控系统',
  'app.subtitle', '环境监测 · 远程管控',

  'hero.register', '注册普通用户',
  'hero.registerSub', '创建账号 · 加入管控平台',
  'hero.home', '管控平台',
  'hero.homeSub', '设备总览 · 远程管控',
  'hero.logs', '后台日志',
  'hero.logsSub', '操作留痕 · 安全审计',
  'hero.users', '用户管理',
  'hero.usersSub', '账号维护 · 权限分配',
  'hero.desc', '面向无人机自动机巢的一体化监管平台，实时汇聚环境传感数据，安全可靠地下达远程控制指令。',
  'hero.f1', '环境监测',
  'hero.f1d', '多源传感数据实时汇聚',
  'hero.f2', '远程管控',
  'hero.f2d', '机巢指令安全可靠下发',
  'hero.f3', '分级权限',
  'hero.f3d', '管理员与普通用户各司其职',
  'hero.foot', 'UAV NEST CONTROL SYSTEM',

  'landing.login', '登 录',
  'landing.register', '注 册',

  'login.backHome', '返回主页',
  'login.account', '账号',
  'login.password', '密码',
  'login.showPassword', '显示密码',
  'login.hidePassword', '隐藏密码',
  'login.submit', '登 录',
  'login.agreementPrefix', '登录即代表同意',
  'login.agreement', '《用户协议》',
  'login.and', '与',
  'login.privacy', '《隐私政策》',
  'login.remember', '记住登录状态',
  'login.goRegister', '立即注册',
  'login.forgot', '忘记密码？',
  'login.demoLabel', '演示账号',
  'login.resetDemo', '恢复演示数据',

  'reg.accountPh', '账号（3-20 位字母、数字或下划线）',
  'reg.passwordPh', '密码（至少 6 位）',
  'reg.confirm', '确认密码',
  'reg.submit', '注 册',
  'reg.hint', '注册账号默认为普通用户，管理员账号由实训统一分配',
  'reg.goLogin', '返回登录',

  'home.eyebrow', '系统首页 · 占位页',
  'home.title', '管控平台',
  'home.logout', '退出登录',
  'home.welcomeTitle', '登录成功',
  'home.welcomeDesc', '{name}，欢迎回来。登录态已保存，首页业务页面待后续开发。',
  'home.account', '当前账号',
  'home.role', '用户角色',
  'home.loginTime', '登录时间',
  'home.monitor', '机巢实时监控',
  'home.monitorDesc', '查看环境与设备状态',
  'home.control', '远程控制',
  'home.controlDesc', '下发常规控制指令',
  'home.config', '系统配置',
  'home.adminOnly', '管理员专属',
  'home.users', '用户管理',
  'home.usersDesc', '查看与修改账号',
  'home.tip', '下一步可在此接入：机巢列表 / 地图 / 我的 三个页签。',

  'logs.eyebrow', '管理员专属',
  'logs.title', '后台日志',
  'logs.backHome', '返回首页',
  'logs.clear', '清空日志',
  'logs.empty', '暂无日志记录',
  'logs.count', '{username} · 共 {count} 条记录',
  'logs.foot', '日志保存在本机应用数据中，仅供交互演示。',

  'users.eyebrow', '管理员专属 · 账号管理',
  'users.title', '用户管理',
  'users.backHome', '返回首页',
  'users.hint', '可查看并修改用户名与密码',
  'users.count', '共 {count} 个账号',
  'users.colUser', '用户名',
  'users.colPass', '密码',
  'users.colRole', '角色',
  'users.colAction', '操作',
  'users.edit', '修改',
  'users.foot', '演示环境明文展示密码；真实项目应存储密码哈希，不应提供读取明文能力。',

  'modal.title', '修改账号',
  'modal.editHint', '正在修改：{username}（{role}）',
  'modal.username', '用户名',
  'modal.password', '密码',
  'modal.cancel', '取消',
  'modal.save', '保存修改',

  'role.admin', '管理员',
  'role.user', '普通用户',
  'label.logs', '后台日志',
  'label.users', '用户管理',

  'err.usernameEmpty', '请输入用户名',
  'err.usernameLen', '用户名长度应为 3-20 个字符',
  'err.usernameFormat', '用户名仅支持字母、数字和下划线',
  'err.passwordEmpty', '请输入密码',
  'err.passwordMin', '密码长度不能少于 6 位',
  'err.passwordMax', '密码长度不能超过 32 位',
  'err.passwordSpace', '密码不能包含空格',
  'err.usernameTaken', '用户名已被占用',
  'err.confirmEmpty', '请再次输入密码',
  'err.confirmMismatch', '两次输入的密码不一致',
  'err.wrongPassword', '密码错误，请重新输入（可用演示账号按钮一键填入）',
  'err.notFound', '账号不存在，请检查用户名或先注册',
  'err.locked', '密码错误次数过多，已临时锁定登录，请 {sec} 秒后再试',
  'msg.attemptsLeft', '密码错误，还可尝试 {count} 次',

  'msg.registered', '注册成功，请使用新账号登录',
  'msg.forgot', '演示环境未接入找回密码，请使用下方演示账号登录或注册新账号。',
  'msg.resetConfirm', '确定恢复演示数据吗？将清空注册账号、修改记录与日志，并还原 admin/123456、user/123456。',
  'msg.resetToast', '演示数据已恢复，请重新登录',
  'msg.agreement', '演示环境：《用户协议》内容待正式项目接入。',
  'msg.privacy', '演示环境：《隐私政策》内容待正式项目接入。',
  'msg.clearLogsConfirm', '确定清空全部日志记录吗？',

  'toast.noPermission', '无权访问{label}，该功能仅管理员可用',
  'toast.notFound', '账号不存在',
  'toast.notFoundRetry', '账号不存在，请刷新后重试',
  'toast.saved', '账号信息已保存',
  'toast.pending', '{label}页面待后续开发',

  'log.systemStart', '系统启动',
  'log.systemStartDetail', '后台日志功能已就绪',
  'log.loginFail', '登录失败',
  'log.reasonWrong', '密码错误',
  'log.reasonNotFound', '账号不存在',
  'log.reasonLocked', '密码错误次数过多，已临时锁定',
  'log.loginFailDetail', '账号 {username} {reason}',
  'log.loginSuccess', '登录成功',
  'log.loginSuccessDetail', '角色：{role}',
  'log.register', '用户注册',
  'log.registerDetail', '新普通用户 {username} 注册成功',
  'log.feature', '功能访问',
  'log.featureDetail', '{label}（占位页）',
  'log.clear', '日志清空',
  'log.clearDetail', '管理员清空了历史日志',
  'log.edit', '修改用户',
  'log.editDetail', '账号 {username} 已更新（{changes}）',
  'log.logout', '退出登录',
  'log.logoutDetail', '用户主动退出',
  'log.unchanged', '信息未变化',
  'log.usernameChanged', '用户名',
  'log.passwordChanged', '密码',

  'theme.toggle', '切换明暗主题',
  'lang.short', 'EN',
  'lang.toggle', 'Switch to English',
  'ui.confirm', '确定',
  'ui.cancel', '取消',
  'ui.confirmTitle', '请确认',
  'ui.listSep', '、',
  'ui.roleSep', ' · '
]);

const EN: Map<string, string> = buildMap([
  'app.title', 'Sign In · UAV Nest Control System',
  'app.name', 'UAV Nest Control System',
  'app.subtitle', 'Environment Monitoring · Remote Control',

  'hero.register', 'Create User Account',
  'hero.registerSub', 'Create Account · Join the Platform',
  'hero.home', 'Control Platform',
  'hero.homeSub', 'Device Overview · Remote Control',
  'hero.logs', 'Audit Logs',
  'hero.logsSub', 'Operation Trail · Security Audit',
  'hero.users', 'User Management',
  'hero.usersSub', 'Account Maintenance · Role Assignment',
  'hero.desc', 'An integrated platform for automated UAV nests, aggregating environmental sensor data in real time and issuing remote control commands securely.',
  'hero.f1', 'Environment Monitoring',
  'hero.f1d', 'Real-time multi-source sensor data',
  'hero.f2', 'Remote Control',
  'hero.f2d', 'Secure and reliable nest commands',
  'hero.f3', 'Role-based Access',
  'hero.f3d', 'Admin and standard user responsibilities',
  'hero.foot', 'UAV NEST CONTROL SYSTEM',

  'landing.login', 'SIGN IN',
  'landing.register', 'SIGN UP',

  'login.backHome', 'Back to Home',
  'login.account', 'Account',
  'login.password', 'Password',
  'login.showPassword', 'Show password',
  'login.hidePassword', 'Hide password',
  'login.submit', 'SIGN IN',
  'login.agreementPrefix', 'By signing in, you agree to the',
  'login.agreement', 'Terms of Service',
  'login.and', 'and',
  'login.privacy', 'Privacy Policy',
  'login.remember', 'Remember me',
  'login.goRegister', 'Sign up now',
  'login.forgot', 'Forgot password?',
  'login.demoLabel', 'Demo accounts',
  'login.resetDemo', 'Reset demo data',

  'reg.accountPh', 'Account (3-20 letters, digits or underscore)',
  'reg.passwordPh', 'Password (at least 6 characters)',
  'reg.confirm', 'Confirm password',
  'reg.submit', 'SIGN UP',
  'reg.hint', 'New accounts are standard users; admin accounts are assigned by the training administrator.',
  'reg.goLogin', 'Back to sign in',

  'home.eyebrow', 'Home · Placeholder',
  'home.title', 'Control Platform',
  'home.logout', 'Sign out',
  'home.welcomeTitle', 'Sign-in successful',
  'home.welcomeDesc', 'Welcome back, {name}. Your session is saved. Business pages are under development.',
  'home.account', 'Current account',
  'home.role', 'User role',
  'home.loginTime', 'Sign-in time',
  'home.monitor', 'Live Nest Monitoring',
  'home.monitorDesc', 'View environment and device status',
  'home.control', 'Remote Control',
  'home.controlDesc', 'Issue routine control commands',
  'home.config', 'System Settings',
  'home.adminOnly', 'Admin only',
  'home.users', 'User Management',
  'home.usersDesc', 'View and edit accounts',
  'home.tip', 'Next steps: add Nest List / Map / Profile tabs here.',

  'logs.eyebrow', 'Admin only',
  'logs.title', 'Audit Logs',
  'logs.backHome', 'Back to Home',
  'logs.clear', 'Clear logs',
  'logs.empty', 'No log records',
  'logs.count', '{username} · {count} records',
  'logs.foot', 'Logs are stored in this app locally for demonstration only.',

  'users.eyebrow', 'Admin · Account Management',
  'users.title', 'User Management',
  'users.backHome', 'Back to Home',
  'users.hint', 'View and edit usernames and passwords',
  'users.count', '{count} accounts',
  'users.colUser', 'Username',
  'users.colPass', 'Password',
  'users.colRole', 'Role',
  'users.colAction', 'Action',
  'users.edit', 'Edit',
  'users.foot', 'Plaintext passwords are shown for demo only. Production must hash passwords and never expose them.',

  'modal.title', 'Edit Account',
  'modal.editHint', 'Editing: {username} ({role})',
  'modal.username', 'Username',
  'modal.password', 'Password',
  'modal.cancel', 'Cancel',
  'modal.save', 'Save Changes',

  'role.admin', 'Administrator',
  'role.user', 'Standard User',
  'label.logs', 'Audit Logs',
  'label.users', 'User Management',

  'err.usernameEmpty', 'Please enter a username',
  'err.usernameLen', 'Username must be 3-20 characters',
  'err.usernameFormat', 'Only letters, digits and underscores are allowed',
  'err.passwordEmpty', 'Please enter a password',
  'err.passwordMin', 'Password must be at least 6 characters',
  'err.passwordMax', 'Password must be no more than 32 characters',
  'err.passwordSpace', 'Password cannot contain spaces',
  'err.usernameTaken', 'Username is already taken',
  'err.confirmEmpty', 'Please re-enter the password',
  'err.confirmMismatch', 'Passwords do not match',
  'err.wrongPassword', 'Incorrect password. Try a demo account below.',
  'err.notFound', 'Account not found. Check the username or sign up.',
  'err.locked', 'Too many failed attempts. Sign-in is locked, try again in {sec}s.',
  'msg.attemptsLeft', 'Incorrect password. Remaining attempts: {count}.',

  'msg.registered', 'Registration complete. Sign in with your new account.',
  'msg.forgot', 'Password recovery is not available in this demo. Use a demo account or register.',
  'msg.resetConfirm', 'Reset demo data? This clears registered accounts, edits and logs, and restores admin/123456 and user/123456.',
  'msg.resetToast', 'Demo data restored. Please sign in again.',
  'msg.agreement', 'Demo only: the Terms of Service will be provided in production.',
  'msg.privacy', 'Demo only: the Privacy Policy will be provided in production.',
  'msg.clearLogsConfirm', 'Clear all log records?',

  'toast.noPermission', 'No access to {label}. Administrator only.',
  'toast.notFound', 'Account not found',
  'toast.notFoundRetry', 'Account not found. Please refresh.',
  'toast.saved', 'Account updated',
  'toast.pending', '{label} page is under development',

  'log.systemStart', 'System Start',
  'log.systemStartDetail', 'Audit log ready',
  'log.loginFail', 'Sign-in Failed',
  'log.reasonWrong', 'wrong password',
  'log.reasonNotFound', 'account not found',
  'log.reasonLocked', 'too many failed attempts, temporarily locked',
  'log.loginFailDetail', 'Account {username}: {reason}',
  'log.loginSuccess', 'Sign-in Success',
  'log.loginSuccessDetail', 'Role: {role}',
  'log.register', 'Registration',
  'log.registerDetail', 'New standard user {username} registered',
  'log.feature', 'Feature Access',
  'log.featureDetail', '{label} (placeholder)',
  'log.clear', 'Logs Cleared',
  'log.clearDetail', 'Administrator cleared history logs',
  'log.edit', 'Account Edited',
  'log.editDetail', 'Account {username} updated ({changes})',
  'log.logout', 'Sign out',
  'log.logoutDetail', 'User signed out',
  'log.unchanged', 'No changes',
  'log.usernameChanged', 'username',
  'log.passwordChanged', 'password',

  'theme.toggle', 'Toggle dark / light theme',
  'lang.short', '中',
  'lang.toggle', '切换到中文',
  'ui.confirm', 'OK',
  'ui.cancel', 'Cancel',
  'ui.confirmTitle', 'Confirm',
  'ui.listSep', ', ',
  'ui.roleSep', ' · '
]);

export class I18n {
  private static lang: string = 'zh';

  static current(): string {
    return I18n.lang;
  }

  static setLang(lang: string): void {
    I18n.lang = lang === 'en' ? 'en' : 'zh';
    AppStorage.setOrCreate('lang', I18n.lang);
  }

  /** 应用启动时同步语言，同时写入 AppStorage 以便界面刷新。 */
  static init(lang: string): void {
    I18n.setLang(lang);
  }

  /**
   * 取文案。lang 传入组件自己的 @StorageProp('lang') 时，ArkUI 才能在语言切换时
   * 追踪到该文案所在组件的依赖并实时重绘；省略时回落到全局语言。
   */
  static t(key: string, lang?: string): string {
    const current: string = lang === undefined ? I18n.lang : lang;
    const table: Map<string, string> = current === 'en' ? EN : ZH;
    const value: string | undefined = table.get(key);
    if (value !== undefined) {
      return value;
    }
    const fallback: string | undefined = ZH.get(key);
    return fallback === undefined ? key : fallback;
  }

  /** 填一个占位符 {name}。 */
  static tp(key: string, name: string, value: string, lang?: string): string {
    return I18n.t(key, lang).split('{' + name + '}').join(value);
  }

  /** 填两个占位符。 */
  static tp2(key: string, n1: string, v1: string, n2: string, v2: string, lang?: string): string {
    return I18n.tp(key, n1, v1, lang).split('{' + n2 + '}').join(v2);
  }

  /** 角色显示名：管理员 / 普通用户。 */
  static roleLabel(role: Role, lang?: string): string {
    return role === Role.Admin ? I18n.t('role.admin', lang) : I18n.t('role.user', lang);
  }
}