import { Controller } from "@hotwired/stimulus"

// Попередній перегляд фото товару перед завантаженням
export default class extends Controller {
  static targets = ["input", "preview"]

  show() {
    const file = this.inputTarget.files[0]
    if (!file) return
    const img = document.createElement("img")
    img.src = URL.createObjectURL(file)
    img.alt = file.name
    this.previewTarget.replaceChildren(img)
  }
}
