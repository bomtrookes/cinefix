import { Controller } from "@hotwired/stimulus"

// "Did you mean sam@gmail.com?": clicking the suggestion puts it in the field.
export default class extends Controller {
  static targets = ["input"]

  use(event) {
    this.inputTarget.value = event.params.value
    this.inputTarget.focus()
    event.currentTarget.closest(".settings-suggest")?.remove()
  }
}
