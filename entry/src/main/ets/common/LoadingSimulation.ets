// 只在异常流程测试中显式开启，重试始终放行。
export function simulateLoadFailure(retry: boolean): boolean {
  return !retry && AppStorage.get<boolean>('simulateLoadFailure') === true;
}
