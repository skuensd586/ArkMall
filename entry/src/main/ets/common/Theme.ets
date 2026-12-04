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
  grip: string;
  dot: string;
  check: string;
  placeholder: string;
  textWarm: string;
  rankNumber: string;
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
  grip: '#E2D3C3',
  dot: '#DCCBBB',
  check: '#D8C7B6',
  placeholder: '#B8A492',
  textWarm: '#6E4A32',
  rankNumber: '#A8805E',
  disabled: '#C7B3A0',
  shadow: '#1A4A2D1A'
};

export const DarkTheme: ThemeColors = {
  pageBackground: '#0B0B0C',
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
  grip: '#3A3A42',
  dot: '#3C3F31',
  check: '#4A4C40',
  placeholder: '#6B6E60',
  textWarm: '#C4C2AE',
  rankNumber: '#7E8066',
  disabled: '#565949',
  shadow: '#66000000'
};

export function resolveTheme(isDarkMode: boolean): ThemeColors {
  return isDarkMode ? DarkTheme : LightTheme;
}
