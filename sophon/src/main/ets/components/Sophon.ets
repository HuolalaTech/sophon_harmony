import { common } from '@kit.AbilityKit';
import { default as SophonWindow } from '../components/window/SophonWindow';
import { Constant } from './Constant';
import { default as CustomMenuHelper } from './page/custom/CustomeMenuHelper';
import { default as HiEventWatcher } from './page/hievent/HiEventWatcher';
import { default as HttpAspect } from './page/http/HttpAspect';
import { default as LogAspect } from './page/log/LogAspect';
import { default as SmartTrack, STAction } from './page/track/SmartTrack';
import SPUtil from './util/SPUtil';

export class Sophon {
  uiAbilityContext: common.UIAbilityContext | undefined

  showFloatWindow(context: common.UIAbilityContext) {
    this.uiAbilityContext = context
    new Promise<void>(async (resolve, reject) => {
      await SPUtil.init(context)
      const window = this.uiAbilityContext?.windowStage?.getMainWindowSync()
      if (window) {
        SophonWindow.show(window.getUIContext())
      }
      this.launchAll()
    })
  }

  launchAll() {
    this.smartTrack()
    this.watchHiAppEvent()
    this.hookLogger()
  }

  closeFloatWindow() {
    this.uiAbilityContext?.windowStage?.getMainWindow().then((window) => {
      SophonWindow.close(window.getUIContext())
    })
  }

  smartTrack() {
    if (!(SPUtil.get(Constant.SPKey.SMART_TRACK, true) as boolean)) {
      return
    }
    this.uiAbilityContext?.windowStage?.getMainWindow().then((window) => {
      SmartTrack.on(window.getUIContext(),
        (logType, actionJson, action) => {
          let actions = AppStorage.get<STAction[]>(Constant.StorageKey.SOPHON_ACTIONS)
          if (!actions) {
            actions = []
            AppStorage.setOrCreate<STAction[]>(Constant.StorageKey.SOPHON_ACTIONS, actions)
          }
          if (actions.length > 300) {
            actions.splice(0, 50)
          }
          actions.push(action)
          AppStorage.setOrCreate<STAction[]>(Constant.StorageKey.SOPHON_ACTIONS, actions)
        })
    })
  }

  stopSmartTrack() {
    this.uiAbilityContext?.windowStage?.getMainWindow().then((window) => {
      SmartTrack.off(window.getUIContext())
    })
  }

  watchHiAppEvent() {
    if (!(SPUtil.get(Constant.SPKey.HI_EVENT, true) as boolean)) {
      return
    }
    HiEventWatcher.watch()
  }

  addMenu<T extends Object>(menuName: string, menuContent: ComponentContent<T>) {
    CustomMenuHelper.addMenu(menuName, menuContent)
  }

  hookLogger() {
    if (!(SPUtil.get(Constant.SPKey.HOOK_LOG, true) as boolean)) {
      return
    }
    LogAspect.start()
  }

  hookHttp() {
    HttpAspect.start()
  }
}

export default new Sophon