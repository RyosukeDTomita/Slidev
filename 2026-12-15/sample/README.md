# sample

スライド `../slides.md` に出てくるコードのサンプル

---

## 環境構築

```sh
nix develop          # ghc + regex-tdfa + sqlite-simple + hspec + QuickCheck
nix develop .#liquid # Liquid Haskell + z3 (nixos-unstable)
nix fmt              # nixfmt + ormolu
```

`direnv allow` すると default のシェルに自動で入る。

---

## 実行方法

### 通常のサンプル

```sh
cd sample
nix develop   # direnv を使っている場合は不要

runghc sql-injection.hs        # SQLインジェクションで全件が返る
runghc parse-dont-validate.hs  # UserId.hs を使い、境界で1回だけパースする
runghc scale-spec.hs           # Scale.hs のテスト。上限が 3000 で落ちる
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
ghc -fno-code liquid/UserIdFormat.hs              # LIQUID: SAFE   (書式を篩型で表現)
ghc -fno-code liquid/UserIdFormatRegexReflect.hs  # LIQUID: UNSAFE (isUserIdFmt を正規表現で定義すると正しい値でも落ちる)
ghc -fno-code liquid/UserIdFormatLiteral.hs       # LIQUID: UNSAFE (文字列リテラルの ng の行だけ落ちる。文字のリストの ok と文字数だけの篩型は通る)

# 補足: スライド未掲載
ghc -fno-code liquid/UserIdLiquid.hs              # LIQUID: UNSAFE (長さの篩型で、^ と $ を書き忘れた正規表現)
ghc -fno-code liquid/UserIdLiquidFixed.hs         # LIQUID: SAFE   (上の修正版)
ghc -fno-code liquid/UserIdFormatValues.hs        # LIQUID: UNSAFE (書式の篩型に値を入れる。ok は通り、ng の行だけ落ちる)
ghc -fno-code liquid/UserIdFormatRegexHole.hs     # LIQUID: UNSAFE (書式の篩型で、^ と $ を書き忘れた正規表現)
ghc -fno-code liquid/UserIdFormatBad.hs           # LIQUID: UNSAFE (正規表現は正しいが =~ の中身をソルバーは知らない)
```

