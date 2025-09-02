@ObservedV2
export class SophonWindowParam {
  /** translateX, 以屏幕中心为0, 单位vp */
  ballX: number
  /** translateY，以屏幕中心为0, 单位vp */
  ballY: number
  lastBallX: number = 0
  lastBallY: number = 0
  windowX: number = 0
  windowY: number = 0
  lastWindowX: number = 0
  lastWindowY: number = 0
  windowW: number
  windowH: number
  lastWindowW: number = 0
  lastWindowH: number = 0
  @Trace isExpand: boolean = false

  /** x: 默认在屏幕正中间， y: 默认在屏幕正中间 */
  constructor(x: number, y: number, width: number, height: number, isExpand: boolean) {
    this.ballX = x
    this.ballY = y
    this.lastBallX = x
    this.lastBallY = y
    this.windowW = width
    this.windowH = height
    this.isExpand = isExpand
  }
}