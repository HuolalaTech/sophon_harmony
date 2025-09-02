import { McLineChart, Options } from '@mcui/mccharts';
import { hidebug } from '@kit.PerformanceAnalysisKit';
import { BottomResizeBar, TitleBar } from '../style/Styles';
import { default as SophonWindow } from '../window/SophonWindow';

@Component
export struct ProfilePage {
  pageInfos: NavPathStack = new NavPathStack();
  private timeoutId?: number
  @State pssUsages: UsageVo[] = []
  @State cpuUsages: UsageVo[] = []
  @State seriesOption: Options = new Options({
    yAxis: [
      {
        name: '内存(MB)',
      },
      {
        name: 'CPU占用(%)',
        position: 'right',
      }
    ],
  })
  @State fakeLoading: boolean = true

  aboutToAppear(): void {
    this.profiling()
    setTimeout(() => {
      this.fakeLoading = false
    }, 4000)
  }

  private profiling() {
    this.timeoutId = setTimeout(() => {
      const time = new Intl.DateTimeFormat('zh-CN', {
        hour: '2-digit',
        minute: '2-digit',
        second: '2-digit',
        hour12: false
      }).format(new Date())
      const pssVo = new UsageVo()
      pssVo.time = time
      pssVo.value = Math.ceil(Number(hidebug.getPss()) / 1024)
      this.pssUsages.push(pssVo)
      if (this.pssUsages.length > 21) {
        this.pssUsages = this.pssUsages.slice(-20, -1)
      }

      const cpuVo = new UsageVo()
      cpuVo.time = time
      cpuVo.value = Number.parseFloat((hidebug.getCpuUsage() * 100).toFixed(1))
      this.cpuUsages.push(cpuVo)
      if (this.cpuUsages.length > 21) {
        this.cpuUsages = this.cpuUsages.slice(-20, -1)
      }

      this.seriesOption.setVal({
        xAxis: {
          data: this.pssUsages.map((item) => {
            return item.time
          })
        },
        dataZoom: {
          show: true,
          start: this.pssUsages.length - 13 >= 0 ? this.pssUsages.length - 13 : 0,
          end: this.pssUsages.length - 1
        },
        series: [
          {
            name: '总内存(PSS)',
            data: this.pssUsages.map((item) => {
              return item.value
            }),
            smooth: true,
            // areaStyle: {
            //   show: true,
            // }
          },
          {
            name: 'CPU占用',
            data: this.cpuUsages.map((item) => {
              return item.value
            }),
            // smooth: true,
            // areaStyle: {
            //   show: true,
            // }
          }
        ]
      })
      this.profiling()
    }, 3500)
  }

  build() {
    NavDestination() {
      Column() {
        TitleBar(true, '统计')

        RelativeContainer() {
          if (this.fakeLoading) {
            LoadingProgress()
              .width(50)
              .color($r('app.color.orange'))
              .zIndex(10)
              .alignRules({
                center: { anchor: '__container__', align: VerticalAlign.Center },
                middle: { anchor: '__container__', align: HorizontalAlign.Center }
              })
          }
          McLineChart({
            options: this.seriesOption
          })
        }.layoutWeight(1)
        .padding(6)
        .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)

        BottomResizeBar()
      }
    }.hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }

  aboutToDisappear(): void {
    clearTimeout(this.timeoutId)
  }
}

class UsageVo {
  time: string = ''
  value?: number
}