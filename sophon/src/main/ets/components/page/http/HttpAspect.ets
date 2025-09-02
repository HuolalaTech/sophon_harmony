import { util } from '@kit.ArkTS';
import { systemDateTime } from '@kit.BasicServicesKit';
import { Axios, AxiosRequestConfig, AxiosResponse, InternalAxiosRequestConfig } from '@ohos/axios';
import { Constant } from '../../Constant';
import { Pair } from '../../util/Pair';

export class HttpAspect {
  private no: number = 0
  private axiosInstances?: Axios[] = []

  start() {
    util.Aspect.addAfter(Axios, 'request', false,
      (instance: Axios, result: Promise<AxiosResponse>, config: AxiosRequestConfig): Promise<AxiosResponse> => {
        this.doAspect(instance)
        return result
      })

    util.Aspect.addAfter(Axios, 'get', false,
      (instance: Axios, result: Promise<AxiosResponse>, url: string, config: AxiosRequestConfig): Promise<AxiosResponse> => {
        this.doAspect(instance)
        return result
      })

    util.Aspect.addAfter(Axios, 'delete', false,
      (instance: Axios, result: Promise<AxiosResponse>, url: string, config: AxiosRequestConfig): Promise<AxiosResponse> => {
        this.doAspect(instance)
        return result
      })

    util.Aspect.addAfter(Axios, 'options', false,
      (instance: Axios, result: Promise<AxiosResponse>, url: string, config: AxiosRequestConfig): Promise<AxiosResponse> => {
        this.doAspect(instance)
        return result
      })

    util.Aspect.addAfter(Axios, 'post', false,
      (instance: Axios, result: Promise<AxiosResponse>, url: string, data: Object, config: AxiosRequestConfig): Promise<AxiosResponse> => {
        this.doAspect(instance)
        return result
      })

    util.Aspect.addAfter(Axios, 'post', false,
      (instance: Axios, result: Promise<AxiosResponse>, url: string, data: Object, config: AxiosRequestConfig): Promise<AxiosResponse> => {
        this.doAspect(instance)
        return result
      })

    util.Aspect.addAfter(Axios, 'put', false,
      (instance: Axios, result: Promise<AxiosResponse>, url: string, data: Object, config: AxiosRequestConfig): Promise<AxiosResponse> => {
        this.doAspect(instance)
        return result
      })

    util.Aspect.addAfter(Axios, 'postForm', false,
      (instance: Axios, result: Promise<AxiosResponse>, url: string, data: Object, config: AxiosRequestConfig): Promise<AxiosResponse> => {
        this.doAspect(instance)
        return result
      })

    util.Aspect.addAfter(Axios, 'putForm', false,
      (instance: Axios, result: Promise<AxiosResponse>, url: string, data: Object, config: AxiosRequestConfig): Promise<AxiosResponse> => {
        this.doAspect(instance)
        return result
      })

    util.Aspect.addAfter(Axios, 'patchForm', false,
      (instance: Axios, result: Promise<AxiosResponse>, url: string, data: Object, config: AxiosRequestConfig): Promise<AxiosResponse> => {
        this.doAspect(instance)
        return result
      })
  }

  doAspect(instance: Axios) {
    const existAx = this.axiosInstances?.find((ax) => {
      return ax === instance
    })
    if (!existAx) {
      this.axiosInstances?.push(instance)
      this.addInterceptors(instance)
    }
  }

  addInterceptors(ax: Axios) {
    ax?.interceptors.request.use((config: InternalAxiosRequestConfig) => {
      console.log(`message, InternalAxiosRequestConfig ${JSON.stringify(config)}`)
      const httpVos = this.getStorageHttpVos()
      const http = new HttpAxiosVo()
      let newId: number = ++this.no;
      http.extra.id = newId
      config.headers.set('Sophon-Id', newId)
      http.extra.uid = newId + ''
      http.extra.reqTime = systemDateTime.getTime()
      http.request = config
      httpVos.push(http)
      return config
    });
    ax?.interceptors.response.use((response: AxiosResponse) => {
      console.log(`message, AxiosResponse ${JSON.stringify(response)}`)
      const httpVos = this.getStorageHttpVos()
      const existHttp = this.findFromEnd(response.config?.headers?.['Sophon-Id'], httpVos)
      if (existHttp) {
        existHttp.first!.response = response
        existHttp.first!.extra.respTime = systemDateTime.getTime()
        httpVos.splice(existHttp.second, 1, existHttp.first!)
      }
      return response;
    })
  }

  getStorageHttpVos() {
    let httpVos = AppStorage.get<HttpVo[]>(Constant.StorageKey.HTTP_RECORDS)
    if (!httpVos) {
      httpVos = []
      AppStorage.setOrCreate<HttpVo[]>(Constant.StorageKey.HTTP_RECORDS, httpVos)
    }
    if (httpVos.length > 300) {
      httpVos.splice(0, 50)
    }
    return httpVos
  }

  setStorageHttpVos(vos: HttpVo[]) {
    AppStorage.setOrCreate<HttpVo[]>(Constant.StorageKey.HTTP_RECORDS, vos)
  }

  findFromEnd(id: string, vos: HttpVo[]): Pair<HttpVo | undefined, number> | undefined {
    for (let index = vos.length - 1; index > 0; index--) {
      if (vos[index].extra.uid == id) {
        return new Pair(vos[index], index)
      }
    }
    return undefined
  }
}

export class HttpAxiosVo {
  request?: AxiosRequestConfig
  response?: AxiosResponse
  extra: HttpExtra = new HttpExtra()
}

export class HttpExtra {
  id: number = 0
  uid: string = ''
  reqTime: number = 0
  respTime: number = 0
}

export type HttpVo = HttpAxiosVo;

export default new HttpAspect