import { default as SophonWindow } from '../window/SophonWindow';

/** 圆形的按钮 symbol */
export class ModifierCircleSymbol implements AttributeModifier<SymbolGlyphModifier> {
  applyNormalAttribute(instance: SymbolGlyphModifier): void {
    instance.fontSize(17)
      .width(30)
      .height(30)
      .alignSelf(ItemAlign.Center)
      .borderRadius(999)
      .padding(6)
      .fontWeight(600)
      .fontColor(['#3d5afe'])
      .foregroundColor('#9e9e9e')
      .backgroundColor('#F0F8FF')
  }
}

/** 顶部toolbar */
@Builder
export function TitleBar(showNavBack: boolean = true, title: string | undefined) {
  Row() {
    SymbolGlyph($r('sys.symbol.arrow_left'))
      .attributeModifier(new ModifierCircleSymbol())
      .visibility((SophonWindow.ui.isExpand && showNavBack) ? Visibility.Visible : Visibility.None)
      .onClick(() => {
        SophonWindow.pageStack.pop()
      })
    Text(title)
      .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)
      .fontWeight(500)
      .fontSize(15)
      .layoutWeight(1)
      .margin({ left: 8, right: 8 })

    Text(SophonWindow.ui.isExpand ? '❎️' : '⚙️')
      .fontSize(20)
      .textAlign(TextAlign.Center)
      .onClick(() => {
        SophonWindow.onEntryClick?.()
      })
  }.width('100%').padding(6)
  .gesture(PanGesture()
    .onActionUpdate((event: GestureEvent) => {
      SophonWindow.onPanGestureUpdate?.(event.offsetX, event.offsetY)
    })
    .onActionEnd((event: GestureEvent) => {
      SophonWindow.onPanGestureEnd?.()
    }))
}

/** 底部的尺寸调整条 */
@Builder
export function BottomResizeBar() {
  Row() {
    Flex()
      .width(55)
      .height(4)
      .borderRadius(99)
      .backgroundColor($r('app.color.orange'))
      .alignSelf(ItemAlign.Center)
      .margin({ bottom: 3 })
  }
  .height(15)
  .width('100%')
  .justifyContent(FlexAlign.Center)
  .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)
  .gesture(PanGesture()
    .onActionUpdate((event: GestureEvent) => {
      SophonWindow.onResizeGestureUpdate?.(event.offsetX, event.offsetY)
    })
    .onActionEnd((event: GestureEvent) => {
      SophonWindow.onResizeGestureEnd?.()
    }))
}