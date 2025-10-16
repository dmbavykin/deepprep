import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content", "button"]

  connect() {
    this.expanded = false
    this.originalText = this.contentTarget.textContent.trim()

    const limit = 300
    if (this.originalText.length > limit) {
      this.shortText = this.originalText.slice(0, limit) + "..."
      this.contentTarget.textContent = this.shortText
      this.buttonTarget.classList.remove("d-none")
    } else {
      this.buttonTarget.classList.add("d-none")
    }
  }

  toggle() {
    this.expanded = !this.expanded
    this.contentTarget.textContent = this.expanded ? this.originalText : this.shortText
    this.buttonTarget.textContent = this.expanded ? "Show less" : "Show more"
  }
}
