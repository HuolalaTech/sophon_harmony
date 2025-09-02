import { util } from '@kit.ArkTS';
import { systemDateTime } from '@kit.BasicServicesKit';
import { Constant } from '../../Constant';

export class LogAspect {
  private id: number = 0

  start() {
    util.Aspect.addAfter(console, 'log', true, (instance: console, result: void, ...args: Object[]) => {
      const vos = this.getStorageConsoleVos()
      let vo: ConsoleVo = new ConsoleVo();
      vo.id = ++this.id
      vo.type = 'log'
      vo.time = systemDateTime.getTime()
      vo.args = args
      vos.push(vo)
    })

    util.Aspect.addAfter(console, 'error', true, (instance: console, result: void, ...args: Object[]) => {
      const vos = this.getStorageConsoleVos()
      let vo: ConsoleVo = new ConsoleVo();
      vo.id = ++this.id
      vo.type = 'error'
      vo.time = systemDateTime.getTime()
      vo.args = args
      vos.push(vo)
    })

    util.Aspect.addAfter(console, 'debug', true, (instance: console, result: void, ...args: Object[]) => {
      const vos = this.getStorageConsoleVos()
      let vo: ConsoleVo = new ConsoleVo();
      vo.id = ++this.id
      vo.type = 'debug'
      vo.time = systemDateTime.getTime()
      vo.args = args
      vos.push(vo)
    })
    util.Aspect.addAfter(console, 'info', true, (instance: console, result: void, ...args: Object[]) => {
      const vos = this.getStorageConsoleVos()
      let vo: ConsoleVo = new ConsoleVo();
      vo.id = ++this.id
      vo.type = 'info'
      vo.time = systemDateTime.getTime()
      vo.args = args
      vos.push(vo)
    })
    util.Aspect.addAfter(console, 'warn', true, (instance: console, result: void, ...args: Object[]) => {
      const vos = this.getStorageConsoleVos()
      let vo: ConsoleVo = new ConsoleVo();
      vo.id = ++this.id
      vo.type = 'warn'
      vo.time = systemDateTime.getTime()
      vo.args = args
      vos.push(vo)
    })
  }

  getStorageConsoleVos() {
    let vos = AppStorage.get<ConsoleVo[]>(Constant.StorageKey.CONSOLE_LOGS)
    if (!vos) {
      vos = []
      AppStorage.setOrCreate<ConsoleVo[]>(Constant.StorageKey.CONSOLE_LOGS, vos)
    }
    if (vos.length > 300) {
      vos = vos.splice(0, 50)
    }
    return vos
  }
}

export class ConsoleVo {
  id: number = 0
  type: string = ''
  time: number = 0
  args?: Object[]
}

export default new LogAspect