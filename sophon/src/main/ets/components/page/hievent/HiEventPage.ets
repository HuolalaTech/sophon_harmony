import { default as SophonWindow } from '../../window/SophonWindow';
import { BottomResizeBar, TitleBar } from '../../style/Styles';
import { Constant } from '../../Constant';
import { HiEventVo } from './HiEventVo';
import { JsonUtil } from '../../util/JsonUtil';
import SPUtil from '../../util/SPUtil';

@Component
export struct HiEventPage {
  @StorageProp(Constant.StorageKey.HI_EVENTS) @Watch('onEventChanged') hiEvents: HiEventVo[] = []
  private scroller: Scroller = new Scroller()

  private onEventChanged() {
    this.scroller.scrollToIndex(this.hiEvents.length - 1, true)
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar(true, "HiAppEvent")
        if (SPUtil.get(Constant.SPKey.HI_EVENT, true) as boolean) {
          RelativeContainer() {
            if (this.hiEvents.length <= 0) {
              Row() {
                Text("正在后台监听APP事件").fontSize(14)
                LoadingProgress()
                  .width(40)
                  .color($r('app.color.orange'))
                  .zIndex(10)
                  .margin({ left: 8 })
              }.alignRules({
                center: { anchor: '__container__', align: VerticalAlign.Center },
                middle: { anchor: '__container__', align: HorizontalAlign.Center }
              })
            }
            List({ scroller: this.scroller, space: 5 }) {
              ForEach(this.hiEvents, (item: HiEventVo, index: number) => {
                ListItem() {
                  Column() {
                    Row() {
                      Text(item.name).fontSize(12).margin({ left: 6 }).fontWeight(500)

                      Blank().layoutWeight(1)

                      Text(item.type)
                        .borderWidth(1)
                        .borderRadius(99)
                        .borderColor($r('app.color.orange'))
                        .padding(3)
                        .fontSize(8)
                        .margin({ left: 8 })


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
                      Text(JsonUtil.stringify(item.stack ?? '', undefined, 2))
                        .layoutWeight(1)
                        .fontSize(12)
                        .fontColor($r('app.color.black60'))
                        .fontWeight(500)
                    }.margin({ top: 6, left: 20 })
                  }
                  .width('100%')
                  .padding(5)
                  .borderRadius(8)
                  .backgroundColor($r('app.color.white'))
                }
              })
            }
            .scrollBar(BarState.Off)
            .padding(6)
            .layoutWeight(1)
            .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)
          }.layoutWeight(1)
        } else {
          Text('尚未启用\n请到设置中打开').fontSize(13).layoutWeight(1).textAlign(TextAlign.Center)
        }
        BottomResizeBar()
      }
    }.hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }
}