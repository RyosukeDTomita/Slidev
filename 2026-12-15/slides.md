---
theme: default
title: "型から始める入力チェック"
info: 型システムで保証できる範囲を探る
author: sigma (Ryosuke Tomita)
favicon: /favicon.png
colorSchema: light
aspectRatio: 16/9
transition: slide-left
seoMeta:
  # X などで大きい画像付きカードにする。og:image はビルド時に og-image.png から入る。
  twitterCard: summary_large_image
mdc: true
---

# 型から始める入力チェック

<p class="cover-event"><a href="https://yokohama-agile.connpass.com/event/413785/" target="_blank" rel="noopener">横浜アジャイル #7</a> LT</p>


<div class="cover-author">
  <span>sigma (Ryosuke Tomita)</span>
</div>

<figure class="qr cover-qr">
  <PublicImg src="/material.png" alt="発表資料のQRコード" />
  <figcaption>発表資料</figcaption>
</figure>

---
class: roomy roomy-xl
---

## 今日話すこと

- 人間のレビューを減らしたいが、セキュリティは妥協できない
- 入力チェックを例に、<strong class="accent-red">型</strong>で安心して<span class="underline-strong">機械に任せられる範囲を増やす</span>
  - サンプルコードは、Haskellを使う

---
class: roomy code-24
---

## 入力チェックしないのはまずい!

```haskell
getUser :: Connection -> String -> IO [User]
getUser conn uid =
  query_ conn $ fromString $
    "SELECT * FROM users WHERE id = '" ++ uid ++ "'"
```

`uid` に `' OR '1'='1` を渡すと、

```sql
SELECT * FROM users WHERE id = '' OR '1'='1'
```
常に真になり、全件が返る(SQLインジェクション)

---

## バリデーションは、チェック済みであるかわかりにくい

<div class="diagram-full">

```mermaid {scale: 1.15}
%%{init: {'theme': 'base', 'themeVariables': {'primaryColor': '#ffffff', 'primaryBorderColor': '#000000', 'primaryTextColor': '#000000', 'lineColor': '#000000', 'actorBkg': '#ffffff', 'actorBorder': '#000000', 'actorTextColor': '#000000', 'actorLineColor': 'rgba(0, 0, 0, 0.8)', 'signalColor': '#000000', 'signalTextColor': '#000000', 'noteBkgColor': '#fff5ad', 'noteBorderColor': '#aaaa33', 'noteTextColor': '#000000'}, 'sequence': {'mirrorActors': false, 'width': 120, 'height': 50, 'actorMargin': 16, 'boxMargin': 4, 'noteMargin': 4, 'messageMargin': 22}}}%%
sequenceDiagram
    participant U as ユーザ
    participant C as Controller
    participant S as Service
    participant D as Domain
    U->>C: uid :: String
    C->>C: isValidUserId uid
    C->>S: uid :: String
    Note over S,D: 検証済みか?<br/>コードを辿らないと<br/>わからない
    Note over S,D: Serviceで値が<br/>変わったかも?<br/>→ 再検証すべき?
    S->>D: uid :: String
```

</div>

<!--
型が String のままだと、「この String はチェック済みか?」をコンパイラが判定できない。
イミュータブルでない場合にはServiceで値が加工されていないかも気になる -> レビュー負荷が大
-->

---
layout: center
class: text-center
---

# この問題を型で解決する!

型でプログラムの性質を表し、コンパイラに確認してほしい

<!--
-->

---
class: code-19
---

## Parse, don't validate

- パーサー: 構造化されてない入力を受け取り、より構造化された出力を生成する関数のこと
- パースされていることを型によって保証する(イミュータブルが前提)
  - (バリデーションはチェック済みという情報が残らない)

```haskell
module UserId (UserId, parseUserId, unUserId) where -- コンストラクタは非公開

newtype UserId = UserId String

parseUserId :: String -> Either String UserId
parseUserId s
  | s =~ "^[A-Z]{2}[0-9]{4}$" = Right (UserId s)
  | otherwise                 = Left ("invalid user id: " ++ s)

```

<div class="typed-sig">
<pre><code>suspendAccount :: <span class="type-box">UserId</span> -> IO ()</code></pre>
<span class="type-note">← チェック済みなのが型からわかる</span>
</div>

<div class="source-link"><a href="https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/" target="_blank" rel="noopener">出典: https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/</a></div>

<!--
Parse, don't validateは関数型で言われている概念。
Haskellはデフォルトでイミュータブルだが、イミュータブルじゃないと完全には保証できなさそう
境界でバリデーションしつつ、イミュータブルを前提にすれば型に入力チェック済みという情報が残る。
-->

---

## チェックは境界で1回だけになった

<div class="diagram-full">

```mermaid {scale: 1.15}
%%{init: {'theme': 'base', 'themeVariables': {'primaryColor': '#ffffff', 'primaryBorderColor': '#000000', 'primaryTextColor': '#000000', 'lineColor': '#000000', 'actorBkg': '#ffffff', 'actorBorder': '#000000', 'actorTextColor': '#000000', 'actorLineColor': 'rgba(0, 0, 0, 0.8)', 'signalColor': '#000000', 'signalTextColor': '#000000', 'noteBkgColor': '#fff5ad', 'noteBorderColor': '#aaaa33', 'noteTextColor': '#000000'}, 'sequence': {'mirrorActors': false, 'width': 120, 'height': 50, 'actorMargin': 16, 'boxMargin': 4, 'noteMargin': 4, 'messageMargin': 22}}}%%
sequenceDiagram
    participant U as ユーザ
    participant C as Controller
    participant S as Service
    participant D as Domain
    U->>C: uid :: String
    C->>C: parseUserId uid
    C->>S: uid :: UserId
    Note over S,D: UserId なので<br/>検証済みと<br/>型でわかる
    S->>D: uid :: UserId
```

</div>

<MermaidHighlight text="UserId" />

レビュー範囲が少なくなってハッピー😄

---
layout: center
class: text-center
---

次にやりたくなるのは

# パーサーが正しいことをどう保証する?

---

## Haskellの関数は型から型への写像である

<div class="set-map">
<svg viewBox="0 0 860 400" width="731" height="340" role="img" aria-label="0〜100 の集合を 10 倍して 0〜1000 の集合へ写す図">
  <defs>
    <marker id="set-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto-start-reverse">
      <path d="M 0 0 L 10 5 L 0 10 z" style="fill: #000" />
    </marker>
  </defs>
  <text x="190" y="30" class="set-label">Score (0〜100)</text>
  <text x="670" y="30" class="set-label">Scaled (0〜1000)</text>
  <ellipse cx="190" cy="215" rx="140" ry="165" class="set-circle" />
  <ellipse cx="670" cy="215" rx="160" ry="165" class="set-circle" />
  <text x="190" y="123" class="set-elem">0</text>
  <text x="190" y="173" class="set-elem">⋮</text>
  <text x="190" y="223" class="set-elem">50</text>
  <text x="190" y="273" class="set-elem">⋮</text>
  <text x="190" y="323" class="set-elem">100</text>
  <text x="670" y="123" class="set-elem">0</text>
  <text x="670" y="173" class="set-elem">⋮</text>
  <text x="670" y="223" class="set-elem">500</text>
  <text x="670" y="273" class="set-elem">⋮</text>
  <text x="670" y="323" class="set-elem">1000</text>
  <line x1="230" y1="115" x2="625" y2="115" class="set-arrow" />
  <line x1="240" y1="215" x2="615" y2="215" class="set-arrow" />
  <line x1="245" y1="315" x2="610" y2="315" class="set-arrow" />
  <text x="430" y="200" class="set-op">× 10</text>
</svg>
</div>

<p class="set-map-note">写像であるためには、範囲内すべての入力において正しく振る舞う必要がある</p>

<div class="source-link"><a href="https://qiita.com/sigma_devsecops/items/bffb63600a1d5508e1ea" target="_blank" rel="noopener">(厳密にはボトムがある): https://qiita.com/sigma_devsecops/items/bffb63600a1d5508e1ea</a></div>

<!--
Haskellは純粋関数で、数学でいう写像に対応する。
写像と言うからには関数はすべての入力に対して正しく振る舞う必要がある。
-->

---
class: roomy code-20
---

## 型だけでは、値の関係はわからない

```haskell
newtype Score  = Score Int -- 0 .. 100
newtype Scaled = Scaled Int -- 0 .. 1000

scale :: Score -> Scaled
scale (Score n) = Scaled (n * 100)  -- 10と100を間違えたが型検査は通る
```

- 型が保証するのは、`Score` を受け取って `Scaled` を返すということだけ
- 全ての入力で正しく振る舞うか(写像として正しいか)は、型だけではわからない

<!--
型だけでは、写像として正しいかを表現できない。
-->

---
class: code-18
---

## じゃあ、テストを書こう

```haskell
spec :: Spec
spec = describe "scale" $ do
  it "下限" $ unScaled (scale (score 0))   `shouldBe` 0
  it "上限" $ unScaled (scale (score 100)) `shouldBe` 1000  -- 3000 で落ちる
```

**単調**な関数なら、**境界値テスト**で十分なことが多い

<div class="wiggly">
<svg viewBox="0 0 440 210" width="440" height="210" role="img" aria-label="途中で飛んだり跳ねたりする非連続なグラフのイメージ">
  <defs>
    <marker id="axis-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">
      <path d="M 0 0 L 10 5 L 0 10 z" style="fill: #000" />
    </marker>
  </defs>
  <line x1="30" y1="185" x2="425" y2="185" class="axis" />
  <line x1="30" y1="185" x2="30" y2="10" class="axis" />
  <path d="M 40 150 C 60 120, 75 165, 95 130 S 120 70, 135 95" class="curve" />
  <path d="M 135 40 C 150 55, 160 20, 180 60 S 200 150, 215 120" class="curve" />
  <path d="M 215 170 L 235 160 C 250 150, 255 30, 270 35 C 280 38, 285 160, 300 140" class="curve" />
  <path d="M 300 75 C 320 60, 330 110, 350 90 S 380 30, 410 60" class="curve" />
  <circle cx="135" cy="95" r="5" class="dot-open" />
  <circle cx="135" cy="40" r="5" class="dot-closed" />
  <circle cx="215" cy="120" r="5" class="dot-open" />
  <circle cx="215" cy="170" r="5" class="dot-closed" />
  <circle cx="300" cy="140" r="5" class="dot-open" />
  <circle cx="300" cy="75" r="5" class="dot-closed" />
</svg>
<div class="wiggly-msg">境界がわからない時は?</div>
</div>

<!--
単調な関数なら端を押さえればよいが、境界がどこかわからないときはどうする?
-->

---
class: roomy code-19
---

## 非連続だと「境界」がわからない例: 正規表現の穴

<pre class="code-manual"><code><span class="t-fn">parseUserId</span> s
  <span class="t-op">|</span> s <span class="t-op">=~</span> <span class="err-box"><span class="t-str">"[A-Z]{2}[0-9]{4}"</span></span> <span class="t-op">=</span> <span class="t-con">Right</span> (<span class="t-con">UserId</span> s)  <span class="t-cm">-- ^ と $ を書き忘れた!</span>
  <span class="t-op">|</span> otherwise               <span class="t-op">=</span> <span class="t-con">Left</span> (<span class="t-str">"invalid user id: "</span> <span class="t-op">++</span> s)</code></pre>

<div class="mismatch-table">

| 入力 | 期待 | 結果 |
| --- | --- | --- |
| `"AB1234"` | OK | OK  |
| `"A1234"` | NG | NG  |
| `"ab1234"` | NG | NG  |
| `"AB1234' OR '1'='1"` | NG | **OK** 💥 |

</div>

文字列の集合には「端」がないので、境界値テストが効かない

---
class: code-16
---

## (Property Based Testing: ランダムな値で大量にテスト)

```haskell
import Test.QuickCheck

-- | isUserIdFmt: 先頭2文字が英大文字、残り4文字が数字か判定
prop_userIdFmt :: Property
prop_userIdFmt = forAllShrink genCandidate shrink $ \s ->
  case parseUserId s of
    Right uid -> isUserIdFmt (unUserId uid) === True
    Left _    -> property True

-- 正しい断片とゴミを混ぜた文字列を生成する
genCandidate :: Gen String
genCandidate = concat <$> listOf (elements ["AB", "12", "34", "x", "'", " "])
```

```text
ghci> quickCheck prop_userIdFmt
*** Failed! Falsified (after 9 tests and 7 shrinks):
"AA1111a"
False /= True
```

- 具体例ではなく**性質**を書く → 入力は QuickCheck が考えてくれる

<!--
さっと飛ばす。
性質をテストに書いて、ランダムな値で大量にテストする手法があるらしい。
失敗したら最小の反例まで縮めてくれる(shrinkという機能もあるらしい)
-->

---
class: roomy roomy-xl
---

## 型で`uid`に求められる性質を表現できないか?

<div class="flow">
  <div class="flow-box">HaskellのString型は値に対する性質(文字数・書式)を表現できない</div>
  <svg class="flow-arrow" viewBox="0 0 60 44" aria-hidden="true"><polygon points="18,0 42,0 42,20 58,20 30,44 2,20 18,20" /></svg>
  <div class="flow-box">実行時チェックで落とすしかない → コンパイラで検証できない</div>
  <svg class="flow-arrow" viewBox="0 0 60 44" aria-hidden="true"><polygon points="18,0 42,0 42,20 58,20 30,44 2,20 18,20" /></svg>
  <div class="flow-box flow-goal">篩型(Refinement Type)を導入して解決する</div>
</div>

---
class: code-16
---

## 篩型で文字数チェックを型に寄せる

<div class="refine">
<div>

- 既存の型に述語(論理式)を付ける
- `{v: 型名 | 満たすべき条件}`

例: 6文字の`String`の型`UserIdStr`

```haskell
{-@ type UserIdStr = {v:String | len v == 6} @-}

{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | length s == 6 && s =~ "^[A-Z]{2}[0-9]{4}$" = Right s
  | otherwise = Left ("invalid: " ++ s)
```

</div>
<svg viewBox="0 0 360 400" width="300" height="333" role="img" aria-label="String 全体の集合の中に、6文字の文字列だけの部分集合がある図。小文字始まりの ab1234 も6文字なので部分集合に入り、書式は実装で弾くと吹き出しで示す">
  <ellipse cx="180" cy="205" rx="172" ry="192" class="rf-outer" />
  <text x="180" y="58" class="rf-label">String</text>
  <text x="180" y="98" class="rf-elem">"AB123"</text>
  <text x="180" y="132" class="rf-elem">"hello"</text>
  <ellipse cx="180" cy="262" rx="130" ry="95" class="rf-inner" />
  <text x="180" y="218" class="rf-label rf-accent">len v == 6</text>
  <text x="180" y="258" class="rf-elem">"AB1234"</text>
  <text x="180" y="295" class="rf-elem rf-ng">✗ "ab1234"</text>
  <path d="M 104 320 H 168 L 180 306 L 192 320 H 256 V 362 H 104 Z" class="rf-bubble" />
  <text x="180" y="350" class="rf-elem rf-bubble-text">実装で弾く</text>
</svg>
</div>

<!--
文字数のチェックを実行時ではなく型(コンパイル時)に寄せられる。
文字の性質(英大文字・数字)は一旦正規表現で担保する。
=~ の結果はソルバーにはわからないので、length s == 6 を書き忘れるとコンパイルエラーになる。
-->

---
class: code-16
---

## 他の性質も篩型に寄せる

<div class="refine">
<div>

```haskell
{-@ reflect isUserIdFmt @-}
isUserIdFmt :: String -> Bool
isUserIdFmt [a, b, c, d, e, f] =
  isUpperC a && isUpperC b && isDigitC c
    && isDigitC d && isDigitC e && isDigitC f
isUserIdFmt _ = False
```

```haskell
{-@ type UserIdStr = {v:String | isUserIdFmt v} @-}
{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | isUserIdFmt s = Right s
  | otherwise     = Left ("invalid: " ++ s)
```
- 文字数6文字
- 先頭2文字が英大文字で残り4文字が数字の文字列

ことを型で保証!

</div>
<svg viewBox="0 0 360 440" width="300" height="367" role="img" aria-label="String の中に6文字の集合があり、その中に書式を満たす集合がある図。小文字始まりの ab1234 は6文字だが書式の集合から外れる">
  <ellipse cx="180" cy="225" rx="172" ry="210" class="rf-outer" />
  <text x="180" y="55" class="rf-label">String</text>
  <text x="180" y="94" class="rf-elem">"AB123"</text>
  <text x="180" y="127" class="rf-elem">"hello"</text>
  <ellipse cx="180" cy="270" rx="145" ry="135" class="rf-mid" />
  <text x="180" y="178" class="rf-label">len v == 6</text>
  <ellipse cx="180" cy="262" rx="120" ry="62" class="rf-inner" />
  <text x="180" y="255" class="rf-label rf-accent">isUserIdFmt v</text>
  <text x="180" y="295" class="rf-elem">"AB1234"</text>
  <text x="180" y="375" class="rf-elem rf-ng">✗ "ab1234"</text>
</svg>
</div>

<!--
小文字始まりの "ab1234" は6文字なので len v == 6 は満たすが、isUserIdFmt v を満たさないので UserIdStr から外れる。
値を入れて検査する例は sample/liquid/UserIdFormatValues.hs (ok は通り、ng の行だけ落ちる)。
-->


---
class: code-19
---

## 篩型で書いた性質はSMTソルバーで検証できる

```haskell
{-@ type UserIdStr = {v:String | isUserIdFmt v} @-}
{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | isUserIdFmt s = Right s
  | otherwise     = Left ("invalid: " ++ s)
```

```text
$ ghc -fno-code liquid/UserIdFormat.hs
[1 of 1] Compiling UserIdFormat     ( liquid/UserIdFormat.hs, nothing )

**** LIQUID: SAFE (4 constraints checked) ****
```
<br>

### テストと異なり、関数が全入力に対して成り立つことを証明できる!

-> AIにお任せできる範囲が増える

<!--
実行結果は sample/liquid/UserIdFormat.hs を nix develop .#liquid のシェルで検査したもの。
-fno-code は実行ファイルを作らずに検査だけを行うオプション。

篩型で書いた性質はSMTソルバーで検証できる。
-->

---
class: code-18
---

## 制約: ソルバーが分かる書き方をする必要がある

**✗ `isUserIdFmt`を正規表現で定義すると証明できない**

```haskell
{-@ reflect isUserIdFmt @-}
isUserIdFmt :: String -> Bool
isUserIdFmt s = s =~ "^[A-Z]{2}[0-9]{4}$" -- 通らない
```

- ライブラリの関数(`=~`)は、ソルバーにとって中身のわからない関数
- パターンマッチ・比較・`&&`など、論理式に翻訳できる書き方を強制される
  - (関数型に多少慣れていないと読みにくいかも)

**✗`UserIdStr`の値はパーサーを通して得る必要がある**

```haskell
{-@ ng :: UserIdStr @-}
ng = "AB1234" -- 通らない
```

```haskell
{-@ ok :: Either String UserIdStr @-}
ok = parseUserId "AB1234" -- パーサー経由なら通る
```

<!--
クセがあるよということだけ話して終わる。
-->

---
class: roomy
---

## まとめ

型で検証できるプログラムの性質

<div class="summary">
<table class="summary-table">
  <thead>
    <tr><th>型で検証できる性質</th><th>バリデーション</th><th>パーサー</th><th>篩型</th></tr>
  </thead>
  <tbody>
    <tr><td>バリデーション済みか</td><td></td><td class="ok">○</td><td class="ok">○</td></tr>
    <tr><td>6文字か</td><td></td><td></td><td class="ok">○</td></tr>
    <tr><td>英大文字2文字+数字4文字か</td><td></td><td></td><td class="ok">○</td></tr>
  </tbody>
</table>
<div class="summary-arrow">⟶</div>
<div class="summary-next">
  <div class="summary-next-title">依存型(Lean等)</div>
</div>
</div>

- 型で表現できることが増えるとコンパイラで検証できることが増える!
- 人間は仕様と型で書いた性質が正しいかをチェックする

---
layout: center
class: xmas
---

<div class="xmas-garland" aria-hidden="true"></div>
<div class="xmas-snow" aria-hidden="true">
  <span style="left:4%;top:14%">❄</span><span style="left:15%;top:78%">❅</span><span style="left:30%;top:8%">❆</span>
  <span style="left:52%;top:88%">❄</span><span style="left:70%;top:10%">❅</span><span style="left:88%;top:20%">❆</span>
  <span style="left:94%;top:70%">❄</span><span style="left:7%;top:50%">❆</span>
</div>

<p class="xmas-title">🎄 Merry Christmas & Happy Haskell! 🎄</p>

## (抱負) 来年もHaskellを中心に計算理論と数学をやっていく

<div class="profile">
  <div class="profile-id">
    <a href="https://github.com/RyosukeDTomita" target="_blank" rel="noopener" title="GitHub: RyosukeDTomita">
      <PublicImg class="profile-icon" src="/icon.png" alt="sigma の GitHub" />
    </a>
    <p class="profile-name">sigma (Ryosuke Tomita)</p>
  </div>
  <div class="qr-list">
    <figure class="qr">
      <PublicImg src="/nri-adcal-qr.png" alt="NRIのアドベントカレンダーのQRコード" />
      <figcaption>NRIのアドカレ</figcaption>
    </figure>
    <figure class="qr">
      <PublicImg src="/restart-haskell-adcal-qr.png" alt="リスタートHaskellアドベントカレンダーのQRコード" />
      <figcaption>リスタートHaskell<br>アドカレ</figcaption>
    </figure>
  </div>
</div>

