---
theme: default
title: "型で開発を安全に加速する"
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

# 型で開発を安全に加速する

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

アジャイルは<strong>スピード</strong>が重要!

だが、速く良いプロダクトを作っても、セキュリティで足元をすくわれる

<strong class="accent-red">型</strong>で安心して<span class="underline-strong">機械に任せられる範囲を増やす</span>ことで<br>開発速度を向上させたい

<!--
アジャイルはスピードが重要

良いものを早く作っても、情報漏洩で一撃で逆転される可能性

型で安心して機械に任せられる範囲を増やす -> 開発速度向上
-->

---

## 例: ユーザの入力をチェックする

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

<ul class="ic-notes">
  <li>有効な入力だけを通す必要がある</li>
  <li>不正な入力を通すのは<strong class="accent-red">セキュリティリスク</strong>になりうる</li>
</ul>

<!--
今日扱う例はユーザの入力チェック

不正な入力は通しては行けないが、有効な入力はすべて通す必要がある
-->

---
class: code-19
---

## バリデーション: 通過後も`String`型のまま

<div class="pf-center">

<div class="parse-flow">
  <div class="pf-in"><code>"AB1234"</code><span class="pf-type">String</span></div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-parser pf-parser-shared">isValidUserId</div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-out"><code>True</code><span class="pf-type">Bool</span></div>
  <div class="pf-in"><code>"ab1234"</code><span class="pf-type">String</span></div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-out"><code>False</code><span class="pf-type">Bool</span></div>
</div>

<p class="pf-legend">返るのは<code>Bool</code>だけで、<code>"AB1234"</code>は<code>String</code>のまま</p>

</div>

<!--
バリデーションをする。
処理の前に正しい入力か判定してTure/Falseを返す。

型は変わらない
-->

---

## バリデーションは、チェック済みであるかわかりにくい

<div class="diagram-full">

```mermaid {scale: 1.15}
%%{init: {'theme': 'base', 'themeCSS': '.loopText { transform: translateX(43px); } .sectionTitle { transform: translateX(68px); }', 'themeVariables': {'primaryColor': '#ffffff', 'primaryBorderColor': '#000000', 'primaryTextColor': '#000000', 'lineColor': '#000000', 'actorBkg': '#ffffff', 'actorBorder': '#000000', 'actorTextColor': '#000000', 'actorLineColor': 'rgba(0, 0, 0, 0.8)', 'signalColor': '#000000', 'signalTextColor': '#000000', 'noteBkgColor': '#fff5ad', 'noteBorderColor': '#aaaa33', 'noteTextColor': '#000000'}, 'sequence': {'mirrorActors': false, 'width': 120, 'height': 50, 'actorMargin': 16, 'boxMargin': 4, 'noteMargin': 4, 'messageMargin': 22}}}%%
sequenceDiagram
    participant U as ユーザ
    participant C as Controller
    participant S as 後続の処理
    U->>C: uid :: String
    C->>C: isValidUserId uid
    alt True
        C->>S: uid :: String
    else False
        C->>U: err :: String
    end
```

</div>

<MermaidBubble actor="S" at="i3" :tip-dy="0" :top="155" text="検証済みか?\nコードを辿らないと\nわからない" />

<!--
バリデーションは型が変わらないので、コードを辿らないと前段階でバリデーション済みなのかがわからない。
-->

---
layout: center
class: text-center
---

# この問題を型で解決したい!

型で入力されたユーザIDが仕様を満たしているかをコンパイラに確認してほしい

<!--
というわけで、型の視点からこの問題を解決します
-->

---
class: code-19
---

## パーサーは通過後、`UserIdStr`型に変える

Parse, don't validate

<div class="parse-flow pf-out-oneline">
  <div class="pf-in"><code>"AB1234"</code><span class="pf-type">String</span></div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-parser pf-parser-shared">parseUserId</div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-out pf-ok"><code>Right (UserIdStr "AB1234")</code><span class="pf-type">Either String <span class="pf-hl">UserIdStr</span></span></div>
  <div class="pf-in"><code>"ab1234"</code><span class="pf-type">String</span></div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-arrow">⟶</div>
  <div class="pf-out pf-ng"><code>Left "invalid user id"</code><span class="pf-type">Either String UserIdStr</span></div>
</div>

<p class="pf-legend"><code>(失敗時も値を返すために、Right</code> = 成功 / <code>Left</code> = 失敗)</p>

<div class="source-link"><a href="https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/" target="_blank" rel="noopener">出典: https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/</a></div>

パーサーとは、構造化されてない入力を受とり、より構造化された出力を生成する関数のこと

<!--
バリデーションの例はStringのまま処理が進んでいたが、パーサーはUserIdStrに通過後に変える。

パーサーが失敗次も値を返すためにRight Leftあついているが一旦気にしなくてよい
-->

---

## 後続の処理が機械的に検証済みと判断できる

<div class="diagram-full">

```mermaid {scale: 1.15}
%%{init: {'theme': 'base', 'themeCSS': '.loopText { transform: translateX(43px); } .sectionTitle { transform: translateX(68px); }', 'themeVariables': {'primaryColor': '#ffffff', 'primaryBorderColor': '#000000', 'primaryTextColor': '#000000', 'lineColor': '#000000', 'actorBkg': '#ffffff', 'actorBorder': '#000000', 'actorTextColor': '#000000', 'actorLineColor': 'rgba(0, 0, 0, 0.8)', 'signalColor': '#000000', 'signalTextColor': '#000000', 'noteBkgColor': '#fff5ad', 'noteBorderColor': '#aaaa33', 'noteTextColor': '#000000'}, 'sequence': {'mirrorActors': false, 'width': 120, 'height': 50, 'actorMargin': 16, 'boxMargin': 4, 'noteMargin': 4, 'messageMargin': 22}}}%%
sequenceDiagram
    participant U as ユーザ
    participant C as Controller
    participant S as 後続の処理
    U->>C: uid :: String
    C->>C: parseUserId uid
    alt Right uid
        C->>S: uid :: UserIdStr
    else Left err
        C->>U: err :: String
    end
```

</div>

<MermaidHighlight text="UserIdStr" />
<MermaidBubble actor="S" at="i3" :tip-dy="0" :top="155" text="UserIdStr なので\n検証済みと\n型でわかる" />

<!--
これにより、型にチェック済みという情報が残る。
機械的に検証済みと判断可能に
-->

---
layout: center
class: text-center
---

次に気になるのは
# パーサーが正しく振る舞うことを型で保証できるか?

<!--
パーサーが正しく振る舞うことも型で保証できないか?
-->

---

## ユーザIDの仕様を満たす入力だけを通したい

ユーザIDの要件: 英大文字2文字 + 数字4文字

<div class="set-map">
<svg viewBox="0 0 900 400" width="720" height="320" role="img" aria-label="String の集合を parseUserId で Either String UserIdStr の集合へ写す図">
  <defs>
    <marker id="set-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto-start-reverse">
      <path d="M 0 0 L 10 5 L 0 10 z" style="fill: #000" />
    </marker>
  </defs>
  <text x="160" y="30" class="set-label">String</text>
  <text x="650" y="30" class="set-label">Either String UserIdStr</text>
  <ellipse cx="160" cy="215" rx="120" ry="165" class="set-circle" />
  <ellipse cx="650" cy="215" rx="245" ry="165" class="set-circle" />
  <text x="160" y="133" class="set-elem set-code">"AB1234"</text>
  <text x="160" y="213" class="set-elem set-code">"ab1234"</text>
  <text x="160" y="293" class="set-elem set-code">"AB12"</text>
  <text x="160" y="353" class="set-elem">⋮</text>
  <text x="650" y="180" class="set-elem set-code set-sm">Right (UserIdStr "AB1234")</text>
  <text x="650" y="275" class="set-elem set-code set-sm">Left "invalid user id"</text>
  <line x1="240" y1="125" x2="445" y2="170" class="set-arrow" />
  <line x1="240" y1="205" x2="475" y2="262" class="set-arrow" />
  <line x1="215" y1="285" x2="475" y2="270" class="set-arrow" />
  <text x="345" y="110" class="set-op set-code">parseUserId</text>
</svg>
</div>

<p class="set-map-note">どんな入力が来ても正しく振る舞う必要がある</p>

<div class="source-link"><a href="https://qiita.com/sigma_devsecops/items/bffb63600a1d5508e1ea" target="_blank" rel="noopener">(厳密にはHaskellにはボトムがある): https://qiita.com/sigma_devsecops/items/bffb63600a1d5508e1ea</a></div>

<!--
パーサーはどんな入力が来ても正しく振る舞う必要がある。
仕様: 英大文字2文字 + 数字4文字のものだけ通したい
-->

---
class: code-26
---

## 型だけでは、パーサーが仕様を正しく反映しているか不明

```haskell
parseUserId :: String -> Either String UserIdStr
```

```haskell
"[A-Z]{2}[0-9]{4}"
```

<div class="code-bubble" style="--col: 1">^ と $ を書き忘れたがコンパイルは通る</div>

<div class="mismatch-table">

| 入力 | 期待 | 結果 |
| --- | --- | --- |
| `"AB1234"` | OK | OK  |
| `"A1234"` | NG | NG  |
| `"ab1234"` | NG | NG  |
| `"AB1234' OR '1'='1"` | NG | **OK** 💥 |

</div>

実装の質を保証するために、テストの質が重要に

<!--
型が保証するのは、StringからUserIdStrになることだけ。
全ての入力で正しく振る舞うかは、型だけではわからないため、実装の質はテストで担保するしかない
-->

---
class: roomy roomy-xl
---

## 型で仕様を表現して、検証コストを下げたい

<div class="flow">
  <div class="flow-box">テストを使う場合、テストの正しさを人間が判断する必要がある</div>
  <div class="flow-box flow-goal"><ruby>篩<rt>ふるい</rt></ruby>型ユーザIDの仕様を型で表現し、機械に任せる</div>
</div>

<div class="sieve-row">
  <PublicImg src="/furui.png" alt="ふるいにかけるイラスト" class="sieve-img" />
  <svg class="sieve-arrow" viewBox="0 0 44 60" aria-hidden="true"><polygon points="0,18 20,18 20,2 44,30 20,58 20,42 0,42" /></svg>
  <div class="sieve-runner">
    <PublicImg src="/program-fast.png" alt="速く走るプログラムのイラスト" class="sieve-img sieve-fast" />
    <PublicImg src="/shield.png" alt="盾のイラスト" class="sieve-shield" />
  </div>
</div>

<div class="source-link">出典: いらすとや(<a href="https://www.irasutoya.com/2017/04/blog-post_544.html" target="_blank" rel="noopener">ふるい</a> / <a href="https://www.irasutoya.com/2017/10/blog-post_362.html" target="_blank" rel="noopener">速いプログラム</a> / <a href="https://www.irasutoya.com/2015/01/blog-post_73.html" target="_blank" rel="noopener">盾</a>)</div>

<!--
テストを使う場合、テストの正しさを担保するのは人間。検証コストが高い。

型に寄せられれば機械に任せられる

篩型を導入し、検証コストを下げる
-->

---
class: code-16
---

## 篩型で文字数チェックを型に寄せる

<div class="refine">
<div>

- 既存の型に論理式を付けたもの
- `{v: 型名 | 満たすべき条件}`

ユーザIDが6文字であることを示す型

```haskell
{-@ type UserIdStr = {v:String | len v == 6} @-}
```

<p class="rf-note">6文字でない入力を通すパーサーを実装すると<br><strong class="accent-red">コンパイルで落ちる</strong></p>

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

<PublicImg src="/liquidhaskell-logo.png" alt="LiquidHaskellのロゴ" class="corner-logo" />

<!--
篩型は既存の型に論理式をつけたもの

この型はユーザIDが6文字であることを示す方
6文字でない入力を通すパーサーの実装はコンパイラで弾ける
-->

---
class: code-16
---

## ユーザIDの仕様を完全に反映した篩型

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
上の制約を満たす型を`UserIdStr`とする

```haskell
{-@ type UserIdStr = {v:String | isUserIdFmt v} @-}
```

ユーザIDの仕様を満たさないパーサーはコンパイルエラーになるため、必ず誤りに気がつける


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

<PublicImg src="/liquidhaskell-logo.png" alt="LiquidHaskellのロゴ" class="corner-logo" />

<!--
より複雑な型を作れば、英大文字2つ+数字4つという仕様を満たす型を作れる。

作り方としては、制約条件を書き、それを満たすものだけをUserIdStrにする
-->

---
class: code-19
---

## 篩型の正しさはSMTソルバーで検証できる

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

### テストと異なり、パーサーが全入力に対して正しいことを証明できる!

-> テストの質に依存せず、品質を評価できる

<!--
篩型の正しさはSMTソルバーで検証する。

テストとことなり、パーサーが全入力に対して成り立つことを証明できる
-->

---
class: code-18
---

## 制約: ソルバーが分かる書き方をする必要がある

- ソルバーが未対応の外部ライブラリ等が使えない
- パターンマッチ・比較・`&&`など、論理式に翻訳できる書き方を強制される

<div class="manga">
  <PublicImg src="/icon.png" alt="発表者のアイコン" class="manga-face" />
  <div class="manga-bubble">AIに書いてもらえば<br>解決できそう!?</div>
</div>

<!--
もちろん制約はある。

ソルバーに合わせた書き方をする必要があるが、AIを活用すればコストが踏み倒せそう
-->

---
class: roomy
---

## まとめ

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

- **型を活用し、機械で検証できることを増やすことで開発速度を上げられる**
- 銀の弾丸ではない
  - 仕様そのものの正しさは保証しない
  - 型に書いた性質が仕様と一致していることは確認が必要

<!--
型で保証できる領域を増やそうとすると最近話題の形式検証へ実はたどり着く。

型を活用し、機械で検証できることを増やすことで開発速度をあげる

ただし、銀の弾丸ではない。
-->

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

## 抱負: 来年もHaskellを中心に、よりよい開発手法を探求していく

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

<!--
Haskellは強い型が使える良い言語です。ぜひアドカレをフォローしてね。
-->
