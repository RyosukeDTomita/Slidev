/**
 * コードブロックだけ Solarized Dark にする。
 * デッキは colorSchema: light なので、themes.light に solarized-dark を当てる
 * (dark 側も同じにしておき、どちらのモードでも同じ見た目になるようにする)。
 * 背景色は style.css の --slidev-code-background で base03 に揃える。
 * defineShikiSetup は pnpm の厳密な node_modules で解決できないため import しない。
 */
export default function () {
  return {
    themes: {
      dark: 'solarized-dark',
      light: 'solarized-dark',
    },
  }
}
