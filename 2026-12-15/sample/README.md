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

ghc -fno-code liquid/UserIdLiquid.hs       # LIQUID: UNSAFE (補足: 長さだけの篩型。スライド未掲載)
ghc -fno-code liquid/UserIdLiquidFixed.hs  # LIQUID: SAFE (補足: 上の修正版。スライド未掲載)
ghc -fno-code liquid/UserIdFormat.hs       # LIQUID: SAFE (書式を篩型で表現)
ghc -fno-code liquid/UserIdFormatBad.hs    # LIQUID: UNSAFE (長さしか確かめていない)
```

