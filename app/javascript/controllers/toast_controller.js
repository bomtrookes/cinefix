import { Controller } from "@hotwired/stimulus"

// Fades an error toast out after a few seconds (or on tap), then removes it
export default class extends Controller {
  connect() {
    setTimeout(() => this.element.classList.add("hide"), 5000)
    this.element.addEventListener("click", () => this.element.classList.add("hide"))
    this.element.addEventListener("transitionend", () => this.element.remove())
  }
}
