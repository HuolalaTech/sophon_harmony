import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

class SPUtil {
  private sp: preferences.Preferences | undefined = undefined

  async init(abilityContext: common.UIAbilityContext) {
    this.sp = preferences.getPreferencesSync(abilityContext, { name: 'sophon_sp' })
  }

  get(key: string, defValue: preferences.ValueType) {
    return this.sp?.getSync(key, defValue)
  }

  put(key: string, defValue: preferences.ValueType) {
    this.sp?.putSync(key, defValue)
    this.sp?.flush(() => {

    })
  }
}

export default new SPUtil;