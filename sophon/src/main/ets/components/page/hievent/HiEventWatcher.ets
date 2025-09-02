import { hiAppEvent } from '@kit.PerformanceAnalysisKit';
import { Constant } from '../../Constant';
import { JsonUtil } from '../../util/JsonUtil';
import { HiEventVo } from './HiEventVo';
import systemDateTime from '@ohos.systemDateTime';

export class HiEventWatcher {
  private eventNames: Map<string, string> = new Map([
    ['APP_CRASH', '崩溃'],
    ['APP_FREEZE', '卡顿'],
    ['MAIN_THREAD_JANK', '主线程卡顿'],
    ['APP_LAUNCH', '启动'],
    ['SCROLL_JANK', '滑动卡顿'],
    ['RESOURCE_OVERLIMIT', '内存不足']
  ])

  watch() {
    hiAppEvent.addWatcher({
      name: "sophon_event_watcher",
      appEventFilters: [
        {
          domain: hiAppEvent.domain.OS,
          names: [
            hiAppEvent.event.APP_CRASH,
            hiAppEvent.event.APP_FREEZE,
            hiAppEvent.event.MAIN_THREAD_JANK,
            hiAppEvent.event.APP_LAUNCH,
            hiAppEvent.event.SCROLL_JANK,
            hiAppEvent.event.RESOURCE_OVERLIMIT
          ]
        }
      ],
      onReceive: (domain: string, appEventGroups: Array<hiAppEvent.AppEventGroup>) => {
        for (const eventGroup of appEventGroups) {
          for (const eventInfo of eventGroup.appEventInfos) {
            console.log(`onHiEventRecv: ${eventInfo.name} ${eventInfo.eventType} ${JsonUtil.stringify(eventInfo.params)}`)
            const newEvent = new HiEventVo()
            newEvent.time = systemDateTime.getTime()
            newEvent.name = this.eventNames.get(eventInfo.name)
            newEvent.type = EventTypes[eventInfo.eventType]
            newEvent.stack = eventInfo.params
            this.getStorageHttpVos().push(newEvent)
          }
        }
      }
    });
  }

  getStorageHttpVos(): HiEventVo[] {
    let events = AppStorage.get<HiEventVo[]>(Constant.StorageKey.HI_EVENTS)
    if (!events) {
      events = []
      AppStorage.setOrCreate<HiEventVo[]>(Constant.StorageKey.HI_EVENTS, events)
    }
    if (events.length > 300) {
      events.splice(0, 50)
    }
    return events
  }

  setStorageHttpVos(events: HiEventVo[]) {
    AppStorage.setOrCreate<HiEventVo[]>(Constant.StorageKey.HI_EVENTS, events)
  }
}

export enum EventTypes {
  '故障事件' = 1,
  '统计事件' = 2,
  '安全事件' = 3,
  '用户行为事件' = 4
}

export default new HiEventWatcher;