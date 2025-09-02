import { default as SophonWindow } from '../../window/SophonWindow';
import { BottomResizeBar, TitleBar } from '../../style/Styles';
import { Constant } from '../../Constant';
import { ConsoleVo } from '../log/LogAspect';
import { PageNameEnum } from '../../PageMap';
import SPUtil from '../../util/SPUtil';

@Component
export struct LogPage {
  @StorageProp(Constant.StorageKey.CONSOLE_LOGS) @Watch('onEventChanged') logs: ConsoleVo[] = []
  private scroller: Scroller = new Scroller()

  private onEventChanged() {
    this.scroller.scrollToIndex(this.logs.length - 1, true)
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar(true, "Console")
        if (SPUtil.get(Constant.SPKey.HOOK_LOG, true) as boolean) {
          List({ scroller: this.scroller, space: 8 }) {
            ForEach(this.logs, (item: ConsoleVo, index: number) => {
              ListItem() {
                Column() {

                  Row() {
                    Text(item.id + '')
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


                    Text(item.type)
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
                    }).format(item.time))
                      .fontSize(11)
                      .margin({ left: 8 })
                  }

                  Row() {
                    Text(item.args?.toString())
                      .layoutWeight(1)
                      .fontSize(12)
                      .maxLines(4)
                      .fontWeight(400)
                  }.margin({ top: 6 })
                }
                .borderRadius(8)
                .backgroundColor($r('app.color.white'))
                .padding(7)
                .alignItems(HorizontalAlign.Start)
                .onClick(() => {
                  SophonWindow.pageStack.pushDestinationByName(PageNameEnum.LogDetailPage, item)
                })
              }
            }, (item: ConsoleVo, index: number) => item.id + '')
          }
          .scrollBar(BarState.Off)
          .padding(6)
          .layoutWeight(1)
          .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)
        } else {
          Text('尚未启用\n请到设置中打开').fontSize(13).layoutWeight(1).textAlign(TextAlign.Center)
        }

        BottomResizeBar()
      }
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }
}