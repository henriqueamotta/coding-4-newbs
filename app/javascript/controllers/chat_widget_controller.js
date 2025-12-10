import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["window", "icon"]

  connect() {
    console.log("Chat Widget conectado 🤖")
  }

  toggle() {
    // Alterna a visibilidade da janela
    this.windowTarget.classList.toggle("d-none")

    // Alterna o ícone (De 'comentário' para 'X')
    if (this.windowTarget.classList.contains("d-none")) {
      this.iconTarget.classList.replace("fa-times", "fa-robot")
    } else {
      this.iconTarget.classList.replace("fa-robot", "fa-times")
      // Foca no input quando abrir (UX)
      const input = this.windowTarget.querySelector("input")
      if (input) input.focus()
    }
  }
}
