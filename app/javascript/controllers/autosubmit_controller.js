import { Controller } from "@hotwired/stimulus"

// Автоматичне застосування фільтрів каталогу при зміні значення
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}
