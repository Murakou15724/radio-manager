import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "chip", "card", "empty", "group", "count"]

  connect() {
    this.activeFrequency = "all"
    this.apply()
  }

  search() {
    this.apply()
  }

  filterByChip(event) {
    this.activeFrequency = event.currentTarget.dataset.frequency
    this.chipTargets.forEach((chip) => {
      chip.classList.toggle("active", chip.dataset.frequency === this.activeFrequency)
    })
    this.apply()
  }

  // 未聴取・聴取済みなどの欄(group)ごとに絞り込む。欄の指定がない画面では、全体を1つの欄とみなす
  apply() {
    const groups = this.hasGroupTarget ? this.groupTargets : [this.element]
    groups.forEach((group) => this.applyTo(group))
  }

  applyTo(group) {
    const inGroup = (element) => group.contains(element)
    const visibleCount = this.cardTargets.filter(inGroup).filter((card) => {
      const visible = this.matches(card)
      card.classList.toggle("is-hidden", !visible)
      return visible
    }).length

    this.countTargets.filter(inGroup).forEach((count) => { count.textContent = visibleCount })
    this.emptyTargets.filter(inGroup).forEach((empty) => {
      empty.classList.toggle("is-hidden", visibleCount !== 0)
    })

    if (group instanceof HTMLDetailsElement) this.reveal(group, visibleCount)
  }

  // 閉じた欄に一致する番組があれば開き、絞り込みをやめたら元に戻す
  reveal(details, visibleCount) {
    if (this.filtering && visibleCount > 0 && !details.open) {
      details.open = true
      details.dataset.openedByFilter = "true"
    } else if (details.dataset.openedByFilter && (!this.filtering || visibleCount === 0)) {
      details.open = false
      delete details.dataset.openedByFilter
    }
  }

  matches(card) {
    const name = (card.dataset.name || "").toLowerCase()
    const matchesFrequency =
      this.activeFrequency === "all" || card.dataset.frequency === this.activeFrequency
    return name.includes(this.keyword) && matchesFrequency
  }

  get keyword() {
    return this.hasInputTarget ? this.inputTarget.value.trim().toLowerCase() : ""
  }

  get filtering() {
    return this.keyword !== "" || this.activeFrequency !== "all"
  }
}
