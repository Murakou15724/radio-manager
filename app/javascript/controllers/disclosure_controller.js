import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "toggleLabel"]

  connect() {
    if (this.hasToggleLabelTarget) {
      this.openLabel = this.toggleLabelTarget.textContent

      // 入力エラーで再表示されたときは、開いた状態から始まる
      if (this.panelTarget.classList.contains("is-open")) {
        this.toggleLabelTarget.textContent = "閉じる"
      }
    }
  }

  toggle() {
    const isOpen = this.panelTarget.classList.toggle("is-open")
    this.element.classList.toggle("is-open", isOpen)

    if (this.hasToggleLabelTarget) {
      this.toggleLabelTarget.textContent = isOpen ? "閉じる" : this.openLabel
    }

    if (isOpen) {
      this.panelTarget.querySelector("input, select")?.focus()
    }
  }
}
