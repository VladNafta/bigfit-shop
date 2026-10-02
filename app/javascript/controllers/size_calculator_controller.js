import { Controller } from "@hotwired/stimulus"

// Калькулятор розміру: підбирає найменший розмір, у якому
// обхвати грудей, талії та стегон не менші за виміряні
export default class extends Controller {
  static targets = ["chest", "waist", "hip", "result", "foot", "shoeResult"]
  static values = { chart: Object }

  calculate() {
    const gender = this.element.querySelector("input[name=calc_gender]:checked").value
    const chest = parseFloat(this.chestTarget.value) || 0
    const waist = parseFloat(this.waistTarget.value) || 0
    const hip = parseFloat(this.hipTarget.value) || 0
    if (!chest && !waist && !hip) return

    const row = this.chartValue[gender].find(r => r.chest >= chest && r.waist >= waist && r.hip >= hip)
    if (row) {
      const gender_param = gender === "women" ? "women" : "men"
      this.resultTarget.innerHTML =
        `Ваш розмір: <span class="big">${row.size}</span> (${row.intl})<br>
         <a href="/products?gender=${gender_param}&kind=clothing&sizes[]=${row.size}">Показати товари цього розміру →</a>`
    } else {
      this.resultTarget.innerHTML = "Такого розміру поки немає в сітці — напишіть нам, підберемо індивідуально."
    }
  }

  calculateShoe() {
    const foot = parseFloat(this.footTarget.value) || 0
    if (!foot) return
    const entry = Object.entries(this.chartValue.shoes).find(([, length]) => length >= foot)
    this.shoeResultTarget.innerHTML = entry
      ? `Розмір взуття: <span class="big">${entry[0]}</span> <a href="/products?kind=shoes&sizes[]=${entry[0]}">Показати взуття →</a>`
      : "Розмір більший за 50 — зверніться до нас, підберемо модель."
  }
}
