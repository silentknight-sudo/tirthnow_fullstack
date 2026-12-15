import type { Config } from 'tailwindcss';

/** Brand tokens from ADR-0018 (same as the website and app). */
const config: Config = {
  content: ['./app/**/*.{ts,tsx}', './components/**/*.{ts,tsx}', './lib/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        navy: { DEFAULT: '#1C3C6B', 600: '#27508A', 900: '#0C1A30' },
        saffron: { DEFAULT: '#E07A2E', deep: '#C9692A', soft: '#E9A15F' },
        paper: { DEFAULT: '#FBF6EC', 2: '#F2EADA' },
        cream: '#FBF6EC',
        gold: { DEFAULT: '#D9A441', soft: '#F3DFB0' },
        ink: '#14233D',
        muted: '#5E6B80',
        line: 'rgba(28, 60, 107, 0.14)',
        sos: '#B3261E',
        ok: '#3F7A3F',
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'Segoe UI', 'sans-serif'],
        display: ['"Cormorant Garamond"', 'Georgia', 'serif'],
      },
      boxShadow: {
        card: '0 1px 2px rgba(28, 60, 107, 0.04), 0 8px 24px rgba(28, 60, 107, 0.06)',
        lift: '0 12px 32px rgba(28, 60, 107, 0.14)',
      },
    },
  },
  plugins: [],
};

export default config;
