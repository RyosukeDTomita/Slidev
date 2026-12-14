# sample

スライド `../slides.md` に出てくるコードのサンプル

---

## 環境構築

```sh
nix develop
```

---

## サンプル実行方法

### validate.hs

バリデーションの例

```sh
runghc validate.hs
```

### parse-dont-validate/

parse, don't validateの例

```sh
(cd parse-dont-validate && runghc Main.hs)
```

### parse-spec/

`^` と `$` を書き忘れた `UserId.hs` に対する hspec のテスト。

```sh
(cd parse-spec && runghc Spec.hs)
```

### parse-quickcheck/

`^` と `$` を書き忘れた `UserId.hs` に対する QuickCheck のテスト。

```sh
(cd parse-quickcheck && runghc Prop.hs)
```

### parse-liquid-length/

ユーザIDが6文字であることを篩型で表し、文字の性質 (英大文字・数字) は正規表現で弾く。
ソルバーは `=~` の中身を知らないので、6文字であることは `length s == 6` で明示的にチェックする (正規表現に `^` と `$` を付けるだけでは UNSAFE になる)。
検査は SAFE になる。

```sh
(cd parse-liquid-length && runghc Main.hs)
```

### parse-liquid-length-bad/

`parse-spec/` と同じく正規表現の先頭の `^` と末尾の `$` を書き忘れた版。
部分一致で `"AB1234' OR '1'='1"` のような6文字でない入力も `Right` にしてしまうので、検査は UNSAFE になる。

```sh
(cd parse-liquid-length-bad && runghc Main.hs)
```

### parse-liquid-format/

スライド「ユーザIDの仕様を完全に反映した篩型」のコード。
英大文字2つ+数字4つを `isUserIdFmt` で表し、篩型にする。
検査は SAFE になる。

```sh
(cd parse-liquid-format && runghc Main.hs)
```

### parse-liquid-format-regex/

スライド「制約: ソルバーが分かる書き方をする必要がある」の例。
`parse-liquid-format/` のパーサーを正規表現で書き換えた版。
正規表現は正しいが、ソルバーは `=~` の中身を知らないので、検査は UNSAFE になる。

```sh
(cd parse-liquid-format-regex && runghc Main.hs)
```

---

## For Developer

### Format

```shell
nix fmt
```
