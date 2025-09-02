import { default as SophonWindow } from '../../window/SophonWindow';
import { BottomResizeBar, TitleBar } from '../../style/Styles';
import { JsonUtil } from '../../util/JsonUtil';
import { HttpVo } from './HttpAspect';
import { AxiosHeaders } from '@ohos/axios';
import { uri } from '@kit.ArkTS';
import { pasteboard } from '@kit.BasicServicesKit';
import { PageNameEnum } from '../../PageMap';

@Component
export struct HttpDetailPage {
  @State httpVo: HttpVo | undefined = undefined
  @State private selectedIndex: number = 0;
  @State private reqListGroups: ListGroup[] = []
  @State private respListGroups: ListGroup[] = []

  aboutToAppear(): void {
    const vos = SophonWindow.pageStack.getParamByName(PageNameEnum.HttpDetailPage) as HttpVo[]
    if (vos) {
      this.httpVo = vos?.[0]
      const reqBasicGroup = new ListGroup('概览', this.getReqBasicInfo(this.httpVo))
      reqBasicGroup.copyText = reqBasicGroup.kvs.map((item) => {
        return `${item.key}: ${item.value}`
      }).join('\n')
      this.reqListGroups.push(reqBasicGroup)

      const reqQueryValueGroup = new ListGroup('请求参数 (QueryValue)', this.getReqQueryValues(this.httpVo))
      reqQueryValueGroup.copyText = reqQueryValueGroup.kvs.map((item) => {
        return `&${item.key}=${item.value}`
      }).join('\n')
      this.reqListGroups.push(reqQueryValueGroup)

      const reqHeaderGroup = new ListGroup('请求头(Header)', this.getReqHeaders(this.httpVo))
      reqHeaderGroup.copyText = reqHeaderGroup.kvs.map((item) => {
        return `${item.key}: ${item.value}`
      }).join('\n')
      this.reqListGroups.push(reqHeaderGroup)

      const reqBodyGroup = new ListGroup('请求体(Body)', this.getReqBody(this.httpVo))
      reqBodyGroup.copyText = reqHeaderGroup.kvs.map((item) => {
        return `${item.key}: ${item.value}`
      }).join('\n')
      this.reqListGroups.push(reqBodyGroup)

      const respBasicGroup = new ListGroup('概览', this.getRespBasicInfo(this.httpVo))
      respBasicGroup.copyText = respBasicGroup.kvs.map((item) => {
        return `${item.key}: ${item.value}`
      }).join('\n')
      this.respListGroups.push(respBasicGroup)

      const respHeaderGroup = new ListGroup('响应头 (Header)', this.getRespHeaders(this.httpVo))
      respHeaderGroup.copyText = respHeaderGroup.kvs.map((item) => {
        return `${item.key}: ${item.value}`
      }).join('\n')
      this.respListGroups.push(respHeaderGroup)

      let respOnlyData: KeyValue[] = this.getRespData(this.httpVo);
      if (respOnlyData.length > 0) {
        const respDataGroup = new ListGroup('响应数据 (仅data部分)', respOnlyData)
        respDataGroup.copyText = JsonUtil.stringify(this.httpVo.response?.data?.['data'])
        this.respListGroups.push(respDataGroup)
      }

      const respFullGroup = new ListGroup('响应数据 (全部)', this.getRespFull(this.httpVo))
      respFullGroup.copyText = JsonUtil.stringify(this.httpVo.response?.data)
      this.respListGroups.push(respFullGroup)
    }
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar(true, "Http")
        Tabs() {
          TabContent() {
            this.HttpTabContent(this.reqListGroups)
          }.tabBar(this.smallTabBar(0, '请求'))

          TabContent() {
            this.HttpTabContent(this.respListGroups)
          }.tabBar(this.smallTabBar(1, '响应'))
        }
        .onChange((index: number) => {
          this.selectedIndex = index
        })
        .barHeight(30)
        .layoutWeight(1)
        .padding(6)
        .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)

        BottomResizeBar()
      }
    }.hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }

  getReqBasicInfo(httpVo: HttpVo | undefined): KeyValue[] {
    const kvs: KeyValue[] = []
    kvs.push(new KeyValue('URL', (httpVo?.request?.baseURL || '') + httpVo?.request?.url))
    kvs.push(new KeyValue('method', httpVo?.request?.method?.toUpperCase() || ''))
    kvs.push(new KeyValue('时间', new Intl.DateTimeFormat('zh-CN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit',
      fractionalSecondDigits: 3,
      hour12: false
    }).format(httpVo?.extra?.reqTime)))
    return kvs
  }

  getRespBasicInfo(httpVo: HttpVo | undefined): KeyValue[] {
    const kvs: KeyValue[] = []
    kvs.push(new KeyValue('URL', (httpVo?.request?.baseURL || '') + httpVo?.request?.url))
    kvs.push(new KeyValue('Status', httpVo?.response?.status + ''))
    kvs.push(new KeyValue('时间', new Intl.DateTimeFormat('zh-CN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit',
      fractionalSecondDigits: 3,
      hour12: false
    }).format(httpVo?.extra?.respTime)))
    return kvs
  }

  getReqQueryValues(httpVo: HttpVo | undefined): KeyValue[] {
    const kvs: KeyValue[] = []

    // url
    if (httpVo?.request?.url) {
      const reqUri = new uri.URI(httpVo?.request?.url || '');
      const queryNames = reqUri.getQueryNames()
      const querys = queryNames.map((name: string) => {
        const queryValue = new KeyValue(name, reqUri.getQueryValues(name).join(','))
        return queryValue
      })
      kvs.push(...querys)
    }

    // 解析Params
    const paramStr = JsonUtil.stringify(httpVo?.request?.params)
    if (paramStr) {
      JsonUtil.parse(paramStr, (key: string, value: Object) => {
        if (key) {
          if (key == 'args') {
            try {
              const args = JsonUtil.parse(value as string)
              if (args) {
                kvs.push(new KeyValue(key, JsonUtil.stringify(args, undefined, 2)))
              }
            } catch (e) {
              console.log(`parse args error: ${e}`)
            }
          } else {
            kvs.push(new KeyValue(key, JsonUtil.stringify(value, undefined, 2)))
          }
        }
        return value
      })
    }
    return kvs
  }

  getReqBody(httpVo: HttpVo | undefined) {
    const bodyObj = JsonUtil.parse(httpVo?.request?.data || '')
    if (!bodyObj) {
      return []
    }
    return [new KeyValue(undefined, JsonUtil.stringify(bodyObj, undefined, 2))]
  }

  getReqHeaders(httpVo: HttpVo | undefined) {
    const kvs: KeyValue[] = []
    const header = httpVo?.request?.headers
    if (header instanceof AxiosHeaders) {
      kvs.push(...this.getHeader(header))
    }
    return kvs
  }

  getRespHeaders(httpVo: HttpVo | undefined) {
    const kvs: KeyValue[] = []
    const header = httpVo?.response?.headers
    if (header instanceof AxiosHeaders) {
      kvs.push(...this.getHeader(header))
    }
    return kvs
  }

  getHeader(header: AxiosHeaders) {
    const kvs: KeyValue[] = []
    const normalize = header.normalize(true)
    for (let normalizeElement of normalize) {
      const kv = new KeyValue(normalizeElement[0], normalizeElement[1] + '')
      kvs.push(kv)
    }
    return kvs
  }

  getRespData(httpVo: HttpVo | undefined) {
    const kvs: KeyValue[] = []
    const dataStr = JsonUtil.stringify(httpVo?.response?.data?.['data'], undefined, 2)
    if (!dataStr) {
      return []
    }
    kvs.push(new KeyValue(undefined, dataStr))
    return kvs
  }

  getRespFull(httpVo: HttpVo | undefined) {
    const kvs: KeyValue[] = []
    const dataStr = JsonUtil.stringify(httpVo?.response?.data, undefined, 2)
    kvs.push(new KeyValue(undefined, dataStr))
    return kvs
  }

  @Builder
  ListGroupHeader(group: ListGroup) {
    Row() {
      Text(group.title)
        .fontSize(12)
        .fontColor($r('app.color.white'))
        .padding({
          top: 4,
          bottom: 4,
          left: 8,
          right: 8
        })

      Blank()

      Text('复制')
        .fontSize(11)
        .fontColor($r('app.color.orange'))
        .backgroundColor($r('app.color.white'))
        .borderRadius(99)
        .padding({
          left: 4,
          right: 4,
          top: 1,
          bottom: 1
        })
        .margin({ right: 8 })
        .onClick(() => {
          let pasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, group.copyText);
          pasteboard.getSystemPasteboard().setData(pasteData, (err, data) => {
            if (!err) {
              this.getUIContext().getPromptAction().showToast({
                message: '已复制'
              })
            }
          });
        })
    }.width('100%')
    .backgroundColor($r('app.color.orange20'))
    .border({
      radius: {
        topLeft: 4,
        topRight: 4
      }
    })
  }

  @Builder
  HttpTabContent(groups: ListGroup[]) {
    Column() {
      List({ space: 8 }) {
        ForEach(groups, (group: ListGroup, index: number) => {
          ListItemGroup({ header: this.ListGroupHeader(group) }) {
            ForEach(group.kvs, (kv: KeyValue, index2: number) => {
              ListItem() {
                Column() {
                  Row() {
                    Text(kv.key)
                      .layoutWeight(1)
                      .fontSize(12)
                      .fontWeight(500)
                      .copyOption(CopyOptions.LocalDevice)
                      .visibility(kv.key ? Visibility.Visible : Visibility.None)
                    Text(kv.value)
                      .layoutWeight(2)
                      .margin({ left: 6 })
                      .fontSize(12)
                      .textAlign(TextAlign.Start)
                      .fontColor($r('app.color.black60'))
                      .fontWeight(500)
                      .copyOption(CopyOptions.LocalDevice)
                  }.alignItems(VerticalAlign.Top).margin({ top: 4 }).padding({ left: 4, right: 4 })

                  // Divider().margin({ top: 5 }).height(0.5).backgroundColor($r('app.color.black10')).visibility()
                }.margin({ left: 6, right: 6, bottom: 6 })
              }
            })
          }.divider({
            strokeWidth: 0.5,
            color: $r('app.color.black10'),
            startMargin: 4,
            endMargin: 4
          }).borderRadius(8).backgroundColor($r('app.color.white')).margin({ top: 4 })
        })
      }.sticky(StickyStyle.Header).layoutWeight(1)
    }.layoutWeight(1)
  }

  @Builder
  smallTabBar(index: number, name: string) {
    Column() {
      Text(name)
        .fontColor(this.selectedIndex === index ? $r('app.color.orange') : $r('app.color.black'))
        .fontSize(13)
        .fontWeight(this.selectedIndex === index ? 500 : 400)
        .alignSelf(ItemAlign.Center)

      Flex()
        .width(50)
        .height(3)
        .borderRadius(99)
        .backgroundColor(this.selectedIndex === index ? $r('app.color.orange') : $r('app.color.transparent'))
        .margin({ top: 3 })
    }.height(30)
  }
}

class ListGroup {
  title: string = ''
  kvs: KeyValue[] = []
  copyText: string = ''

  constructor(title: string, kvs: KeyValue[]) {
    this.title = title
    this.kvs = kvs
  }
}

export class KeyValue {
  /** 若为空则不展示 */
  key?: string
  value?: string

  constructor(key?: string, value?: string) {
    this.key = key
    this.value = value
  }
}