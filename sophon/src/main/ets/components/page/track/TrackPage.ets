import { default as SophonWindow } from '../../window/SophonWindow';
import { STAction, STClickAction, STNaviAction, STRouteAction, STScrollAction } from './SmartTrack';
import { BottomResizeBar, TitleBar } from '../../style/Styles';
import SPUtil from '../../util/SPUtil';
import { Constant } from '../../Constant';
import { JsonUtil } from '../../../../../../Index';
import { KeyValue } from '../http/HttpDetailPage';

@Component
export struct TrackPage {
  @StorageLink(Constant.StorageKey.SOPHON_ACTIONS) @Watch('onActionsChanged') actions: STAction[] = []
  private scroller: Scroller = new Scroller()

  private onActionsChanged() {
    if (this.actions?.[this.actions.length - 1]?.action != 'scroll') {
      this.scroller.scrollToIndex(this.actions.length - 1, true)
    }
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar(true, "操作记录")

        if (SPUtil.get(Constant.SPKey.SMART_TRACK, true) as boolean) {
          List({ space: 6, scroller: this.scroller }) {
            ForEach(this.actions, (item: STAction, index) => {
              ListItem() {
                Row() {
                  if (item instanceof STClickAction) {
                    this.ClickActionItem(item)
                  }
                  if (item instanceof STRouteAction) {
                    this.RouteActionItem(item)
                  }
                  if (item instanceof STNaviAction) {
                    this.NaviActionItem(item)
                  }
                  if (item instanceof STScrollAction) {
                    this.ScrollActionItem(item)
                  }
                }
              }
            })
          }
          .layoutWeight(1)
          .padding(6)
          .scrollBar(BarState.Off)
          .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)
        } else {
          Text('尚未启用\n请到设置中打开').fontSize(13).layoutWeight(1).textAlign(TextAlign.Center)
        }

        BottomResizeBar()
      }
    }.hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }

  @Builder
  ClickActionItem(item: STClickAction) {
    Column() {
      Row() {
        Text(item.no + '')
          .backgroundColor($r('app.color.orange'))
          .borderRadius(99)
          .padding(4)
          .fontWeight(500)
          .fontColor($r('app.color.white'))
          .fontSize(9)
          .constraintSize({ minWidth: 18 })
          .textAlign(TextAlign.Center)

        Image($r('app.media.so_click'))
          .width(23)
          .height(23)
          .backgroundColor($r('app.color.black10'))
          .borderRadius(999)
          .padding(5)
          .margin({ left: 4 })

        Text('点击事件').fontSize(13).margin({ left: 8 }).fontWeight(500)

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

      Divider().margin({ top: 4, bottom: 4 }).height(0.5).backgroundColor($r('app.color.black10'))

      List({ space: 12 }) {
        ForEach(this.getClickActionKvs(item), (kv: KeyValue, index) => {
          ListItem() {
            this.keyValueItemBuilder(kv.key, kv.value)
          }
        })
      }.divider({
        strokeWidth: 0.5,
        color: $r('app.color.black10'),
        startMargin: 4,
        endMargin: 4
      }).margin({ top: 6 })

    }
    .borderRadius(8)
    .backgroundColor($r('app.color.white'))
    .padding(8)
    .alignItems(HorizontalAlign.Start)
  }

  private getClickActionKvs(item: STClickAction): KeyValue[] {
    return [
      new KeyValue("组件名称", item.text),
      new KeyValue("组件类型", item.type),
      new KeyValue("组件ID", item.id),
      new KeyValue("页面名称", item.page),
      new KeyValue("组件位置", `(${item.tx},${item.ty}) (${item.area})`),
      new KeyValue("组件大小", `${item.width}x${item.height}`),
      new KeyValue("附近元素", item.near?.join('\n')),
    ].filter((item) => item.value)
  }

  @Builder
  NaviActionItem(item: STNaviAction) {
    Column() {
      Row() {
        Text(item.no + '')
          .backgroundColor($r('app.color.orange'))
          .borderRadius(99)
          .padding(4)
          .fontWeight(500)
          .fontColor($r('app.color.white'))
          .fontSize(9)
          .constraintSize({ minWidth: 18 })
          .textAlign(TextAlign.Center)

        Image($r('app.media.so_navi'))
          .width(23)
          .height(23)
          .backgroundColor($r('app.color.black10'))
          .borderRadius(999)
          .padding(5)
          .margin({ left: 4 })

        Text('Navigation事件').fontSize(13).margin({ left: 8 }).fontWeight(500)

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

      Divider().margin({ top: 4, bottom: 4 }).height(0.5).backgroundColor($r('app.color.black10'))

      List({ space: 12 }) {
        ForEach(this.getNaviActionKvs(item), (kv: KeyValue, index) => {
          ListItem() {
            this.keyValueItemBuilder(kv.key, kv.value)
          }
        })
      }.divider({
        strokeWidth: 0.5,
        color: $r('app.color.black10'),
        startMargin: 4,
        endMargin: 4
      }).margin({ top: 5 })
    }
    .borderRadius(8)
    .backgroundColor($r('app.color.white'))
    .padding(8)
    .alignItems(HorizontalAlign.Start)
  }

  private getNaviActionKvs(item: STNaviAction): KeyValue[] {
    return [
      new KeyValue("来源地", item.from?.name),
      new KeyValue("目的地", item.to?.name),
      new KeyValue("参数", item.to?.param ? JsonUtil.stringify(item.to?.param, undefined, 2) : undefined)
    ].filter((item) => item.value)
  }

  @Builder
  RouteActionItem(item: STRouteAction) {
    Column() {
      Row() {
        Text(item.no + '')
          .backgroundColor($r('app.color.orange'))
          .borderRadius(99)
          .padding(4)
          .fontWeight(500)
          .fontColor($r('app.color.white'))
          .fontSize(9)
          .constraintSize({ minWidth: 18 })
          .textAlign(TextAlign.Center)

        Image($r('app.media.so_navi'))
          .width(23)
          .height(23)
          .backgroundColor($r('app.color.black10'))
          .borderRadius(999)
          .padding(5)
          .margin({ left: 4 })

        Text('Router事件').fontSize(13).margin({ left: 8 }).fontWeight(500)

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

      Divider().margin({ top: 4, bottom: 4 }).height(0.5).backgroundColor($r('app.color.black10'))

      List({ space: 12 }) {
        ForEach(this.getRouterActionKvs(item), (kv: KeyValue, index) => {
          ListItem() {
            this.keyValueItemBuilder(kv.key, kv.value)
          }
        })
      }.divider({
        strokeWidth: 0.5,
        color: $r('app.color.black10'),
        startMargin: 4,
        endMargin: 4
      }).margin({ top: 5 })
    }
    .borderRadius(8)
    .backgroundColor($r('app.color.white'))
    .padding(8)
    .alignItems(HorizontalAlign.Start)
  }

  private getRouterActionKvs(item: STRouteAction): KeyValue[] {
    return [
      new KeyValue("页面名称", item.page),
      new KeyValue("页面状态", item.state),
    ].filter((kv: KeyValue) => kv.value)
  }

  @Builder
  ScrollActionItem(item: STScrollAction) {
    Column() {
      Row() {
        Text(item.no + '')
          .backgroundColor($r('app.color.orange'))
          .borderRadius(99)
          .padding(4)
          .fontWeight(500)
          .fontColor($r('app.color.white'))
          .fontSize(9)
          .constraintSize({ minWidth: 18 })
          .textAlign(TextAlign.Center)

        Image($r('app.media.so_scroll'))
          .width(23)
          .height(23)
          .backgroundColor($r('app.color.black10'))
          .borderRadius(999)
          .padding(5)
          .margin({ left: 4 })

        Text('组件滚动事件').fontSize(13).margin({ left: 8 }).fontWeight(500)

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

      Divider().margin({ top: 4, bottom: 4 }).height(0.5).backgroundColor($r('app.color.black10'))

      List({ space: 12 }) {
        ForEach(this.getScrollActionKvs(item), (kv: KeyValue, index) => {
          ListItem() {
            this.keyValueItemBuilder(kv.key, kv.value)
          }
        })
      }.divider({
        strokeWidth: 0.5,
        color: $r('app.color.black10'),
        startMargin: 4,
        endMargin: 4
      })
      .margin({ top: 5 })
    }
    .borderRadius(8)
    .backgroundColor($r('app.color.white'))
    .padding(8)
    .alignItems(HorizontalAlign.Start)
  }

  private getScrollActionKvs(item: STScrollAction): KeyValue[] {
    return [
      new KeyValue("组件ID", item.id),
      new KeyValue("已滚动距离", item.offset + "vp"),
    ]
  }

  @Builder
  keyValueItemBuilder(key: string | undefined, value: string | undefined) {
    Row() {
      Text(key)
        .fontSize(12)
        .fontWeight(500)
        .layoutWeight(3)
      Text(value)
        .fontSize(12)
        .maxLines(3)
        .layoutWeight(8)
        .textAlign(TextAlign.End)
        .fontColor($r('app.color.black60'))
        .fontWeight(500)
    }.alignItems(VerticalAlign.Top)
  }
}