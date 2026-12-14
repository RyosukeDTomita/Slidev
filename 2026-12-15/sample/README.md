# sample

スライド `../slides.md` に出てくるコードのサンプル

---

## 環境構築

開発シェルは 2 つある。

- default: ghc + regex-tdfa + hspec + QuickCheck (nixos-unstable)
- liquid: Liquid Haskell + z3 (nixos-unstable)

```sh
nix develop
nix develop .#liquid
```

フォーマットは `nix fmt` (nixfmt + ormolu) で行う。

`direnv allow` すると default のシェルに自動で入る。

GHC は Liquid Haskell に合わせて、どちらのシェルも nixos-unstable の `haskellPackages` (GHC 9.12.4) を使う。

---

## 実行方法

以下のコマンドはすべて `sample/` で実行する。

### 通常のサンプル

default のシェルに入る (direnv を使っている場合は不要)。

```sh
nix develop
```

シェルに入らずに 1 回だけ実行する場合は `nix develop -c runghc validate.hs` のように書く。

#### validate.hs

バリデーション版。`String` のままなので、検証を通さずに呼べてしまう。

```sh
runghc validate.hs
```

#### parse-dont-validate/

`UserId.hs` (パーサー) を `Main.hs` (使う側) から使い、境界で 1 回だけパースする。
モジュールを同じディレクトリから読み込むため、ディレクトリに移動して実行する。

```sh
(cd parse-dont-validate && runghc Main.hs)
```

#### parse-spec/

`^` と `$` を書き忘れた `UserId.hs` に対する hspec のテスト。
質の悪い 3 ケースは通り、部分一致で通ってしまう最後の 1 ケースだけ落ちる。

```sh
(cd parse-spec && runghc Spec.hs)
```

#### parse-quickcheck/

`^` と `$` を書き忘れた `UserId.hs` に対する QuickCheck のテスト。
「パースに成功したなら書式を満たす」という性質を、ランダムに作った入力で確かめる。
反例が見つかり、最小まで縮められる。反例は実行ごとに変わる。

```sh
(cd parse-quickcheck && runghc Prop.hs)
```

### Liquid Haskell

liquid のシェルに入る。

```sh
nix develop .#liquid
```

Liquid Haskell は GHC プラグインとして動く。
`UserId.hs` (パーサー) に篩型を書いて検査し、`Main.hs` (使う側) からパーサーを呼ぶ。
`runghc Main.hs` で `UserId.hs` を読み込む時点で検査され、SAFE ならそのまま実行される。
UNSAFE ならコンパイルエラーになり、実行されない。

篩型の型エイリアス `{-@ type UserIdStr = ... @-}` は他のモジュールから参照できないので、検査の対象はパーサーだけになる。

#### parse-liquid-length/

スライド「篩型で文字数チェックを型に寄せる」のコード。
ユーザIDが6文字であることを篩型で表し、文字の性質 (英大文字・数字) は正規表現で弾く。
検査は SAFE になる。

```sh
(cd parse-liquid-length && runghc Main.hs)
```

#### parse-liquid-length-bad/

スライド「篩型で文字数チェックを型に寄せる」の「6文字でない入力を通すパーサーを実装するとコンパイルエラー」の例。
`length s >= 6` で6文字より長い入力も `Right` にしてしまうので、検査は UNSAFE になる。

```sh
(cd parse-liquid-length-bad && runghc Main.hs)
```

#### parse-liquid-format/

スライド「ユーザIDの仕様を完全に反映した篩型」のコード。
英大文字2つ+数字4つを `isUserIdFmt` で表し、篩型にする。
検査は SAFE になる。

```sh
(cd parse-liquid-format && runghc Main.hs)
```

#### parse-liquid-format-regex/

スライド「制約: ソルバーが分かる書き方をする必要がある」の例。
`parse-liquid-format/` のパーサーを正規表現で書き換えた版。
正規表現は正しいが、ソルバーは `=~` の中身を知らないので、検査は UNSAFE になる。

```sh
(cd parse-liquid-format-regex && runghc Main.hs)
```
