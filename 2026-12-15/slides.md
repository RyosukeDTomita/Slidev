---
theme: default
title: "`Parse, don't validate`から始める型プログラミング"
info: 入力チェックを型・テスト・ソルバー・依存型へと段階的に強くしていく話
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

# `Parse, don't validate`から始める入力チェック


<div class="cover-author">
  <PublicImg src="/icon.png" alt="sigma" />
  <span>sigma (Ryosuke Tomita)</span>
</div>


---

<div class="full-image">
  <PublicImg src="/agile-manifesto.png" alt="アジャイルソフトウェア開発宣言" />
  <a class="source" href="https://agilemanifesto.org/iso/ja/manifesto.html" target="_blank" rel="noopener">出典: https://agilemanifesto.org/iso/ja/manifesto.html</a>
</div>

---

## 今日話すこと: AIにお任せしたいが、情報漏洩は怖い

- レビューを減らしたい ≠ セキュリティを妥協してよい
- ユーザから入力される値を機械でどうチェックするか?
  - Haskellという関数型プログラミング言語の視点から探っていく

---

## 入力チェックをしないとどうなるか?

例: `uid` は**社員番号**(部署コード 英字2文字 + 連番 数字4桁、例 `AB1234`)

```haskell
getUser :: Connection -> String -> IO [User]
getUser conn uid =
  query_ conn $ fromString $
    "SELECT * FROM users WHERE id = '" ++ uid ++ "'"
```

`uid` に `' OR '1'='1` を渡すと、クエリはこうなる

```sql
SELECT * FROM users WHERE id = '' OR '1'='1'
```
`id`が空文字 or `'1'='1'`を満たすか?

常に真になり、全件が返る(SQLインジェクション)

---

## 悪い例: 基本型のままバリデーションする

<div class="diagram-full">

```mermaid {scale: 1.05}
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
型が String のままだと、「この String はチェック済みか?」が型からわからない。
だから防御的に全部の関数でチェックすることになる。レビュアーも全箇所を確認しないといけない。
-->

---
layout: center
class: text-center
---

# この問題を型で解決する!

型でプログラムの性質を表す

<!--
「チェック済みかどうか」を人間が辿って確認するのではなく、型に書いてコンパイラに確認させる。
そのための考え方が次の Parse, don't validate。
-->

---

## Parse, don't validate

- パーサー: 構造化されてない入力を受とり、より構造化された出力を生成する関数のこと
- パースされていることを型によって保証する(イミュータブルが前提)

```haskell
module UserId (UserId, parseUserId, unUserId) where -- コンストラクタは非公開

newtype UserId = UserId String

parseUserId :: String -> Either String UserId
parseUserId s
  | s =~ "^[A-Z]{2}[0-9]{4}$" = Right (UserId s)
  | otherwise                 = Left ("invalid user id: " ++ s)

unUserId :: UserId -> String
unUserId (UserId s) = s
```

<div class="typed-sig">
<pre><code>suspendAccount :: <span class="type-box">UserId</span> -> IO ()</code></pre>
<span class="type-note">← チェック済みなのが型からわかる</span>
</div>

<div class="source-link"><a href="https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/" target="_blank" rel="noopener">出典: https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/</a></div>

<!--
validate は Bool を返して情報を捨てる。parse は「検証済み」という情報を型に残す。
コンストラクタを隠すので、UserId を作る方法は parseUserId しかない。
-->

---

## チェックは境界で1回だけになった

<div class="diagram-full">

```mermaid {scale: 1.05}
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

# パーサーが正しいことをどう保証する?

---

## 例えば、0〜100 の点数を 10 倍する

<div class="set-map">
<svg viewBox="0 0 860 400" width="860" height="400" role="img" aria-label="0〜100 の集合を 10 倍して 0〜1000 の集合へ写す図">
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

<!--
Score の集合から Scaled の集合への写像として scale を考える。
-->

---

## 値同士の関係が型から見えない

```haskell
newtype Score  = Score Int   -- 0〜100 (parseScore で保証)
newtype Scaled = Scaled Int  -- 0〜1000 のつもり

scale :: Score -> Scaled
scale (Score n) = Scaled (n * 30)  -- ミス! でも型検査は通る
```

- 型が保証するのは、`Score` を受け取って `Scaled` を返すということだけ
- 写像として正しいか==全ての入力に対して正しく振る舞うかは型だけではわからないものもある

<!--
newtype で包んでも、中身の Int について何も言っていない。0〜3000 になるミスをしても型検査は通る。
-->

---

## じゃあ、境界値テストを書こう

```haskell
spec :: Spec
spec = describe "scale" $ do
  it "下限" $ unScaled (scale (score 0))   `shouldBe` 0
  it "上限" $ unScaled (scale (score 100)) `shouldBe` 1000  -- 3000 で落ちる
```

**連続**な定義域なら、**境界値テスト**で十分なことが多い

---

## じゃあ、境界値テストを書こう

```haskell
spec :: Spec
spec = describe "scale" $ do
  it "下限" $ unScaled (scale (score 0))   `shouldBe` 0
  it "上限" $ unScaled (scale (score 100)) `shouldBe` 1000  -- 3000 で落ちる
```

**連続**な定義域なら、**境界値テスト**で十分なことが多い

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
連続(単調)な関数なら端を押さえればよい。ここまでは普段やっていること。
-->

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

## Property Based Testing: ランダムな値で大量にテスト

```haskell
import Test.QuickCheck

-- 「parse に成功したなら、必ず6文字」という性質を書く
prop_userIdLength :: Property
prop_userIdLength = forAll genCandidate $ \s ->
  case parseUserId s of
    Right uid -> length (unUserId uid) === 6
    Left _    -> property True

-- 正しい断片とゴミを混ぜた文字列を生成する
genCandidate :: Gen String
genCandidate = concat <$> listOf (elements ["AB", "12", "34", "x", "'", " "])
```

```text
ghci> quickCheck prop_userIdLength
*** Failed! Falsified (after 37 tests and 5 shrinks):
"xAB1234"
```

- 具体例ではなく**性質**を書く → 入力は QuickCheck が考えてくれる
- 失敗したら最小の反例まで縮めてくれる(shrink)

<!--
QuickCheck の出力はイメージ。回数や反例は実行ごとに変わる。
-->

---

## 6文字という制約を型で表現できない?

HaskellのString型は文字数があることを表現できないため、実行時に落とすしかない

案1

```haskell
-- validation: 使う側で毎回 6 文字かチェックする
isValidUserId :: String -> Bool
isValidUserId s = length s == 6 && s =~ "^[A-Z]{2}[0-9]{4}$"
```

案2

```haskell
-- スマートコンストラクタ: 生成時に 1 回だけチェックし、結果を型に残す
newtype UserId = UserId String  -- コンストラクタは非公開

mkUserId :: String -> Maybe UserId
mkUserId s
  | length s == 6 && s =~ "^[A-Z]{2}[0-9]{4}$" = Just (UserId s)
  | otherwise                                  = Nothing
```

<!--
-->

---

## 篩型(Refinement Type)で文字数を表現する

<div class="refine">
<div>

- 既存の型に述語(論理式)を付ける
- `{v:String | len v == 6}`
    - `String` のうち、長さが 6 のものだけ

</div>
<svg viewBox="0 0 380 330" width="380" height="330" role="img" aria-label="String 全体の集合の中に、長さ 6 の文字列だけの部分集合がある図">
  <ellipse cx="190" cy="170" rx="180" ry="150" class="rf-outer" />
  <text x="190" y="50" class="rf-label">String</text>
  <text x="95" y="110" class="rf-elem">""</text>
  <text x="290" y="110" class="rf-elem">"hello"</text>
  <text x="190" y="295" class="rf-elem">"xAB1234"</text>
  <ellipse cx="190" cy="190" rx="115" ry="75" class="rf-inner" />
  <text x="190" y="160" class="rf-label rf-accent">len v == 6</text>
  <text x="190" y="200" class="rf-elem">"AB1234"</text>
  <text x="190" y="235" class="rf-elem">"xxxxxx"</text>
</svg>
</div>

<!--
篩(ふるい)型。newtype は「parse 関数を通った」ことしか言えないが、篩型は値の性質そのものを型に書ける。
述語に書いたことしか保証しない点に注意("xxxxxx" も長さ 6 なので通る)。
-->

---

## 篩型をソルバーで検証する: Liquid Haskell

型に書いた述語をSMT ソルバーが検証する -> 全ての値についてテストするのと同じ保証

```haskell
{-@ type UserIdStr = {v:String | len v == 6} @-}

{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | s =~ "[A-Z]{2}[0-9]{4}" = Right s  -- ^ と $ を書き忘れた
  | otherwise               = Left ("invalid user id: " ++ s)
```

```text
Liquid Type Mismatch
  The inferred type  VV : {v : [Char] | v == s}
  is not a subtype of the required type
    VV : {VV : [Char] | len VV == 6}
```

ソルバーにわかる形で条件を定義するのが人間の仕事

<!--
エラーメッセージは要旨。Liquid Haskell は GHC プラグインとして動くので、普段のビルドで検査される。
-->

---

## まとめ

- 型はプログラムの性質を表すためのもの
- 入力チェックを境界につけて型で保証するのが`Parse, don't validate`
- Property Based Testやソルバー検証を使うために、プログラムが満たすべき性質について考えさせられることが実は重要な気がする
- **保証するのは保証した性質を満たしているかどうかだけなので、何を保証しないといけないかを考える必要がある**


---
layout: center
---

## (抱負) 来年はHaskellだけではなく、より表現力のあるLeanにも手を出したい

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

