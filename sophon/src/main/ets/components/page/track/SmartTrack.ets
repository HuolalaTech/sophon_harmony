import { display, FrameNode } from '@kit.ArkUI';
import { JsonUtil } from '../../util/JsonUtil';
import { systemDateTime } from '@kit.BasicServicesKit';

const TAG = 'SmartTrack'

export declare type Logger = (logType: 'info' | 'error', actionJson: string, action: STAction) => void

export class SmartTrack {
  private no: number = 0

  public on(uiContext: UIContext, logger: Logger) {
    uiContext.getUIObserver()?.on('didClick', async (_event: ClickEvent, _node?: FrameNode) => {
      await this.observeClick(uiContext, _node, _event, logger);
    })
    uiContext.getUIObserver()?.on('routerPageUpdate', (info) => {
      if (info?.state == 2 || info?.state == 3) {
        const action = new STRouteAction(info?.name?.toString(), info?.state)
        action.no = ++this.no
        logger('info', JsonUtil.stringify(action), action)
      }
    })
    uiContext.getUIObserver()?.on('scrollEvent', (info) => {
      if (info?.scrollEvent == 1 && info?.offset > 0) {
        const action = new STScrollAction(info.id, info.offset)
        action.no = ++this.no
        logger('info', JsonUtil.stringify(action), action)
      }
    })
    // uiContext.getUIObserver()?.on('navDestinationUpdate', (info) => {
    //
    // })
    uiContext.getUIObserver()?.on('navDestinationSwitch', (info) => {
      const action = new STNaviAction(info.from, info.to)
      action.no = ++this.no
      logger('info', JsonUtil.stringify(action), action)
    })
  }

  public off(uiContext: UIContext) {
    uiContext?.getUIObserver().off('didClick');
    uiContext?.getUIObserver().off('routerPageUpdate');
    uiContext?.getUIObserver().off('scrollEvent');
    uiContext?.getUIObserver().off('navDestinationSwitch');
  }

  private observeClick(uiContext: UIContext, _node: FrameNode | undefined, _event: ClickEvent,
    logger: Logger): Promise<void> {
    return new Promise((resolve, reject) => {
      let pageName = uiContext.getPageInfoByUniqueId(_node?.getUniqueId())?.routerPageInfo?.name;
      if (!pageName) {
        pageName = uiContext.getRouter()?.getState()?.name;
      }
      try {
        const selfUiNode = new UiNode(_node);
        const clickAction = new STClickAction(pageName, _event.displayX, _event.displayY, selfUiNode);
        clickAction.no = ++this.no
        clickAction.parseNear(_node, selfUiNode);
        logger('info', JsonUtil.stringify(clickAction), clickAction)
      } catch (e) {
        logger('error',
          `can not parse ui tree on this click action! page: ${pageName}, node: ${_node?.getId()}, error: ${e}`,
          new STClickAction())
        resolve()
      }
    });
  }
}

export class UiNode {
  uid?: number
  type?: string
  // 用户定义的id
  id?: string
  /** vp */
  width?: number
  /** vp */
  height?: number
  text?: string

  constructor(frameNode: FrameNode | null | undefined) {
    this.uid = frameNode?.getUniqueId()
    let inspect: ESObject = frameNode?.getInspectorInfo?.() as ESObject

    this.text = inspect?.['$attrs']?.['content'] ?? inspect?.['$attrs']?.['label']
    this.type = frameNode?.getNodeType()
    this.id = inspect?.['$attrs']?.['id']
    this.width = Number.parseInt(inspect?.['$attrs']?.['width']?.replace('vp', '') ?? '')
    this.height = Number.parseInt(inspect?.['$attrs']?.['height']?.replace('vp', '') ?? '')
  }
}

export class STAction {
  no: number = 0
  time?: number
  action?: 'click' | 'navi' | 'scroll'

  constructor() {
    this.time = systemDateTime.getTime()
  }
}

export class STClickAction extends STAction {
  page?: string
  type?: string
  tx?: number
  ty?: number
  area?: string
  id?: string
  width?: number
  height?: number
  text?: string
  near?: string[] = []

  constructor(page?: string, tx?: number, ty?: number, un?: UiNode) {
    super();
    this.action = 'click'
    this.page = page
    this.tx = Math.ceil(tx ?? 0)
    this.ty = Math.ceil(ty ?? 0)
    this.area = this.hitTouchArea(this.tx, this.ty).toString() + '区'

    this.type = un?.type
    this.id = un?.id
    this.width = un?.width
    this.height = un?.height
    this.text = un?.text
  }

  /** 返回触摸点在屏幕分区的标号，屏幕分为3x4表格
   * 1   2   3
   * 4   5   6
   * 7   8   9
   * 10  11  12
   * @param x 触摸点x坐标，单位vp */
  hitTouchArea(x: number, y: number) {
    const widthVp = px2vp(display.getDefaultDisplaySync().width)
    const heightVp = px2vp(display.getDefaultDisplaySync().height)
    const colWidth = widthVp / 3
    const rowHeight = heightVp / 4
    // 计算列索引（0~2）
    const col = Math.min(2, Math.floor(x / colWidth))
    // 计算行索引（0~3）
    const row = Math.min(3, Math.floor(y / rowHeight))
    // 计算区域编号（1~12）
    return row * 3 + col + 1
  }

  parseNear(selfNode?: FrameNode, selfUiNode?: UiNode) {
    if (!selfNode || !selfUiNode) {
      return
    }
    const startTime = new Date().getTime()
    // 自身文字
    const selfText = this.getNodeChildText(selfNode, selfUiNode);
    this.text = selfText
    // 收集near 附近的文字
    let parentFrameNode = selfNode.getParent();
    if (!parentFrameNode) {
      return
    }
    const parentUiNode = new UiNode(parentFrameNode)
    if (parentUiNode.text && !this.near?.includes(parentUiNode.text)) {
      this.near?.push(parentUiNode.text)
    }
    let currIndex = -1
    for (let i = 0; i < (parentFrameNode?.getChildrenCount() ?? 0); i++) {
      if (parentFrameNode?.getChild(i)?.getUniqueId() == selfNode.getUniqueId()) {
        currIndex = i
        break
      }
    }
    if (currIndex >= 0) {
      if (currIndex >= 1) {
        const leftBro = parentFrameNode?.getChild(currIndex - 1)
        if (leftBro) {
          const leftText = this.getNodeChildText(leftBro, new UiNode(leftBro))
          if (leftText && !this.near?.includes(leftText)) {
            this.near?.push(leftText)
          }
        }
      }
      if (currIndex <= (parentFrameNode?.getChildrenCount() ?? 0) - 2) {
        const rightBro = parentFrameNode?.getChild(currIndex + 1)
        if (rightBro) {
          const rightText = this.getNodeChildText(rightBro, new UiNode(rightBro))
          if (rightText && !this.near?.includes(rightText)) {
            this.near?.push(rightText)
          }
        }
      }
    }
    // console.info(`SmartTrack click处理总耗时: ${new Date().getTime() - startTime}ms`)
  }

  getNodeChildText(node: FrameNode, uiNode: UiNode): string | undefined {
    const chineseReg = new RegExp(`[\u4E00-\u9FFF]`);
    if (chineseReg.test(uiNode.text ?? '')) {
      return uiNode.text
    }
    // 不是汉字或者空，向子节点寻找汉字
    let text = this.findTextDeepInChild(node, chineseReg, 4);
    if (!text) {
      text = this.findTextDeepInChild(node, undefined, 4);
    }
    if (!text && uiNode.text) {
      // 子节点没有汉字/字但自身有字，返回自身文字
      return uiNode.text
    }
    return text
  }

  findTextDeepInChild(node?: FrameNode | null | undefined, regex?: RegExp,
    maxChildDepth: number = 3): string | undefined {
    if (!node || maxChildDepth < 0) {
      return undefined;
    }
    for (let i = 0; i < (node?.getChildrenCount() ?? 0); i++) {
      const childNode = node.getChild(i)
      const childUiNode = new UiNode(childNode)
      if (!regex && childUiNode.text) {
        return childUiNode.text
      }
      if (regex?.test(childUiNode.text ?? '')) {
        return childUiNode.text
      }
      const grandSonText = this.findTextDeepInChild(childNode, regex, maxChildDepth - 1)
      if (grandSonText) {
        return grandSonText
      }
    }
    return undefined
  }
}

export class STRouteAction extends STAction {
  page?: string
  /** 2-show 3-hide */
  state?: string

  constructor(page?: string, state?: number) {
    super();
    this.action = 'navi'
    this.page = page
    if (state == 2) {
      this.state = 'show'
    } else if (state == 3) {
      this.state = 'hide'
    }
  }
}

export class STNavi {
  id?: string
  name?: string
  state?: number
  param?: Object
}

export class STScrollAction extends STAction {
  id?: string
  offset?: number

  constructor(id: string, offset?: number) {
    super();
    this.action = 'scroll'
    this.id = id
    this.offset = Math.ceil(px2vp(offset))
  }
}

export class STNaviAction extends STAction {
  from?: STNavi
  to?: STNavi

  constructor(from: NavDestinationInfo | NavBar, to: NavDestinationInfo | NavBar) {
    super();
    this.action = 'navi'
    if (from == 'navBar') {
      this.from = {
        name: 'navBar',
      }
    } else {
      this.from = {
        id: from.navigationId.toString(),
        name: from.name?.toString(),
        state: from.state,
        param: from.param,
      }
    }
    if (to == 'navBar') {
      this.to = {
        name: 'navBar',
      }
    } else {
      this.to = {
        id: to.navigationId.toString(),
        name: to.name?.toString(),
        state: to.state,
        param: to.param,
      }
    }
  }
}

export default new SmartTrack