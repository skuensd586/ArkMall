import { router, UIContext } from '@kit.ArkUI';

export function openPage(context: UIContext, options: router.RouterOptions): void {
  context.getRouter().pushUrl(options, router.RouterMode.Single, (error) => {
    if (error) {
      console.error(`Failed to open ${options.url}: ${error.message}`);
    }
  });
}
