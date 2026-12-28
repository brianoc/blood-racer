// Enter full screen and lock portrait on the first touch or key press, so a plain
// browser tab plays edge to edge without browser chrome. A home-screen launch
// (manifest display: fullscreen) is already full screen.
(function () {
  let tried = false

  function goFullscreen() {
    if (tried || document.fullscreenElement) return
    tried = true
    const root = document.documentElement
    if (typeof root.requestFullscreen === 'function') {
      root.requestFullscreen({ navigationUI: 'hide' }).then(function () {
        if (screen.orientation && typeof screen.orientation.lock === 'function') {
          screen.orientation.lock('portrait').catch(function () {})
        }
      }).catch(function () {})
    }
  }

  window.addEventListener('pointerdown', goFullscreen, { capture: true })
  window.addEventListener('keydown', goFullscreen, { capture: true })

  // Optional `?debug` overlay: renderer, FPS, and CSS viewport size.
  if (location.search.includes('debug')) {
    const box = document.createElement('pre')
    box.style.cssText = 'position:fixed;left:8px;top:8px;z-index:20;margin:0;padding:6px 8px;border-radius:6px;background:#000a;color:#9fe;font:11px/1.35 ui-monospace,monospace;pointer-events:none'
    document.body.appendChild(box)
    let lastPaints = 0
    let last = performance.now()
    function tick(now) {
      if (now - last >= 500) {
        const paints = window.__racerFrames || 0
        const fps = Math.round((paints - lastPaints) * 1000 / (now - last))
        const kind = document.getElementById('renderer')?.textContent || 'starting'
        const canvas = document.querySelector('#surface canvas')
        const res = canvas ? ` · canvas ${canvas.width}×${canvas.height}` : ''
        box.textContent = `${kind}\n${fps} fps\ndpr ${devicePixelRatio} · ${innerWidth}×${innerHeight}${res}`
        lastPaints = paints
        last = now
      }
      requestAnimationFrame(tick)
    }
    requestAnimationFrame(tick)
  }
})()
