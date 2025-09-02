export class JsonUtil {
  static stringify(value: Object, replacer?: (this: Object, key: string, value: Object) => Object, space?: string | number): string {
    try {
      return JSON.stringify(value, replacer, space);
    } catch (e) {
      return '';
    }
  }

  static parse(text: string, reviver?: (key: string, value: Object) => Object): Object | undefined {
    try {
      return JSON.parse(text, reviver);
    } catch (e) {
      return undefined;
    }
  }
}