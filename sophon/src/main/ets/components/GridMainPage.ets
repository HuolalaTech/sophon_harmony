import { default as SophonWindow } from './window/SophonWindow';
import { PageNameEnum } from './PageMap';
import { CustomMenuVo } from './page/custom/CustomeMenuHelper';
import { Constant } from './Constant';

@Component
export struct GridMainPage {
  @StorageProp(Constant.StorageKey.CUSTOM_MENUS) @Watch('onCustomMenuAdded') customMenus: CustomMenuVo[] = []
  @State gridItems: GridItemVo[] = [
    new GridItemVo($r('app.media.so_summary'), '基本信息', () => {
      SophonWindow.pageStack.pushDestinationByName(PageNameEnum.SummaryInfoPage, undefined)
    }),
    new GridItemVo($r('app.media.so_folder'), '沙盒文件', () => {
      SophonWindow.pageStack.pushDestinationByName(PageNameEnum.SandboxFilePage, undefined)
    }),
    new GridItemVo($r('app.media.so_action'), '操作记录', () => {
      SophonWindow.pageStack.pushDestinationByName(PageNameEnum.TrackPage, undefined)
    }),
    new GridItemVo($r('app.media.so_chart'), '统计', () => {
      SophonWindow.pageStack.pushDestinationByName(PageNameEnum.ProfilePage, undefined)
    }),
    new GridItemVo($r('app.media.so_warning'), 'HiEvent', () => {
      SophonWindow.pageStack.pushDestinationByName(PageNameEnum.HiEventPage, undefined)
    }),
    new GridItemVo($r('app.media.so_net'), 'HTTP', () => {
      SophonWindow.pageStack.pushDestinationByName(PageNameEnum.HttpPage, undefined)
    }),
    new GridItemVo($r('app.media.so_log'), '日志', () => {
      SophonWindow.pageStack.pushDestinationByName(PageNameEnum.LogPage, undefined)
    }),
    new GridItemVo($r('app.media.so_setting'), '设置', () => {
      SophonWindow.pageStack.pushDestinationByName(PageNameEnum.SettingPage, undefined)
    }),
  ]

  onCustomMenuAdded() {
    // 把第8个以后的菜单清除一遍，再重新添加
    this.gridItems.splice(8)
    this.customMenus.forEach((menu, index) => {
      const customGridItem = new GridItemVo($r('app.media.so_star'), menu.name, () => {
        SophonWindow.pageStack.pushDestinationByName(menu.name, undefined)
      })
      this.gridItems.push(customGridItem)
    })
  }

  build() {
    Column() {
      Grid() {
        ForEach(this.gridItems, (item: GridItemVo) => {
          GridItem() {
            Column() {
              Image(item.icon)
                .width(38)
                .height(38)
              Text(item.name)
                .fontSize(13)
                .fontWeight(500)
                .width('100%')
                .margin({ top: 8 })
                .textAlign(TextAlign.Center)
            }.onClick(() => {
              item.click?.()
            })
          }
        })
      }
      .padding(16)
      .columnsTemplate('repeat(auto-stretch, 60)')
      .columnsGap(16)
      .rowsGap(26)
    }
  }
}


class GridItemVo {
  icon?: Resource
  name?: ResourceStr
  click?: Function

  constructor(icon: Resource, name: ResourceStr, click: Function) {
    this.icon = icon
    this.name = name
    this.click = click
  }
}