import { Controller } from "@hotwired/stimulus"

// Форма оплати: форматування номера картки і строку дії, попередній перегляд картки
export default class extends Controller {
  static targets = ["number", "expiry", "holder", "previewNumber", "previewExpiry", "previewHolder", "brand"]

  formatNumber() {
    const digits = this.numberTarget.value.replace(/\D/g, "").slice(0, 16)
    this.numberTarget.value = digits.replace(/(.{4})/g, "$1 ").trim()
    this.previewNumberTarget.textContent = (digits + "•".repeat(16 - digits.length)).replace(/(.{4})/g, "$1 ").trim()
    this.brandTarget.textContent = /^4/.test(digits) ? "VISA" : /^(5[1-5]|2[2-7])/.test(digits) ? "MASTERCARD" : "CARD"
  }

  formatExpiry() {
    let digits = this.expiryTarget.value.replace(/\D/g, "").slice(0, 4)
    if (digits.length > 2) digits = digits.slice(0, 2) + "/" + digits.slice(2)
    this.expiryTarget.value = digits
    this.previewExpiryTarget.textContent = digits || "ММ/РР"
  }

  updateHolder() {
    this.previewHolderTarget.textContent = this.holderTarget.value.toUpperCase() || "ІМ'Я ВЛАСНИКА"
  }
}
