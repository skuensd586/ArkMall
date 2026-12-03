export interface ThemeColors {
  pageBackground: string;
  surface: string;
  tabBar: string;
  sunken: string;
  tile: string;
  selectedSurface: string;
  ink: string;
  textSecondary: string;
  textBody: string;
  muted: string;
  line: string;
  brand: string;
  brandDeep: string;
  brandSoft: string;
  onBrand: string;
  sand: string;
  edge: string;
  track: string;
  disabled: string;
  shadow: string;
}

export const LightTheme: ThemeColors = {
  pageBackground: '#F7F2EA',
  surface: '#FFFFFF',
  tabBar: '#FFFCF8',
  sunken: '#FBF6F0',
  tile: '#FBF3EA',
  selectedSurface: '#FDF3EA',
  ink: '#2C221C',
  textSecondary: '#4F3F34',
  textBody: '#6E5747',
  muted: '#7A6A5F',
  line: '#E9DFD1',
  brand: '#C85A1E',
  brandDeep: '#A34614',
  brandSoft: '#F7E5D6',
  onBrand: '#FFF7EF',
  sand: '#F2E3D2',
  edge: '#EFD3BC',
  track: '#EFE3D6',
  disabled: '#C7B3A0',
  shadow: '#1A4A2D1A'
};

export const DarkTheme: ThemeColors = {
  pageBackground: '#121212',
  surface: '#17171A',
  tabBar: '#101013',
  sunken: '#1C1C20',
  tile: '#20201C',
  selectedSurface: '#252A19',
  ink: '#F2F0E9',
  textSecondary: '#D9D7C9',
  textBody: '#B7B5A6',
  muted: '#9A9AA2',
  line: '#26262B',
  brand: '#D9FF3D',
  brandDeep: '#D9FF3D',
  brandSoft: '#23271A',
  onBrand: '#0B0B0C',
  sand: '#191A16',
  edge: '#3B422B',
  track: '#2A2A30',
  disabled: '#565949',
  shadow: '#66000000'
};

export function resolveTheme(isDarkMode: boolean): ThemeColors {
  return isDarkMode ? DarkTheme : LightTheme;
}
