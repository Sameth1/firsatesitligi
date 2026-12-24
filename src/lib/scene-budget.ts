import type { WebGLRenderer } from 'three'

/**
 * 3B sahnelerin yük sınırı. Sahneler süs: zayıf ekran kartında ana iş
 * parçacığını kilitleyip düğmeleri saniyelerce cevapsız bırakıyorlardı.
 * Kural: önce sayfa kullanılabilir olur, sahne sonra gelir; cihaz
 * yetişemiyorsa sahne kendiliğinden küçülür, olmazsa durur.
 */

/** Yavaş bağlantı / veri tasarrufu: sahne hiç indirilmez, CSS zemini kalır. */
export function sceneAllowed(): boolean {
  const c = (navigator as Navigator & {
    connection?: { saveData?: boolean; effectiveType?: string }
  }).connection
  return !c?.saveData && !/2g|3g/.test(c?.effectiveType ?? '') && hasRealGpu()
}

/**
 * Ekran kartı yoksa tarayıcı 3B'yi işlemciyle çizer (SwiftShader, llvmpipe…) ve
 * her kare sayfayı kilitler. `failIfMajorPerformanceCaveat` bunu her tarayıcıda
 * yakalamıyor (ölçüldü), bu yüzden çizicinin adına da bakılır.
 */
let realGpu: boolean | null = null
function hasRealGpu(): boolean {
  if (realGpu !== null) return realGpu
  const gl = document.createElement('canvas')
    .getContext('webgl', { failIfMajorPerformanceCaveat: true })
  if (!gl) return (realGpu = false)
  const info = gl.getExtension('WEBGL_debug_renderer_info')
  const name = String(gl.getParameter(info ? info.UNMASKED_RENDERER_WEBGL : gl.RENDERER))
  gl.getExtension('WEBGL_lose_context')?.loseContext()
  return (realGpu = !/swiftshader|llvmpipe|softpipe|software|basic render/i.test(name))
}

/** Sayfa yüklenip tarayıcı boşa çıkınca çalıştırır; iptal fonksiyonu döner. */
export function whenPageIdle(cb: () => void): () => void {
  let cancelled = false
  const run = () => { if (!cancelled) cb() }
  const schedule = () => {
    // Safari'de requestIdleCallback yok.
    if ('requestIdleCallback' in window) window.requestIdleCallback(run, { timeout: 2000 })
    else setTimeout(run, 300)
  }
  if (document.readyState === 'complete') schedule()
  else window.addEventListener('load', schedule, { once: true })
  return () => { cancelled = true; window.removeEventListener('load', schedule) }
}

export const RENDERER_OPTIONS = {
  antialias: true,
  alpha: false,
  powerPreference: 'high-performance',
} as const

const SLOW_FRAME_MS = 40
const HOPELESS_FRAME_MS = 90
const SAMPLE_FRAMES = 8

/**
 * Çizim döngüsü. Kareler yetişmiyorsa çözünürlük iki kez düşürülür; hâlâ
 * yetişmiyorsa (ya da baştan umutsuzsa) sahne kalkar, altındaki CSS zemini kalır.
 */
export function startSceneLoop({ renderer, draw, isVisible, minFrameMs = 0 }: {
  renderer: WebGLRenderer
  draw: () => void
  isVisible: () => boolean
  /** Yavaş akan zeminler için kare hızı sınırı (ör. 30 kare/sn → 32). */
  minFrameMs?: number
}): () => void {
  let raf = 0
  let last = 0
  let lastDraw = 0
  let level = 0
  let samples: number[] = []

  function loop(now: number) {
    raf = requestAnimationFrame(loop)
    if (!isVisible() || document.hidden) { last = 0; return }

    if (last) samples.push(now - last)
    last = now
    if (samples.length >= SAMPLE_FRAMES) {
      const median = [...samples].sort((a, b) => a - b)[SAMPLE_FRAMES >> 1]
      samples = []
      if (median > SLOW_FRAME_MS) {
        level += 1
        if (level > 2 || median > HOPELESS_FRAME_MS) {
          cancelAnimationFrame(raf)
          renderer.domElement.remove()
          return
        }
        renderer.setPixelRatio(renderer.getPixelRatio() * 0.6)
      }
    }

    // 2 ms pay: 60 Hz ekranda kareler 16,6 ms'nin katlarına düşer.
    if (now - lastDraw < minFrameMs - 2) return
    lastDraw = now
    draw()
  }
  raf = requestAnimationFrame(loop)
  return () => cancelAnimationFrame(raf)
}
