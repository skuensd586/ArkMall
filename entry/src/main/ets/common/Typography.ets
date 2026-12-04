import { UIContext } from '@kit.ArkUI';

export const DISPLAY_FONT_FAMILY: string = 'Smiley Sans Oblique';
export const BODY_FONT_FAMILY: string = 'HarmonyOS Sans SC';

let designFontRegistered: boolean = false;

export function registerDesignTypography(uiContext: UIContext): void {
  if (designFontRegistered) {
    return;
  }

  try {
    uiContext.getFont().registerFont({
      familyName: DISPLAY_FONT_FAMILY,
      familySrc: $rawfile('smiley_sans.ttf')
    });
    designFontRegistered = true;
  } catch (error) {
    console.error(`Failed to register ${DISPLAY_FONT_FAMILY}: ${JSON.stringify(error)}`);
  }
}
