<script setup lang="ts">
// 同じスライド内の Mermaid シーケンス図に、参加者のライフラインからしっぽが出る吹き出しを描く。
// Mermaid は Shadow DOM の中に描かれるので、描画後に SVG へ <g> を差し込み、viewBox を広げて収める。
import { onBeforeUnmount, onMounted, ref } from 'vue'

const props = withDefaults(defineProps<{
  actor: string // participant の ID(例: S)
  at: string // しっぽの先の高さに使うメッセージの data-id(例: i2)
  text: string // 改行は文字列 \n で書く
  top: number // 吹き出し本体の上端(SVG 座標)
  tipDy?: number // メッセージの線からしっぽの先までの縦のずれ
  left?: number // 吹き出し本体の左端。省略時は一番右の参加者の箱の右
  fontSize?: number
}>(), {
  tipDy: 0,
  fontSize: 20,
})

const anchor = ref<HTMLElement | null>(null)
const id = `mermaid-bubble-${Math.random().toString(36).slice(2)}`
let observers: MutationObserver[] = []
let timer: number | undefined

// 全角は1文字、半角は0.55文字として幅を見積もる(非表示スライドでは getBBox が使えないため)
function textWidth(line: string): number {
  return [...line].reduce((sum, ch) => sum + (ch.charCodeAt(0) < 0x2000 ? 0.55 : 1), 0) * props.fontSize
}

function draw(svg: SVGSVGElement): void {
  svg.querySelector(`g.${id}`)?.remove()
  const lifelines = [...svg.querySelectorAll<SVGLineElement>('line.actor-line')]
  const lifeline = lifelines.find((l) => l.getAttribute('name') === props.actor)
  const message = svg.querySelector<SVGLineElement>(`line[data-et="message"][data-id="${props.at}"]`)
  if (lifeline == null || message == null)
    return

  const tipX = Number(lifeline.getAttribute('x1')) + 2
  const tipY = Number(message.getAttribute('y1')) + props.tipDy
  const lines = props.text.split(/\\n|\n/)
  const lineHeight = props.fontSize * 1.4
  const padX = 14
  const padY = 10
  const w = Math.max(...lines.map(textWidth)) + padX * 2
  const h = lines.length * lineHeight + padY * 2
  const x0 = props.left ?? Math.max(...lifelines.map((l) => Number(l.getAttribute('x1')))) + 75
  const y0 = props.top
  const r = 10
  // しっぽの付け根は本体左辺の、しっぽの先に近い位置
  const baseC = Math.min(Math.max(tipY, y0 + r + 10), y0 + h - r - 10)
  const t1 = baseC - 12
  const t2 = baseC + 12

  const path = [
    `M ${x0 + r} ${y0}`,
    `H ${x0 + w - r}`, `Q ${x0 + w} ${y0} ${x0 + w} ${y0 + r}`,
    `V ${y0 + h - r}`, `Q ${x0 + w} ${y0 + h} ${x0 + w - r} ${y0 + h}`,
    `H ${x0 + r}`, `Q ${x0} ${y0 + h} ${x0} ${y0 + h - r}`,
    `V ${t2}`, `L ${tipX} ${tipY}`, `L ${x0} ${t1}`,
    `V ${y0 + r}`, `Q ${x0} ${y0} ${x0 + r} ${y0}`, 'Z',
  ].join(' ')

  const ns = 'http://www.w3.org/2000/svg'
  const g = document.createElementNS(ns, 'g')
  g.setAttribute('class', id)
  const shape = document.createElementNS(ns, 'path')
  shape.setAttribute('d', path)
  shape.setAttribute('fill', '#fff5ad')
  shape.setAttribute('stroke', '#000')
  shape.setAttribute('stroke-width', '2')
  shape.setAttribute('stroke-linejoin', 'round')
  g.append(shape)
  lines.forEach((line, i) => {
    const t = document.createElementNS(ns, 'text')
    t.setAttribute('x', String(x0 + padX))
    t.setAttribute('y', String(y0 + padY + lineHeight * i + props.fontSize))
    t.setAttribute('font-size', String(props.fontSize))
    t.setAttribute('fill', '#000')
    t.textContent = line
    g.append(t)
  })
  svg.append(g)

  // viewBox を吹き出しまで広げる(元の値を覚えておき、複数の吹き出しでも累積させない)
  const original = svg.dataset.originalViewBox ?? svg.getAttribute('viewBox') ?? '0 0 0 0'
  svg.dataset.originalViewBox = original
  const extents = JSON.parse(svg.dataset.bubbleExtents ?? '{}') as Record<string, [number, number]>
  extents[id] = [x0 + w + 4, y0 + h + 4]
  svg.dataset.bubbleExtents = JSON.stringify(extents)
  const [vx, vy, vw, vh] = original.split(/\s+/).map(Number)
  const right = Math.max(vx + vw, ...Object.values(extents).map((e) => e[0]))
  const bottom = Math.max(vy + vh, ...Object.values(extents).map((e) => e[1]))
  svg.setAttribute('viewBox', `${vx} ${vy} ${right - vx} ${bottom - vy}`)
  // 高さ属性も同じ比率で伸ばし、図が縮まないようにする
  const originalHeight = Number(svg.dataset.originalHeight ?? svg.getAttribute('height') ?? vh)
  svg.dataset.originalHeight = String(originalHeight)
  const unit = originalHeight / vh
  svg.setAttribute('height', String((bottom - vy) * unit))
  svg.style.maxWidth = `${(right - vx) * unit}px`
}

function shadowSvgs(page: Element): SVGSVGElement[] {
  return [...page.querySelectorAll('*')]
    .map((el) => el.shadowRoot?.querySelector('svg'))
    .filter((svg): svg is SVGSVGElement => svg != null)
}

function attach(): boolean {
  const page = anchor.value?.closest('.slidev-page')
  if (page == null)
    return false
  const svgs = shadowSvgs(page)
  if (svgs.length === 0)
    return false
  svgs.forEach((svg) => {
    draw(svg)
    // 再描画(ホットリロードなど)で SVG が差し替わったら付け直す
    const root = svg.getRootNode() as ShadowRoot
    const observer = new MutationObserver(() => {
      const current = root.querySelector('svg')
      if (current != null && current.querySelector(`g.${id}`) == null)
        draw(current)
    })
    observer.observe(root, { childList: true, subtree: true })
    observers.push(observer)
  })
  return true
}

onMounted(() => {
  // Mermaid の描画は非同期なので、SVG が現れるまで待つ
  timer = window.setInterval(() => {
    if (attach())
      window.clearInterval(timer)
  }, 100)
})

onBeforeUnmount(() => {
  window.clearInterval(timer)
  observers.forEach((o) => o.disconnect())
  observers = []
})
</script>

<template>
  <span ref="anchor" style="display: none" />
</template>
