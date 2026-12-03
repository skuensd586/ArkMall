export const PROFILE_NICKNAME_KEY: string = 'profileNickname';
export const PROFILE_AVATAR_INDEX_KEY: string = 'profileAvatarIndex';

export const PROFILE_AVATARS: string[] = ['林', '山', '云', '木', '禾', '川'];

export class ProfileManager {
  public static initialize(): void {
    AppStorage.setOrCreate<string>(PROFILE_NICKNAME_KEY, '林小满');
    AppStorage.setOrCreate<number>(PROFILE_AVATAR_INDEX_KEY, 0);
  }

  public static save(nickname: string, avatarIndex: number): void {
    const safeIndex: number = Math.max(0, Math.min(PROFILE_AVATARS.length - 1, avatarIndex));
    AppStorage.set<string>(PROFILE_NICKNAME_KEY, nickname);
    AppStorage.set<number>(PROFILE_AVATAR_INDEX_KEY, safeIndex);
  }

  public static avatarLabel(index: number): string {
    if (index < 0 || index >= PROFILE_AVATARS.length) {
      return PROFILE_AVATARS[0];
    }
    return PROFILE_AVATARS[index];
  }

  public static avatarBackground(index: number, isDarkMode: boolean): string {
    const lightColors: string[] = ['#F7E5D6', '#EDE7DC', '#F3E4D3', '#EFE9DE', '#F6E8DA', '#EAE2D6'];
    const darkColors: string[] = ['#2A2C1C', '#242422', '#2B2919', '#232321', '#2A2A1B', '#26261F'];
    const colors: string[] = isDarkMode ? darkColors : lightColors;
    return colors[ProfileManager.safeAvatarIndex(index)];
  }

  public static avatarForeground(index: number, isDarkMode: boolean): string {
    if (isDarkMode) {
      return index === 0 || index === 2 || index === 4 ? '#D9FF3D' : '#D9D7C9';
    }
    return index === 2 ? '#8A4B1F' : (index === 3 || index === 5 ? '#5A4436' : '#A34614');
  }

  private static safeAvatarIndex(index: number): number {
    return Math.max(0, Math.min(PROFILE_AVATARS.length - 1, index));
  }
}
