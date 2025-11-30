import { Controller } from "@hotwired/stimulus"
import {
  Chart, BarController, BarElement, RadialLinearScale, PointElement, LineElement, Filler, Tooltip, Legend,
  CategoryScale, LinearScale, RadarController
} from "chart.js"

// Register all necessary Chart.js components
Chart.register(
  BarController,
  BarElement,
  CategoryScale,
  LinearScale,
  RadarController,
  RadialLinearScale,
  PointElement,
  LineElement,
  Filler,
  Tooltip,
  Legend
)


export default class extends Controller {
  static targets = ["chart", "radar"]
  static values = {
    labels: Array,
    scores: Array,
    radarScores: Object
  }

  connect() {
    this.element.addEventListener("toggle", () => {
      if (this.chartInstance) return
      if (this.hasChartTarget && this.chartTarget.offsetParent !== null) {
        this.renderBarChart()
      }

      if (this.hasRadarTarget && this.radarTarget.offsetParent !== null) {
        this.renderRadarChart()
      }
    })
  }

  renderBarChart() {
    if (this.barChart) this.barChart.destroy()

    const ctx = this.chartTarget.getContext("2d")

    this.barChart = new Chart(ctx, {
      type: "bar",
      data: {
        labels: this.labelsValue,
        datasets: [{
          label: "Score",
          data: this.scoresValue,
          backgroundColor: this.scoresValue.map(v => {
            if (v >= 80) return "rgba(75, 192, 75, 0.6)"
            if (v >= 50) return "rgba(255, 205, 86, 0.6)"
            return "rgba(255, 99, 132, 0.6)"
          })
        }]
      },
      options: {
        responsive: true,
        scales: { y: { beginAtZero: true, max: 100 } }
      }
    })
  }

  renderRadarChart() {
    if (this.radarChart) this.radarChart.destroy()

    const ctx = this.radarTarget.getContext("2d")
    const categories = Object.keys(this.radarScoresValue)
    const values     = Object.values(this.radarScoresValue)

    this.radarChart = new Chart(ctx, {
      type: "radar",
      data: {
        labels: categories.map(c => c.replace("_", " ").toUpperCase()),
        datasets: [{
          label: "Category Score Averages",
          data: values,
          fill: true,
          borderWidth: 2,
          tension: 0.3,
          backgroundColor: "rgba(54, 162, 235, 0.2)",
          borderColor: "rgba(54, 162, 235, 1)",
          pointBackgroundColor: "rgba(54, 162, 235, 1)"
        }]
      },
      options: {
        responsive: true,
        scales: {
          r: {
            angleLines: { color: "#ddd" },
            suggestedMin: 0,
            suggestedMax: 100,
            ticks: { stepSize: 10 }
          }
        }
      }
    })
  }
}
