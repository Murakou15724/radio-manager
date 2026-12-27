import { Controller } from "@hotwired/stimulus"

// 頻度の選択欄に付ける。選んだ頻度で使わない項目(第何週・基準日)を隠し、送信もしない
export default class extends Controller {
  connect() {
    this.update()
  }

  update() {
    this.element.form.querySelectorAll("[data-schedule-for]").forEach((group) => {
      const used = group.dataset.scheduleFor === this.element.value
      group.classList.toggle("is-hidden", !used)
      group.querySelectorAll("input, select").forEach((field) => { field.disabled = !used })
    })
  }
}
