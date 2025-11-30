import { Controller } from "@hotwired/stimulus"
import { Chart, BarController, BarElement, CategoryScale, LinearScale, Tooltip, Legend } from "chart.js"

Chart.register(BarController, BarElement, CategoryScale, LinearScale, Tooltip, Legend)

export default class extends Controller {
  static targets = ["chart"]
  static values = {
    labels: Array,
    scores: Array
  }

  connect() {
    if (!this.hasChartTarget) return

    // Destroy previous instance if Turbo cached the page
    if (this.chart) this.chart.destroy()

    const ctx = this.chartTarget.getContext("2d")

    this.chart = new Chart(ctx, {
      type: "bar",
      data: {
        labels: this.labelsValue,
        datasets: [
          {
            label: "Score",
            data: this.scoresValue,
            borderWidth: 1,
            backgroundColor: this.scoresValue.map((v) => {
              if (v >= 80) return "rgba(75, 192, 75, 0.7)"   // green
              if (v >= 50) return "rgba(255, 205, 86, 0.7)" // yellow
              return "rgba(255, 99, 132, 0.7)"             // red
            })
          }
        ]
      },
      options: {
        responsive: true,
        animation: { duration: 300 },
        scales: {
          y: {
            beginAtZero: true,
            max: 100
          }
        }
      }
    })
  }
}
