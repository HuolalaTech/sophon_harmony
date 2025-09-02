import { fileUri, fileIo as fs } from '@kit.CoreFileKit';
import hilog from '@ohos.hilog';
import { filePreview } from '@kit.PreviewKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { Mime } from '@nutpi/mime-types';
import { drawing } from '@kit.ArkGraphics2D';
import { BottomResizeBar, TitleBar } from '../style/Styles';
import { default as SophonWindow } from '../window/SophonWindow';
import { JsonUtil } from '../util/JsonUtil';

@Entry
@Component
export struct SandboxFilePage {
  @State fileGroups: FileGroup[] = []

  aboutToAppear() {
    const filesDir = this.recursiveListDir("/data/storage/el2/base")
    hilog.info(0x00000, 'filesDir',
      JsonUtil.stringify(filesDir?.path) + " -> " + JsonUtil.stringify(filesDir?.child?.map((item) => item.name)))
    if (filesDir) {
      this.fileGroups.push(new FileGroup('Files', filesDir))
    }

    const distributedFilesDir = this.recursiveListDir(getContext().distributedFilesDir)
    hilog.info(0x00000, 'distributedFilesDir', JsonUtil.stringify(distributedFilesDir?.path) + " -> " +
    JsonUtil.stringify(distributedFilesDir?.child?.map((item) => item.name)))
    if (distributedFilesDir) {
      this.fileGroups.push(new FileGroup('DistributedFiles', distributedFilesDir))
    }

    const cloudFileDir = this.recursiveListDir(getContext().cloudFileDir)
    hilog.info(0x00000, 'cloudFileDir',
      JsonUtil.stringify(cloudFileDir?.path) + " -> " +
      JsonUtil.stringify(cloudFileDir?.child?.map((item) => item.name)))
    if (cloudFileDir) {
      this.fileGroups.push(new FileGroup('CloudFile', cloudFileDir))
    }

    const bundleCodeDir = this.recursiveListDir(getContext().bundleCodeDir)
    hilog.info(0x00000, 'cloudFileDir',
      JsonUtil.stringify(cloudFileDir?.path) + " -> " +
      JsonUtil.stringify(cloudFileDir?.child?.map((item) => item.name)))
    if (bundleCodeDir) {
      this.fileGroups.push(new FileGroup('bundleCode', bundleCodeDir))
    }
  }

  recursiveListDir(filePath: string, parentNode?: FileNode): FileNode | undefined {
    try {
      if (!fs.accessSync(filePath, fs.AccessModeType.READ_WRITE)) {
        return undefined
      }
      const stat = fs.statSync(filePath);
      const currentNode = new FileNode()
      currentNode.name = filePath.split('/').pop();
      currentNode.path = filePath;
      currentNode.stat = stat;
      currentNode.parent = parentNode;
      currentNode.child = [];

      if (stat.isDirectory()) {
        const files = fs.listFileSync(filePath);
        files.forEach((file) => {
          const childNode = this.recursiveListDir(currentNode?.path + '/' + file, currentNode)
          if (childNode) {
            currentNode?.child?.push(childNode);
          }
        });
      }
      return currentNode;
    } catch (e) {
      hilog.info(0x00000, 'recursiveListDir', e.message);
      return undefined
    }
  }

  build() {
    NavDestination() {
      TitleBar(true, "沙盒文件")
      Column() {
        List({ space: 4 }) {
          ForEach(this.fileGroups, (group1: FileGroup, index1) => {
            ListItemGroup({ header: this.FileGroupHeader(group1.title) }) {
              this.renderFileNode(group1.node!, 0)
            }.borderRadius(8)
            .padding(6)
            .backgroundColor($r('app.color.white'))
          }, (group2: FileGroup, index2) => group2.title)
        }.sticky(StickyStyle.Header)
      }.margin({ left: 6, right: 6 })
      .layoutWeight(1)
      .visibility(SophonWindow.ui.isExpand ? Visibility.Visible : Visibility.None)

      BottomResizeBar()
    }.hideTitleBar(true)
    .backgroundColor($r('app.color.page_bg'))
    .borderRadius(SophonWindow.ui.isExpand ? 8 : 999)
  }

  @Builder
  // 递归渲染 FileNode
  renderFileNode(node: FileNode, level: number) {
    ListItem() {
      Column() {
        Row() {
          Flex() {

          }.width(level == 0 ? 0 : 20) // 根据层级设置缩进
          .height(22)
          .margin({
            left: level * 10, right: 4
          })
          .drawModifier(new DrawLineModifier())

          Text(node.stat?.isDirectory() ? '📂' : '🗃️').fontSize(15)
          Text(level == 0 ? node.path : node.path?.split('/').pop())
            .fontSize(12)
            .padding(4)
            .layoutWeight(1)
            .fontWeight(500)
            .fontColor($r('app.color.black60'))
            .margin({ right: 4 })
          if (!node.stat?.isDirectory() && node.stat?.size) {
            Text(Math.round(node.stat?.size / 1024) + 'KB')
              .fontSize(12)
              .fontWeight(500)
              .fontColor($r('app.color.black60'))
          }
        }
        .onClick(() => {
          const uri = fileUri.getUriFromPath(node.path)
          filePreview.canPreview(getContext(), uri).then((result) => { // 文件存在且符合类型时，此处返回true
            console.info(`Succeeded in obtaining the result of whether it can be previewed. result = ${result}`);
            let uiContext = getContext(this);
            let displayInfo: filePreview.DisplayInfo = {
              x: 100,
              y: 100,
              width: 800,
              height: 800
            };
            let fileInfo: filePreview.PreviewInfo = {
              title: node.name,
              uri: uri,
              mimeType: Mime.lookup(node.name)
            };
            filePreview.openPreview(uiContext, fileInfo, displayInfo).then(() => {
              console.info('Succeeded in opening preview');
            }).catch((err: BusinessError) => {
              console.error(`Failed to open preview, err.code = ${err.code}, err.message = ${err.message}`);
            });
          }).catch((err: BusinessError) => {
            console.error(`Failed to obtain the result of whether it can be previewed, err.code = ${err.code}, err.message = ${err.message}`);
          })
        })

        if (node.child && node.child.length > 0) {
          ForEach(node.child, (childNode: FileNode) => {
            this.renderFileNode(childNode, level + 1) // 递归渲染子节点，层级加1
          }, (item: FileNode, index) => {
            return item.path
          })
        }
      }.alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .onClick(() => {
      // 点击展开/收起子节点逻辑
    })
  }

  @Builder
  FileGroupHeader(title: string) {
    Text(title)
      .fontSize(14)
      .fontWeight(500)
      .padding({
        left: 8,
        right: 8,
        bottom: 4,
        top: 6
      })
      .width('100%')
      .backgroundColor($r('app.color.white'))
      .borderRadius({ topLeft: 8, topRight: 8 })
  }
}

class DrawLineModifier extends DrawModifier {
  drawContent(drawContext: DrawContext): void {
    const pen = new drawing.Pen();
    pen.setStrokeWidth(3);
    pen.setColor({
      alpha: 110,
      red: 0,
      green: 0,
      blue: 0
    });
    drawContext.canvas.attachPen(pen);
    // for (let i = 45; i <= drawContext.canvas.getWidth(); i += 45) {
    //   drawContext.canvas.drawLine(i + 15, 0, i - 15, drawContext.canvas.getHeight())
    // }
    const marginLeft = vp2px(10)
    const paddingHorizontal = vp2px(0)
    drawContext.canvas.drawLine(marginLeft, 0 + paddingHorizontal, marginLeft,
      drawContext.canvas.getHeight() - paddingHorizontal)
    drawContext.canvas.drawLine(marginLeft, drawContext.canvas.getHeight() / 2, drawContext.canvas.getWidth(),
      drawContext.canvas.getHeight() / 2)
  }
}

class FileNode {
  name?: string
  path?: string
  stat?: fs.Stat
  parent?: FileNode
  child?: FileNode[]
}

class FileGroup {
  title: string = ''
  node?: FileNode

  constructor(title: string, node: FileNode | undefined) {
    this.title = title
    this.node = node
  }
}