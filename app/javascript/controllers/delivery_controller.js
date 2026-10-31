import { Controller } from "@hotwired/stimulus"

// Вибір доставки: перерахунок вартості й підказка до поля адреси
export default class extends Controller {
  static targets = ["cost", "total", "address", "addressLabel", "city"]
  static values = { itemsTotal: Number }

  connect() {
    const checked = this.element.querySelector("input[name='order[delivery_method_id]']:checked")
    if (checked) this.apply(checked)
  }

  change(event) {
    this.apply(event.target)
  }

  apply(input) {
    const price = parseFloat(input.dataset.price) || 0
    const freeFrom = parseFloat(input.dataset.freeFrom)
    const cost = (!isNaN(freeFrom) && this.itemsTotalValue >= freeFrom) ? 0 : price

    this.costTarget.textContent = cost === 0 ? "безкоштовно" : this.format(cost)
    this.totalTarget.textContent = this.format(this.itemsTotalValue + cost)
    this.addressLabelTarget.textContent = input.dataset.addressLabel

    // Для самовивозу адреса відома заздалегідь
    if (input.dataset.addressType === "pickup") {
      this.addressTarget.value = "вул. Незалежності, 25 (магазин BigFit)"
      this.cityTarget.value = "Івано-Франківськ"
      this.addressTarget.readOnly = true
    } else {
      if (this.addressTarget.readOnly) this.addressTarget.value = ""
      this.addressTarget.readOnly = false
      this.addressTarget.placeholder = input.dataset.addressType === "branch" ? "Наприклад: Відділення №12" : "вул. Шевченка, 10, кв. 5"
    }
  }

  format(value) {
    return Math.round(value).toLocaleString("uk-UA").replace(/,/g, " ") + " ₴"
  }
}
