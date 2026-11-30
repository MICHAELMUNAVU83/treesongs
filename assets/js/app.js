// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/treesongs"
import topbar from "../vendor/topbar"

const HeroCarousel = {
  mounted() {
    this.slides = [...this.el.querySelectorAll("[data-hero-slide]")]
    this.dots = [...this.el.querySelectorAll("[data-hero-dot]")]
    this.pauseButton = this.el.querySelector("[data-hero-pause]")
    this.status = this.el.querySelector("[data-hero-status]")
    this.activeIndex = 0
    this.userPaused = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    this.temporarilyPaused = false

    this.show = (index, announce = true) => {
      this.activeIndex = (index + this.slides.length) % this.slides.length

      this.slides.forEach((slide, slideIndex) => {
        const active = slideIndex === this.activeIndex
        slide.classList.toggle("is-active", active)
        slide.setAttribute("aria-hidden", active ? "false" : "true")
      })

      this.dots.forEach((dot, dotIndex) => {
        dot.setAttribute("aria-current", dotIndex === this.activeIndex ? "true" : "false")
      })

      if (announce && this.status) {
        const label = this.slides[this.activeIndex].dataset.slideLabel
        this.status.textContent = `Image ${this.activeIndex + 1} of ${this.slides.length}: ${label}`
      }
    }

    this.updatePauseButton = () => {
      this.el.classList.toggle("is-paused", this.userPaused)
      this.pauseButton.setAttribute("aria-pressed", this.userPaused ? "true" : "false")
      this.pauseButton.setAttribute("aria-label", this.userPaused ? "Play carousel" : "Pause carousel")
      this.pauseButton.querySelector("[data-pause-icon]").classList.toggle("hidden", this.userPaused)
      this.pauseButton.querySelector("[data-play-icon]").classList.toggle("hidden", !this.userPaused)
    }

    this.schedule = () => {
      window.clearInterval(this.timer)

      if (!this.userPaused && !this.temporarilyPaused && !document.hidden) {
        this.timer = window.setInterval(() => this.show(this.activeIndex + 1, false), 7000)
      }
    }

    this.previous = () => {
      this.show(this.activeIndex - 1)
      this.schedule()
    }
    this.next = () => {
      this.show(this.activeIndex + 1)
      this.schedule()
    }
    this.togglePause = () => {
      this.userPaused = !this.userPaused
      this.updatePauseButton()
      this.schedule()
    }
    this.onKeydown = event => {
      if (event.key === "ArrowLeft") this.previous()
      if (event.key === "ArrowRight") this.next()
    }
    this.onMouseEnter = () => {
      this.temporarilyPaused = true
      this.schedule()
    }
    this.onMouseLeave = () => {
      this.temporarilyPaused = false
      this.schedule()
    }
    this.onVisibilityChange = () => this.schedule()

    this.el.querySelector("[data-hero-previous]").addEventListener("click", this.previous)
    this.el.querySelector("[data-hero-next]").addEventListener("click", this.next)
    this.pauseButton.addEventListener("click", this.togglePause)
    this.dots.forEach((dot, index) => dot.addEventListener("click", () => {
      this.show(index)
      this.schedule()
    }))
    this.el.addEventListener("keydown", this.onKeydown)
    this.el.addEventListener("mouseenter", this.onMouseEnter)
    this.el.addEventListener("mouseleave", this.onMouseLeave)
    document.addEventListener("visibilitychange", this.onVisibilityChange)

    this.updatePauseButton()
    this.show(0, false)
    this.schedule()
  },

  destroyed() {
    window.clearInterval(this.timer)
    document.removeEventListener("visibilitychange", this.onVisibilityChange)
  },
}

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks, HeroCarousel},
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#c9a227"}, shadowColor: "rgba(0, 0, 0, .3)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    // Enable server log streaming to client.
    // Disable with reloader.disableServerLogs()
    reloader.enableServerLogs()

    // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
    //
    //   * click with "c" key pressed to open at caller location
    //   * click with "d" key pressed to open at function component definition location
    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if(keyDown === "c"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if(keyDown === "d"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}

