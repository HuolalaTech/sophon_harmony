import { PageNameEnum } from '../../PageMap'
import { BottomResizeBar, TitleBar } from '../../style/Styles'
import SophonWindow from '../../window/SophonWindow'
import { ConsoleVo } from './LogAspect'

@Component
export struct LogDetailPage {
  @State consoleVo: ConsoleVo | undefined = undefined

  aboutToAppear(): void {
    const vos = SophonWindow.pageStack.getParamByName(PageNameEnum.LogDetailPage) as ConsoleVo[]
    if (vos) {
      this.consoleVo = vos?.[0]
    }
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar(true, "日志详情")

        Stack({ alignContent: Alignment.Top }) {
          Scroll() {
            Column() {

              Row() {
                Text(this.consoleVo?.id + '')
                  .backgroundColor($r('app.color.orange'))
                  .borderRadius(99)
                  .padding({
                    left: 3,
                    right: 3,
                    top: 2,
                    bottom: 2
                  })
                  .fontWeight(400)
                  .fontColor($r('app.color.white'))
                  .fontSize(8)
                  .constraintSize({ minWidth: 15 })
                  .textAlign(TextAlign.Center)


                Text(this.consoleVo?.type)
                  .fontSize(12)
                  .margin({ left: 8 })
                  .fontWeight(500)

                Blank().layoutWeight(1)

                Text(new Intl.DateTimeFormat('zh-CN', {
                  hour: '2-digit',
                  minute: '2-digit',
                  second: '2-digit',
                  fractionalSecondDigits: 3,
                  hour12: false
                }).format(this.consoleVo?.time))
                  .fontSize(11)
                  .margin({ left: 8 })
              }

              Row() {
                Text(this.consoleVo?.args?.toString())
                  .layoutWeight(1)
                  .fontSize(12)
                  .fontWeight(400)
                  .copyOption(CopyOptions.LocalDevice)
                  .borderRadius(8)
                  .backgroundColor($r('app.color.white'))
                  .padding(7)
                  .margin({ top: 5 })
              }.margin({ top: 6 })
            }
            .width('100%')
            .padding({ top: 4, bottom: 4 })
          }
          .scrollBar(BarState.Off)
        }
        .layoutWeight(1)
        .padding(6)
        .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)

        BottomResizeBar()
      }
    }.hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }
}