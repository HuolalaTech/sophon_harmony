import { SophonWindowParam } from './SophonWindowParam'
import { ComponentContent, display } from '@kit.ArkUI'
import { SophonWindowContent } from './SophonWindowContent'

/** 主入口-悬浮窗管理 */
export class SophonWindow {
  private windowCC?: ComponentContent<SophonWindowParam>
  ui: SophonWindowParam = new SophonWindowParam(0, 0, 35, 35, false)
  pageStack: NavPathStack = new NavPathStack()

  onEntryClick?: () => void
  onPanGestureUpdate?: (offsetX: number, offsetY: number) => void
  onPanGestureEnd?: () => void
  onResizeGestureUpdate?: (offsetX: number, offsetY: number) => void
  onResizeGestureEnd?: () => void

  show(uiContext: UIContext) {
    const overlayNode = uiContext.getOverlayManager()
    if (this.windowCC) {
      overlayNode.removeComponentContent(this.windowCC)
    }
    const defaultBallX =
      uiContext.px2vp((display.getDefaultDisplaySync().availableWidth / 2) - 70) // 屏幕中心右移半个屏幕再-70
    const defaultBallY =
      uiContext.px2vp((display.getDefaultDisplaySync().availableHeight / 2) / 3 * 2) // 从屏幕中心向下移动2/3个半屏幕高度
    const defaultWindowW = uiContext.px2vp(display.getDefaultDisplaySync().availableWidth * 0.75)
    const defaultWindowH = uiContext.px2vp(display.getDefaultDisplaySync().availableHeight * 0.6)
    const minX = -(uiContext.px2vp((display.getDefaultDisplaySync().availableWidth / 2) - 75))
    const minY = -(uiContext.px2vp((display.getDefaultDisplaySync().availableHeight / 2) - 120))
    const maxX = uiContext.px2vp((display.getDefaultDisplaySync().availableWidth / 2) - 65)
    const maxY = uiContext.px2vp((display.getDefaultDisplaySync().availableHeight / 2) - 75)
    const minWindowW = 170
    const minWindowH = 220
    const maxWindowW = uiContext.px2vp(display.getDefaultDisplaySync().availableWidth * 0.9)
    const maxWindowH = uiContext.px2vp(display.getDefaultDisplaySync().availableHeight * 0.8)

    this.ui = new SophonWindowParam(defaultBallX, defaultBallY, 35, 35, false)
    this.ui.lastWindowX = 0
    this.ui.lastWindowY = 0
    this.ui.lastWindowW = defaultWindowW
    this.ui.lastWindowH = defaultWindowH

    this.windowCC = new ComponentContent(uiContext, wrapBuilder(SophonWindowContent))

    this.onPanGestureUpdate = (offsetX: number, offsetY: number) => {
      if (this.ui.isExpand) {
        this.ui.windowX = this.ui.lastWindowX + offsetX
        this.ui.windowY = this.ui.lastWindowY + offsetY
        if (this.ui.windowX < minX) {
          this.ui.windowX = minX
        }
        if (this.ui.windowY < minY) {
          this.ui.windowY = minY
        }
        if (this.ui.windowX > maxX) {
          this.ui.windowX = maxX
        }
        if (this.ui.windowY > maxY) {
          this.ui.windowY = maxY
        }
      } else {
        this.ui.ballX = this.ui.lastBallX + offsetX
        this.ui.ballY = this.ui.lastBallY + offsetY
        if (this.ui.ballX < minX) {
          this.ui.ballX = minX
        }
        if (this.ui.ballY < minY) {
          this.ui.ballY = minY
        }
        if (this.ui.ballX > maxX) {
          this.ui.ballX = maxX
        }
        if (this.ui.ballY > maxY) {
          this.ui.ballY = maxY
        }
      }
      this.windowCC?.update(this.ui)
    }
    this.onPanGestureEnd = () => {
      if (this.ui.isExpand) {
        this.ui.lastWindowX = this.ui.windowX
        this.ui.lastWindowY = this.ui.windowY
      } else {
        this.ui.lastBallX = this.ui.ballX
        this.ui.lastBallY = this.ui.ballY
      }
    }
    this.onResizeGestureUpdate = (ox: number, oy: number) => {
      if (this.ui.isExpand) {
        this.ui.windowW = this.ui.lastWindowW + ox
        this.ui.windowH = this.ui.lastWindowH + oy
        if (this.ui.windowW < minWindowW) {
          this.ui.windowW = minWindowW
        }
        if (this.ui.windowH < minWindowH) {
          this.ui.windowH = minWindowH
        }
        if (this.ui.windowW > maxWindowW) {
          this.ui.windowW = maxWindowW
        }
        if (this.ui.windowH > maxWindowH) {
          this.ui.windowH = maxWindowH
        }
        this.windowCC?.update(this.ui)
      }
    }
    this.onResizeGestureEnd = () => {
      if (this.ui.isExpand) {
        this.ui.lastWindowW = this.ui.windowW
        this.ui.lastWindowH = this.ui.windowH
      }
    }
    this.onEntryClick = () => {
      uiContext.animateTo({ duration: 200 }, () => {
        this.ui.isExpand = !this.ui.isExpand
        if (this.ui.isExpand) {
          this.ui.windowX = this.ui.lastWindowX
          this.ui.windowY = this.ui.lastWindowY
          this.ui.windowW = this.ui.lastWindowW
          this.ui.windowH = this.ui.lastWindowH
        } else {
          this.ui.ballX = this.ui.lastBallX
          this.ui.ballY = this.ui.lastBallY
        }
        this.windowCC?.update(this.ui)
      })
    }
    overlayNode.addComponentContent(this.windowCC, 0)
  }

  public close(uiContext: UIContext) {
    const overlayNode = uiContext.getOverlayManager()
    if (this.windowCC) {
      overlayNode.removeComponentContent(this.windowCC)
    }
  }
}

export default new SophonWindow;