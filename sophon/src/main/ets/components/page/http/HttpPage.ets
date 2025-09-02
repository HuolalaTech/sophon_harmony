import { Constant } from '../../Constant';
import { default as SophonWindow } from '../../window/SophonWindow';
import { PageNameEnum } from '../../PageMap';
import { BottomResizeBar, TitleBar } from '../../style/Styles';
import { HttpVo } from './HttpAspect';

@Component
export struct HttpPage {
  @StorageProp(Constant.StorageKey.HTTP_RECORDS) @Watch('onHttpAdded') httpVos: HttpVo[] = []
  private scroller: Scroller = new Scroller()

  onHttpAdded() {
    this.scroller.scrollToIndex(this.httpVos.length - 1, true)
  }

  aboutToAppear(): void {

  }

  build() {
    NavDestination() {
      Column() {
        TitleBar(true, "HTTP")
        List({ scroller: this.scroller, space: 8 }) {
          ForEach(this.httpVos, (item: HttpVo, index: number) => {
            ListItem() {
              this.ItemBuilder(item)
            }
          })
        }
        .scrollBar(BarState.Off)
        .padding(6)
        .layoutWeight(1)
        .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)

        BottomResizeBar()
      }
    }.hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }

  @Builder
  ItemBuilder(item: HttpVo) {
    Column() {
      Row() {
        Text(item.extra.id.toString())
          .backgroundColor($r('app.color.orange'))
          .borderRadius(99)
          .padding({
            left: 3,
            right: 3,
            top: 2,
            bottom: 2
          })
          .fontWeight(500)
          .fontColor($r('app.color.white'))
          .fontSize(8)
          .constraintSize({ minWidth: 15 })
          .textAlign(TextAlign.Center)


        Text(item.request?.method?.toUpperCase()).fontSize(11).margin({ left: 4 })

        Blank().layoutWeight(1)

        Text(item.response?.status?.toString())
          .borderWidth(1)
          .borderRadius(99)
          .borderColor($r('app.color.orange'))
          .padding({ left: 2, right: 2 })
          .fontSize(8)
          .margin({ left: 8 })
          .visibility(item.response?.status ? Visibility.Visible : Visibility.None)


        Text(new Intl.DateTimeFormat('zh-CN', {
          hour: '2-digit',
          minute: '2-digit',
          second: '2-digit',
          fractionalSecondDigits: 3,
          hour12: false
        }).format(item.extra.reqTime))
          .fontSize(11)
          .margin({ left: 8 })
      }

      Row() {
        Text(((item.request?.baseURL || '')) + item.request?.url)
          .layoutWeight(1)
          .fontSize(12)
          .maxLines(3)
          .fontWeight(500)
      }.margin({ top: 6 })
    }
    .borderRadius(8)
    .backgroundColor($r('app.color.white'))
    .padding(8)
    .alignItems(HorizontalAlign.Start)
    .onClick(() => {
      SophonWindow.pageStack.pushDestinationByName(PageNameEnum.HttpDetailPage, item)
    })
  }
}

