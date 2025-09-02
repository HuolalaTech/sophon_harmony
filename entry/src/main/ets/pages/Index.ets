import { JsonUtil, Sophon } from '@huolala/sophon';
import axios, { AxiosResponse } from '@ohos/axios';
import { ComponentContent } from '@kit.ArkUI';
import { systemDateTime } from '@kit.BasicServicesKit';

@Entry
@Component
struct Index {
  @State private console: string = ''
  private consoleController: TextAreaController = new TextAreaController()
  private ax = axios.create()

  aboutToAppear(): void {
    this.addMenu()
  }

  build() {
    Column({ space: 12 }) {
      Text('Sophon Showcase').fontSize(18)
      Button('发起Axios请求 GET').onClick(async () => {
        await this.fetchAxios()
      })
      Button('发起Axios请求 POST').onClick(async () => {
        await this.fetchAxiosPost()
      })
      Button('添加菜单').onClick(async () => {
        await this.addMenu()
      })

      TextArea({ text: this.console, controller: this.consoleController })
        .layoutWeight(1)
        .borderWidth(1)
        .borderRadius(8)
        .borderColor(Color.Orange)
        .fontSize(12)
    }.height('100%')
    .width('100%')
    .padding(6)
  }

  private appendConsole(text: string) {
    this.console += `${text}\n\n`
    this.consoleController.addText(`${text}\n\n`)
  }

  private async fetchAxios() {
    const response: AxiosResponse =
      await this.ax.request({ baseURL: 'https://jsonplaceholder.typicode.com/', url: 'users' })
    this.appendConsole(`fetchAxios: ${JsonUtil.stringify(response.data, undefined, 2)}`)
  }

  private async fetchAxiosPost() {
    const response: AxiosResponse = await this.ax.post("https://jsonplaceholder.typicode.com/posts", JSON.stringify({
      title: "foo",
      body: "bar",
      userId: 1,
    }))
    this.appendConsole(`fetchAxios: ${JsonUtil.stringify(response.data, undefined, 2)}`)
  }

  private async addMenu() {
    let randomTitle: string = `标题${systemDateTime.getTime().toString().substring(10, 13)}`;
    let randomText: string = `内容${systemDateTime.getTime().toString().substring(10, 13)}`;
    const cc = new ComponentContent(this.getUIContext(), wrapBuilder(CustomMenu), randomText)
    console.log(`addMenu: ${randomTitle}`, 'aaa', 'bb', randomText, cc)
    Sophon.addMenu(randomTitle, cc)
  }
}

@Builder
function CustomMenu(t: string) {
  CustomCom({ text: t })
}

@Component
struct CustomCom {
  @State text: string = ''

  build() {
    Text(this.text)
      .width('100%')
      .height('100%')
      .backgroundColor('#5FFFFF00')
      .textAlign(TextAlign.Center)
      .onClick(() => {
        this.text = `内容${systemDateTime.getTime().toString().substring(10, 13)}`;
      })
  }
}