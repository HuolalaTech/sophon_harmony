import { TrackPage } from './page/track/TrackPage';
import { HiEventPage } from './page/hievent/HiEventPage';
import { HttpDetailPage } from './page/http/HttpDetailPage';
import { HttpPage } from './page/http/HttpPage';
import { LogPage } from './page/log/LogPage';
import { LogDetailPage } from './page/log/LogDetailPage';
import { ProfilePage } from './page/ProfilePage';
import { SandboxFilePage } from './page/SandboxFilePage';
import { SettingPage } from './page/SettingPage';
import { SummaryInfoPage } from './page/SummaryInfoPage';
import { CustomMenuPage } from './page/custom/CustomMenuPage';

export enum PageNameEnum {
  /** 基本信息 */
  SummaryInfoPage = 'SummaryInfoPage',
  /** 统计页面：内存、cpu图表 */
  ProfilePage = 'ProfilePage',
  /** 沙盒文件 */
  SandboxFilePage = 'SandboxFilePage',
  /** 操作记录 */
  TrackPage = 'TrackPage',
  /** HiAppEvent */
  HiEventPage = 'HiEventPage',
  /** Http调用 */
  HttpPage = 'HttpPage',
  /** http调用详情 */
  HttpDetailPage = 'HttpDetailPage',
  /** 日志 */
  LogPage = 'LogPage',
  /** 日志 */
  LogDetailPage = 'LogDetailPage',
  /** 设置 */
  SettingPage = 'SettingPage'
}

@Builder
export function PageMap(name: string, param: Object) {
  if (name == PageNameEnum.ProfilePage) {
    ProfilePage()
  } else if (name == PageNameEnum.SandboxFilePage) {
    SandboxFilePage()
  } else if (name == PageNameEnum.TrackPage) {
    TrackPage()
  } else if (name == PageNameEnum.SummaryInfoPage) {
    SummaryInfoPage()
  } else if (name == PageNameEnum.HiEventPage) {
    HiEventPage()
  } else if (name == PageNameEnum.HttpPage) {
    HttpPage()
  } else if (name == PageNameEnum.HttpDetailPage) {
    HttpDetailPage()
  } else if (name == PageNameEnum.LogPage) {
    LogPage()
  } else if (name == PageNameEnum.LogDetailPage) {
    LogDetailPage()
  } else if (name == PageNameEnum.SettingPage) {
    SettingPage()
  } else {
    CustomMenuPage({ name: name })
  }
}

