import { BottomResizeBar, TitleBar } from '../../style/Styles'
import SophonWindow from '../../window/SophonWindow'
import { FrameNode, NodeController } from '@kit.ArkUI'
import { default as CustomMenuHelper } from './CustomeMenuHelper'

@Component
export struct CustomMenuPage {
  @State name: string = ''
  private myNode: MyNodeController = new MyNodeController((rootNode: FrameNode | null) => {
    const menu = CustomMenuHelper.getMenu(this.name)
    if (menu) {
      rootNode?.addComponentContent(menu.content)
    }
  })

  build() {
    NavDestination() {
      Column() {
        TitleBar(true, this.name ?? '')

        NodeContainer(this.myNode)
          .margin({ left: 6, right: 6 })
          .layoutWeight(1)

        BottomResizeBar()
      }
    }.hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }
}

class MyNodeController extends NodeController {
  private rootNode: FrameNode | null = null
  private onReady?: (rootNode: FrameNode | null) => void = undefined

  constructor(onReady: (rootNode: FrameNode | null) => void) {
    super()
    this.onReady = onReady
  }

  aboutToAppear(): void {
    this.onReady?.(this.rootNode)
  }

  aboutToDisappear(): void {
    this.rootNode?.clearChildren()
  }

  makeNode(uiContext: UIContext): FrameNode | null {
    if (!this.rootNode) {
      this.rootNode = new FrameNode(uiContext)
    }
    return this.rootNode
  }
}