import { bundleManager } from '@kit.AbilityKit';
import { deviceInfo } from '@kit.BasicServicesKit';
import { storageStatistics } from '@kit.CoreFileKit';
import { display } from '@kit.ArkUI';
import { default as SophonWindow } from '../window/SophonWindow';
import { BottomResizeBar, TitleBar } from '../style/Styles';

@Component
export struct SummaryInfoPage {
  @State appSummary: SummaryVo[] = []
  @State phoneSummary: SummaryVo[] = []

  async aboutToAppear(): Promise<void> {
    try {
      const bundleInfo =
        await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION)
      this.appSummary.push(new SummaryVo('应用包名', bundleInfo.appInfo.labelResource.bundleName))
      this.appSummary.push(new SummaryVo('模块名称', bundleInfo.appInfo.labelResource.moduleName))
      this.appSummary.push(new SummaryVo('应用版本', bundleInfo.versionName + '(' + bundleInfo.versionCode + ')'))
      this.appSummary.push(new SummaryVo('目标版本', bundleInfo.targetVersion + ''))
      this.appSummary.push(new SummaryVo('最低版本', bundleInfo.minCompatibleVersionCode + ''))
      this.appSummary.push(new SummaryVo('Debug', bundleInfo.appInfo.debug ? "是" : "否"))
      const bundleStat = await storageStatistics.getCurrentBundleStats()
      this.appSummary.push(new SummaryVo('安装包大小', Math.ceil(bundleStat.appSize / 1024 / 1024) + ' MB'))
      this.appSummary.push(new SummaryVo('数据大小', Math.ceil(bundleStat.dataSize / 1024 / 1024) + ' MB'))
      this.appSummary.push(new SummaryVo('缓存大小', Math.ceil(bundleStat.cacheSize / 1024 / 1024) + ' MB'))
    } catch (e) {
      console.error("get bundleInfo failed,error is " + e)
    }

    try {
      this.phoneSummary.push(new SummaryVo('手机型号',
        `${deviceInfo.manufacture} ${deviceInfo.marketName}(${deviceInfo.productModel})`))
      this.phoneSummary.push(new SummaryVo('系统版本', `${deviceInfo.displayVersion}\n${deviceInfo.osFullName}`))
      this.phoneSummary.push(new SummaryVo('ODID', `${deviceInfo.ODID}`))
      let ds = display.getDefaultDisplaySync()
      this.phoneSummary.push(new SummaryVo('屏幕尺寸',
        `${ds.width}x${ds.height}px\n${Math.ceil(this.getUIContext().px2vp(ds.width))}x${Math.ceil(this.getUIContext()
          .px2vp(ds.height))}vp`))
      const totalSize = await storageStatistics.getTotalSize()
      const useSize = totalSize - (await storageStatistics.getFreeSize())
      const use = Math.ceil(useSize / totalSize * 100)
      this.phoneSummary.push(new SummaryVo('存储空间',
        `${Math.ceil(useSize / 1024 / 1024 / 1024)}GB/${Math.ceil(totalSize / 1024 / 1024 / 1024)}GB (已用${use}%)`))
    } catch (e) {
      console.error("get deviceInfo failed,error is " + e)
    }
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar(true, "基本信息")
        Stack({ alignContent: Alignment.Top }) {
          Scroll() {
            Column() {
              List({ space: 14 }) {
                ForEach(this.appSummary, (item: SummaryVo) => {
                  ListItem() {
                    Row() {
                      Text(item.title).fontSize(12).layoutWeight(3).fontWeight(500)
                      Text(item.content)
                        .fontSize(12)
                        .layoutWeight(7)
                        .fontWeight(500)
                        .fontColor($r('app.color.black60'))
                        .textAlign(TextAlign.End)
                        .copyOption(CopyOptions.LocalDevice)
                    }.margin({ left: 5, right: 5 })
                  }
                  .onClick(() => {
                    item.onClick?.()
                  })
                })
              }
              .divider({
                strokeWidth: 0.5,
                color: $r('app.color.black10'),
                startMargin: 4,
                endMargin: 4
              })
              .backgroundColor($r('app.color.white'))
              .borderRadius(8)
              .padding(8)

              List({ space: 14 }) {
                ForEach(this.phoneSummary, (item: SummaryVo) => {
                  ListItem() {
                    Row() {
                      Text(item.title).fontSize(12).layoutWeight(3).fontWeight(500)
                      Text(item.content)
                        .fontSize(13)
                        .layoutWeight(7)
                        .fontWeight(500)
                        .textAlign(TextAlign.End)
                        .fontColor($r('app.color.black60'))
                        .copyOption(CopyOptions.LocalDevice)
                    }.margin({ left: 5, right: 5 })
                    .alignItems(VerticalAlign.Top)
                  }.onClick(() => {
                    item.onClick?.()
                  })
                })
              }
              .divider({
                strokeWidth: 0.5,
                startMargin: 4,
                endMargin: 4,
                color: $r('app.color.black10'),
              })
              .margin({ top: 8 })
              .backgroundColor($r('app.color.white'))
              .borderRadius(8)
              .padding(8)

            }.justifyContent(FlexAlign.Start)
            .margin({ left: 8, right: 8 })
          }.scrollBar(BarState.Off)
        }.layoutWeight(1)
        .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)

        BottomResizeBar()
      }
    }.hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }
}

@Observed
class SummaryVo {
  title: string = ''
  content?: string
  onClick?: () => void

  constructor(title: string, content?: string, onClick?: () => void) {
    this.title = title
    this.content = content
    this.onClick = onClick
  }
}