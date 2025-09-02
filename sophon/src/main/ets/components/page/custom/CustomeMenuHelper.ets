import { Constant } from '../../Constant'

export class CustomMenuHelper {
  addMenu(menuName: string, menuContent: ComponentContent<Object>) {
    const newMenu = new CustomMenuVo(menuName, menuContent)
    let menus = AppStorage.get<CustomMenuVo[]>(Constant.StorageKey.CUSTOM_MENUS)
    if (!menus) {
      menus = []
    }
    menus?.push(newMenu)
    AppStorage.setOrCreate<CustomMenuVo[]>(Constant.StorageKey.CUSTOM_MENUS, menus)
  }

  getMenu(name: string): CustomMenuVo | undefined {
    const menus = AppStorage.get<CustomMenuVo[]>(Constant.StorageKey.CUSTOM_MENUS)
    return menus?.find((menu) => {
      return menu.name == name
    })
  }
}

export class CustomMenuVo {
  name: string
  content: ComponentContent<Object>

  constructor(name: string, content: ComponentContent<Object>) {
    this.name = name
    this.content = content
  }
}


export default new CustomMenuHelper