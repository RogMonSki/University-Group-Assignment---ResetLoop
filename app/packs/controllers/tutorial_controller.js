import { Controller } from "@hotwired/stimulus"

export default class TutorialController extends Controller {
  static values = {
    showOnLoad: { type: Boolean, default: false }
  }

  connect() {
    this.steps = []
    this.currentStep = 0
    this.currentHighlight = null
    this._boundKeydown = this._handleKeydown.bind(this)

    if (this.showOnLoadValue) {
      this._markCompleted()
      this.fetchAndStart()
    }
  }

  disconnect() {
    this._removeHighlight()
    this._hideTooltip()
    this._removeBackdrop()
    document.removeEventListener('keydown', this._boundKeydown)
  }

  launch() {
    if (this._tooltipEl() && this._tooltipEl().style.display !== 'none') return
    this.fetchAndStart()
  }

  async fetchAndStart() {
    try {
      const res = await fetch('/tutorial/steps')
      if (!res.ok) return
      this.steps = await res.json()
      if (!this.steps || this.steps.length === 0) return

      this.currentStep = 0
      this._ensureTooltip()
      this._showStep(0)
      document.addEventListener('keydown', this._boundKeydown)
    } catch {
      // silent — tutorial is non-critical
    }
  }

  next() { this._advance(1) }
  previous() { this._advance(-1) }
  skipStep() { this._advance(1) }

  async finish() {
    this._removeHighlight()
    this._hideTooltip()
    document.removeEventListener('keydown', this._boundKeydown)
  }

  // --- Private ---

  async _markCompleted() {
    try {
      await fetch('/tutorial/complete', {
        method: 'PATCH',
        headers: {
          'X-CSRF-Token': document.querySelector('[name="csrf-token"]')?.content || '',
          'Content-Type': 'application/json'
        }
      })
    } catch {
      // silent
    }
  }

  _handleKeydown(event) {
    const tooltip = this._tooltipEl()
    const visible = tooltip && window.getComputedStyle(tooltip).display !== 'none'
    if (!visible) return
    if (event.key === 'ArrowRight') { event.preventDefault(); this.next() }
    else if (event.key === 'ArrowLeft') { event.preventDefault(); this.previous() }
    else if (event.key === 'Escape') { event.preventDefault(); this.finish() }
  }

  _advance(delta) {
    const next = this.currentStep + delta
    if (next < 0 || next >= this.steps.length) return
    this.currentStep = next
    this._showStep(this.currentStep)
  }

  _showStep(index) {
    const step = this.steps[index]
    this._removeHighlight()

    this._el('title').innerHTML = step.title
    this._el('content').innerHTML = step.content
    this._el('counter').textContent = `Step ${index + 1} of ${this.steps.length}`

    this._el('prevBtn').style.visibility = index === 0 ? 'hidden' : 'visible'

    const isLast = index === this.steps.length - 1
    this._el('nextBtn').style.display = isLast ? 'none' : 'inline-block'
    this._el('finishBtn').style.display = isLast ? 'inline-block' : 'none'
    this._el('skipBtn').style.display = isLast ? 'none' : 'inline-block'

    this._renderDots()

    const tooltip = this._tooltipEl()
    if (tooltip) {
      tooltip.style.display = 'block'
      tooltip.classList.add('tutorial-tooltip--fade-in')
    }

    if (step.target_selector) {
      const targetEl = document.querySelector(step.target_selector)
      if (targetEl) {
        this._applyHighlight(targetEl)
      } else {
        this._centerTooltip()
      }
    } else {
      this._centerTooltip()
    }
  }

  // --- Spotlight ---

  _applyHighlight(el) {
    el.scrollIntoView({ behavior: 'smooth', block: 'center' })
    el.classList.add('tutorial-highlight')
    this.currentHighlight = el
    setTimeout(() => {
      if (el.isConnected) this._positionTooltip(el)
    }, 350)
  }

  _removeHighlight() {
    if (this.currentHighlight) {
      this.currentHighlight.classList.remove('tutorial-highlight')
      this.currentHighlight = null
    }
  }

  _centerTooltip() {
    const tooltip = this._tooltipEl()
    if (!tooltip) return
    tooltip.classList.add('tutorial-tooltip--centered')
    tooltip.classList.remove(
      'tutorial-tooltip--anchored',
      'tutorial-tooltip--arrow-top', 'tutorial-tooltip--arrow-bottom',
      'tutorial-tooltip--arrow-left', 'tutorial-tooltip--arrow-right'
    )
    tooltip.style.top = ''
    tooltip.style.left = ''
    tooltip.style.right = ''
    tooltip.style.bottom = ''
  }

  _positionTooltip(targetEl) {
    const tooltip = this._tooltipEl()
    if (!tooltip) return
    const targetRect = targetEl.getBoundingClientRect()
    const tooltipRect = tooltip.getBoundingClientRect()
    const margin = 16

    tooltip.classList.remove(
      'tutorial-tooltip--centered',
      'tutorial-tooltip--arrow-top', 'tutorial-tooltip--arrow-bottom',
      'tutorial-tooltip--arrow-left', 'tutorial-tooltip--arrow-right'
    )
    tooltip.classList.add('tutorial-tooltip--anchored')

    let top, left, arrowSide

    if (targetRect.bottom + tooltipRect.height + margin < window.innerHeight) {
      top = targetRect.bottom + margin
      left = targetRect.left + (targetRect.width - tooltipRect.width) / 2
      arrowSide = 'top'
    } else if (targetRect.top - tooltipRect.height - margin > 0) {
      top = targetRect.top - tooltipRect.height - margin
      left = targetRect.left + (targetRect.width - tooltipRect.width) / 2
      arrowSide = 'bottom'
    } else if (targetRect.right + tooltipRect.width + margin < window.innerWidth) {
      top = targetRect.top + (targetRect.height - tooltipRect.height) / 2
      left = targetRect.right + margin
      arrowSide = 'left'
    } else {
      top = targetRect.top + (targetRect.height - tooltipRect.height) / 2
      left = targetRect.left - tooltipRect.width - margin
      arrowSide = 'right'
    }

    top = Math.max(margin, Math.min(top, window.innerHeight - tooltipRect.height - margin))
    left = Math.max(margin, Math.min(left, window.innerWidth - tooltipRect.width - margin))

    tooltip.classList.add(`tutorial-tooltip--arrow-${arrowSide}`)
    tooltip.style.top = `${top}px`
    tooltip.style.left = `${left}px`
    tooltip.style.right = ''
    tooltip.style.bottom = ''
  }

  // --- DOM helpers ---

  _tooltipEl() { return document.getElementById('tutorial-tooltip') }
  _el(suffix) { return document.getElementById(`tutorial-${suffix}`) }

  _ensureTooltip() {
    if (this._tooltipEl()) return

    const tooltip = document.createElement('div')
    tooltip.id = 'tutorial-tooltip'
    tooltip.classList.add('tutorial-tooltip')
    tooltip.innerHTML = `
      <div class="tutorial-tooltip__header">
        <h3 id="tutorial-title" class="tutorial-tooltip__title"></h3>
      </div>
      <div class="tutorial-tooltip__body">
        <div id="tutorial-content" class="tutorial-tooltip__content"></div>
      </div>
      <div class="tutorial-tooltip__footer">
        <div class="tutorial-tooltip__progress">
          <div id="tutorial-progressDots" class="tutorial-progress-dots"></div>
          <span id="tutorial-counter" class="tutorial-counter"></span>
        </div>
        <div class="tutorial-tooltip__actions">
          <button id="tutorial-prevBtn" data-action="click->tutorial#previous" class="btn btn-outline-amber btn-sm tutorial-btn--prev">&larr; Back</button>
          <button id="tutorial-skipBtn" data-action="click->tutorial#skipStep" class="btn btn-outline-secondary btn-sm tutorial-btn--skip">Skip Step</button>
          <button id="tutorial-nextBtn" data-action="click->tutorial#next" class="btn btn-primary-amber btn-sm tutorial-btn--next">Next &rarr;</button>
          <button id="tutorial-finishBtn" data-action="click->tutorial#finish" class="btn btn-primary-amber btn-sm tutorial-btn--finish" style="display:none">Finish</button>
        </div>
      </div>
    `
    document.body.appendChild(tooltip)

    const backdrop = document.createElement('div')
    backdrop.id = 'tutorial-backdrop'
    backdrop.classList.add('tutorial-backdrop')
    document.body.appendChild(backdrop)

    // click outside tooltip closes it (only on centered mode)
    document.addEventListener('click', (event) => {
      if (!tooltip || tooltip.style.display === 'none') return
      if (!tooltip.classList.contains('tutorial-tooltip--centered')) return
      if (!tooltip.contains(event.target) && event.target.id !== 'tutorial-tooltip') {
        this.finish()
      }
    })
  }

  _hideTooltip() {
    const tooltip = this._tooltipEl()
    if (tooltip) {
      tooltip.classList.add('tutorial-tooltip--fade-out')
      setTimeout(() => {
        tooltip.style.display = 'none'
        tooltip.classList.remove('tutorial-tooltip--fade-out', 'tutorial-tooltip--fade-in')
      }, 200)
    }
    this._removeBackdrop()
  }

  _removeBackdrop() {
    const backdrop = document.getElementById('tutorial-backdrop')
    if (backdrop) backdrop.remove()
  }

  _renderDots() {
    const dotsEl = this._el('progressDots')
    if (!dotsEl) return
    let html = ''
    for (let i = 0; i < this.steps.length; i++) {
      html += `<span class="tutorial-dot${i === this.currentStep ? ' active' : ''}"></span>`
    }
    dotsEl.innerHTML = html
  }
}
