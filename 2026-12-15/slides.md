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

## with Haskell

<div class="cover-author">
  <span>sigma (Ryosuke Tomita)</span>
</div>

<p class="cover-event"><a href="https://yokohama-agile.connpass.com/event/413785/" target="_blank" rel="noopener">横浜アジャイル #7</a> LT</p>



<figure class="qr cover-qr">
  <PublicImg src="/material.png" alt="発表資料のQRコード" />
  <figcaption>発表資料</figcaption>
</figure>

---
class: roomy roomy-xl
---

## 今日話すこと

<strong class="accent-red">型</strong>で安心して<span class="underline-strong">機械に任せられる範囲を増やす</span>

---

## 例: ユーザの入力をチェックするコードのうち、<br>機械で検証できるのは?

ユーザIDの要件: 英大文字2文字 + 数字4文字

<div class="input-check">
<svg viewBox="0 0 860 260" width="800" height="242" role="img" aria-label="ユーザがフォームにユーザIDを入力して送信し、サーバーがその入力を検証する図">
  <defs>
    <marker id="ic-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto">
      <path d="M 0 0 L 10 5 L 0 10 z" style="fill: #000" />
    </marker>
  </defs>
  <!-- ユーザ -->
  <circle cx="80" cy="80" r="32" class="ic-line" />
  <path d="M 20 190 C 20 130, 140 130, 140 190 Z" class="ic-line" />
  <text x="80" y="232" class="ic-label">ユーザ</text>
  <!-- 入力フォーム -->
  <rect x="190" y="70" width="230" height="110" rx="8" class="ic-line" />
  <text x="305" y="105" class="ic-small">ユーザID</text>
  <rect x="215" y="120" width="180" height="42" rx="4" class="ic-field" />
  <text x="305" y="150" class="ic-code">AB1234</text>
  <text x="305" y="232" class="ic-label">入力</text>
  <!-- 送信 -->
  <line x1="435" y1="125" x2="565" y2="125" class="ic-arrow" />
  <text x="500" y="110" class="ic-small">送信</text>
  <!-- サーバー -->
  <rect x="580" y="40" width="200" height="50" rx="6" class="ic-line" />
  <rect x="580" y="100" width="200" height="50" rx="6" class="ic-line" />
  <rect x="580" y="160" width="200" height="40" rx="6" class="ic-check" />
  <text x="680" y="187" class="ic-small ic-bold">検証する</text>
  <text x="680" y="232" class="ic-label">サーバー</text>
</svg>
</div>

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
    S->>D: uid :: String
```

</div>

<MermaidBubble actor="S" at="i2" :tip-dy="-70" :top="20" text="検証済みか?\nコードを辿らないと\nわからない" />
<MermaidBubble actor="S" at="i2" :tip-dy="-12" :top="160" text="Serviceで値が\n変わったかも?\n→ 再チェックすべき?" />

<!--
きちんと図を説明する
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

パーサーを通った後に型を変える

<div class="parse-flow">
  <div class="pf-in"><code>"AB1234"</code><span class="pf-type">String</span></div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-parser">parseUserId</div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-out pf-ok"><code>"AB1234"</code><span class="pf-type">UserId</span></div>
  <div class="pf-in"><code>"ab1234"</code><span class="pf-type">String</span></div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-parser">parseUserId</div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-out pf-ng"><span class="pf-type">条件を満たさないことを示す型</span></div>
</div>

<div class="source-link"><a href="https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/" target="_blank" rel="noopener">出典: https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/</a></div>

<!--
Parse, don't validateは関数型で言われている概念。
Haskellはデフォルトでイミュータブルだが、イミュータブルじゃないと完全には保証できなさそう
境界でバリデーションしつつ、イミュータブルを前提にすれば型に入力チェック済みという情報が残る。
-->

---

## パーサーを通過済みか型を見るだけで分かる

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
    S->>D: uid :: UserId
```

</div>

<MermaidHighlight text="UserId" />
<MermaidBubble actor="S" at="i2" :tip-dy="10" :top="120" text="UserId なので\n検証済みと\n型でわかる" />

レビュー範囲が少なくなってハッピー😄

---
layout: center
class: text-center
---

次にやりたくなるのは

# パーサーが正しいく振る舞うことをどう保証する?

---

## 関数は範囲内すべての入力において正しく振る舞ってほしい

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
class: roomy code-26
---

## 型では、実装が正しく10倍しているかわからない

```haskell
scale :: Score -> Scaled
scale (Score n) = Scaled (n * 100)
```

<div class="code-bubble" style="--col: 32">10と100を間違えたがコンパイルは通る</div>

- 型が保証するのは、`Score` を受け取って `Scaled` を返すということだけ
- 全ての入力で正しく振る舞うか(写像として正しいか)は、型だけではわからない

<!--
型だけでは、写像として正しいかを表現できない。
-->

---
class: code-18
---

## テストで10倍していることをチェックする

境界値テストで以下をチェックする

<div class="boundary-table">

| 入力 | 期待 | 結果 |
| --- | --- | --- |
| `Score 0` | `Scaled 0` | `Scaled 0` |
| `Score 100` | `Scaled 1000` | `Scaled 10000` 💥 |

</div>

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

## 境界がわかりにくい例: 正規表現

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

---
class: roomy roomy-xl
---

## 型でユーザIDで求められる性質を表現したい

<div class="flow">
  <div class="flow-box">ユーザIDの仕様(英大文字2つ+数字4つ)はString型で表現できない</div>
  <svg class="flow-arrow" viewBox="0 0 60 44" aria-hidden="true"><polygon points="18,0 42,0 42,20 58,20 30,44 2,20 18,20" /></svg>
  <div class="flow-box">パーサーは型で正しさを確かめられない → コンパイラで検証できない</div>
  <svg class="flow-arrow" viewBox="0 0 60 44" aria-hidden="true"><polygon points="18,0 42,0 42,20 58,20 30,44 2,20 18,20" /></svg>
  <div class="flow-box flow-goal">篩型(Refinement Type)ユーザIDを定義する</div>
</div>

---
class: code-16
---

## 篩型で文字数チェックを型に寄せる

<div class="refine">
<div>

- 既存の型に述語(論理式)を付ける
- `{v: 型名 | 満たすべき条件}`

ユーザIDが6文字であることを示す型

```haskell
{-@ type UserIdStr = {v:String | len v == 6} @-}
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

英大文字2つ+数字4つにだけTrueを返す

```haskell
{-@ reflect isUserIdFmt @-}
isUserIdFmt :: String -> Bool
isUserIdFmt [a, b, c, d, e, f] =
  isUpperC a && isUpperC b && isDigitC c
    && isDigitC d && isDigitC e && isDigitC f
isUserIdFmt _ = False
```
上の制約を満たす型を`UserIDStr`とする

```haskell
{-@ type UserIdStr = {v:String | isUserIdFmt v} @-}
```

ユーザIDの仕様を型で表現できた。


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

<div class="verify-compare">
  <div class="vc-panel">
    <div class="vc-title">テスト</div>
    <div class="vc-grid">
      <span v-for="i in 48" :key="i" :class="[3, 20, 41].includes(i) ? 'vc-ok' : 'vc-unknown'">{{ [3, 20, 41].includes(i) ? '✓' : '?' }}</span>
    </div>
    <div class="vc-caption">選んだ入力だけ確認</div>
  </div>
  <div class="vc-panel vc-smt">
    <div class="vc-title">SMTソルバー</div>
    <div class="vc-grid">
      <span v-for="i in 48" :key="i" class="vc-ok">✓</span>
    </div>
    <div class="vc-caption">∀s. 全入力をまとめて確認</div>
  </div>
</div>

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

- ソルバーが未対応の外部ライブラリ等が使えない
- パターンマッチ・比較・`&&`など、論理式に翻訳できる書き方を強制される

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

## (抱負) 来年もHaskellを中心に、よりよい開発手法を探求する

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

