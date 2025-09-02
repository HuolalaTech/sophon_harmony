import { GridMainPage } from '../GridMainPage'
import { PageMap } from '../PageMap'
import { BottomResizeBar, TitleBar } from '../style/Styles'
import { default as SophonWindow } from './SophonWindow'

@Builder
export function SophonWindowContent() {
  Navigation(SophonWindow.pageStack) {

    Column() {
      TitleBar(false, 'Sophon')

      GridMainPage()
        .layoutWeight(1)
        .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)

      BottomResizeBar()
    }
  }
  .navDestination(PageMap)
  .hideTitleBar(true)
  .backgroundColor($r('app.color.page_bg'))
  .width(SophonWindow.ui.isExpand ? SophonWindow.ui.windowW : 35)
  .height(SophonWindow.ui.isExpand ? SophonWindow.ui.windowH : 35)
  .shadow({ type: ShadowType.COLOR, radius: 12 })
  .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  .translate({
    x: SophonWindow.ui.isExpand ? SophonWindow.ui.windowX : SophonWindow.ui.ballX,
    y: SophonWindow.ui.isExpand ? SophonWindow.ui.windowY : SophonWindow.ui.ballY
  })
  .mode(NavigationMode.Stack)
}
