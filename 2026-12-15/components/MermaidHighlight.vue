<script setup lang="ts">
// 同じスライド内の Mermaid 図で、メッセージラベル中の `text` の部分を赤枠で囲む。
// Mermaid は Shadow DOM の中に描かれるので style.css では届かない。
// 描画後に SVG の文字位置を測り、<rect> を差し込む。
import { onBeforeUnmount, onMounted, ref } from 'vue'

const props = defineProps<{
  text: string
}>()

const anchor = ref<HTMLElement | null>(null)
const MARK = 'mermaid-highlight'
let observers: MutationObserver[] = []
let timer: number | undefined

function highlight(svg: SVGSVGElement): void {
  svg.querySelectorAll(`rect.${MARK}`).forEach((r) => r.remove())
  svg.querySelectorAll<SVGTextElement>('text.messageText').forEach((label) => {
    const content = label.textContent ?? ''
    // `parseUserId` のように識別子の一部に含まれるものは囲まない
    const escaped = props.text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
    const match = new RegExp(`(?<![A-Za-z0-9_])${escaped}(?![A-Za-z0-9_])`).exec(content)
    if (match == null)
      return
    const start = match.index
    const x = label.getStartPositionOfChar(start).x
    const width = label.getSubStringLength(start, props.text.length)
    const box = label.getBBox()
    const pad = 3
    const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect')
    rect.setAttribute('class', MARK)
    rect.setAttribute('x', String(x - pad))
    rect.setAttribute('y', String(box.y - pad + 1))
    rect.setAttribute('width', String(width + pad * 2))
    rect.setAttribute('height', String(box.height + pad * 2 - 2))
    rect.setAttribute('rx', '3')
    rect.setAttribute('fill', 'none')
    rect.setAttribute('stroke', '#dc322f')
    rect.setAttribute('stroke-width', '2')
    label.after(rect)
  })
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
    highlight(svg)
    // 再描画(ホットリロードなど)で SVG が差し替わったら付け直す
    const root = svg.getRootNode() as ShadowRoot
    const observer = new MutationObserver(() => {
      const current = root.querySelector('svg')
      if (current != null && current.querySelector(`rect.${MARK}`) == null)
        highlight(current)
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
