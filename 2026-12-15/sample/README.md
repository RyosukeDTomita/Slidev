# sample

スライド `../slides.md` に出てくるコードのサンプル

---

## 環境構築

```sh
nix develop          # ghc + regex-tdfa + sqlite-simple + hspec + QuickCheck (nixos-unstable)
nix develop .#liquid # Liquid Haskell + z3 (nixos-unstable)
nix fmt              # nixfmt + ormolu
```

`direnv allow` すると default のシェルに自動で入る。

GHC は Liquid Haskell に合わせて、どちらのシェルも nixos-unstable の `haskellPackages` (GHC 9.12.4) を使う。

GHC は Liquid Haskell に合わせて、どちらのシェルも nixos-unstable の `haskellPackages` (GHC 9.12.4) を使う。

---

## 実行方法

### 通常のサンプル

```sh
cd sample
nix develop   # direnv を使っている場合は不要

runghc sql-injection.hs        # SQLインジェクションで全件が返る
runghc validate.hs             # バリデーション版。String のままなので検証を通さずに呼べてしまう
runghc parse-dont-validate.hs  # UserId.hs を使い、境界で1回だけパースする
runghc parse-spec.hs           # 桁数を {3} と間違えたパーサーのテスト。両方落ちる (スライド未掲載)
runghc scale-spec.hs           # Scale.hs のテスト。上限が 10000 で落ちる (スライド未掲載)
runghc regex-hole.hs           # ^ と $ の書き忘れで不正な入力が通る
runghc quickcheck.hs           # 反例が見つかって最小まで縮められる (反例は実行ごとに変わる)
```

シェルに入らずに 1 回だけ実行する場合は `nix develop -c runghc sql-injection.hs` のように書く。

### Liquid Haskell

Liquid Haskell は GHC プラグインとして動くので、`runghc` ではなく `ghc` でコンパイルすると検査される。
`-fno-code` を付けると、実行ファイルを作らずに検査だけを行う。

```sh
cd sample
nix develop .#liquid

# スライドに載せているもの (スライド順)
ghc -fno-code liquid/UserIdLength.hs              # LIQUID: SAFE   (文字数は篩型、文字の性質は正規表現で担保)
ghc -fno-code liquid/UserIdLengthBad.hs           # LIQUID: UNSAFE (length s >= 6 で6文字でない入力も通すと落ちる)
ghc -fno-code liquid/UserIdFormat.hs              # LIQUID: SAFE   (書式を篩型で表現)
ghc -fno-code liquid/UserIdFormatRegexReflect.hs  # LIQUID: UNSAFE (isUserIdFmt を正規表現で定義すると正しい値でも落ちる)
ghc -fno-code liquid/UserIdFormatLiteral.hs       # LIQUID: UNSAFE (値を直接書いた ng の行だけ落ちる。パーサー経由の ok と文字数だけの篩型は通る)

# 補足: スライド未掲載
ghc -fno-code liquid/UserIdLiquid.hs              # LIQUID: UNSAFE (長さの篩型で、^ と $ を書き忘れた正規表現)
ghc -fno-code liquid/UserIdLiquidFixed.hs         # LIQUID: SAFE   (上の修正版)
ghc -fno-code liquid/UserIdFormatValues.hs        # LIQUID: UNSAFE (書式の篩型に値を入れる。ok は通り、ng の行だけ落ちる)
ghc -fno-code liquid/UserIdFormatRegexHole.hs     # LIQUID: UNSAFE (書式の篩型で、^ と $ を書き忘れた正規表現)
ghc -fno-code liquid/UserIdFormatBad.hs           # LIQUID: UNSAFE (正規表現は正しいが =~ の中身をソルバーは知らない)
```

