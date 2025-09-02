import { default as SPUtil } from '../util/SPUtil';
import { default as SophonWindow } from '../window/SophonWindow';
import { BottomResizeBar, TitleBar } from '../style/Styles';
import { Constant } from '../Constant';

@Component
export struct SettingPage {
  build() {
    NavDestination() {
      Column() {
        TitleBar(true, "设置")

        Stack({ alignContent: Alignment.Top }) {
          Scroll() {
            Column() {
              Row() {
                Text('启用操作记录').fontSize(13)
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: SPUtil.get(Constant.SPKey.SMART_TRACK, true) as boolean })
                  .onChange((isOn: boolean) => {
                    SPUtil.put(Constant.SPKey.SMART_TRACK, isOn)
                    this.toast()
                  })
              }.width('100%')

              Divider().margin({ top: 6, bottom: 6 }).height(0.5).backgroundColor($r('app.color.black10'))

              Row() {
                Text('启用HiEvent').fontSize(13)
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: SPUtil.get(Constant.SPKey.HI_EVENT, true) as boolean })
                  .onChange((isOn: boolean) => {
                    SPUtil.put(Constant.SPKey.HI_EVENT, isOn)
                    this.toast()
                  })
              }.width('100%')

              Divider().margin({ top: 6, bottom: 6 }).height(0.5).backgroundColor($r('app.color.black10'))

              Row() {
                Text('启用日志').fontSize(13)
                Blank()
                Toggle({ type: ToggleType.Switch, isOn: SPUtil.get(Constant.SPKey.HOOK_LOG, true) as boolean })
                  .onChange((isOn: boolean) => {
                    SPUtil.put(Constant.SPKey.HOOK_LOG, isOn)
                    this.toast()
                  })
              }.width('100%')
            }
            .borderRadius(8)
            .padding(6)
            .backgroundColor($r('app.color.white'))
            .margin({ left: 4, right: 4 })
          }
          .scrollBar(BarState.Off)
        }
        .layoutWeight(1)
        .padding(4)
        .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)

        BottomResizeBar()
      }
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }

  private toast() {
    this.getUIContext().getPromptAction().showToast({
      message: '重启APP生效'
    })
  }
}