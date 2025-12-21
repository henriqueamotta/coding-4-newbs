import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="chatbot"
export default class extends Controller {
  static targets = ["window", "icon"]

  connect() {
    console.log("Chat Widget conectado 🤖")
  }

  toggle() {
    // 1. Alterna a visibilidade da janela (remove/adiciona a classe d-none)
    this.windowTarget.classList.toggle("d-none")

    // 2. Verifica se está fechado para trocar o ícone
    const isClosed = this.windowTarget.classList.contains("d-none")

    if (isClosed) {
      // Se fechou: volta para o ícone de Robô
      this.iconTarget.classList.replace("fa-times", "fa-robot")
    } else {
      // Se abriu: muda para o ícone de X (fechar)
      this.iconTarget.classList.replace("fa-robot", "fa-times")

      // Pequeno delay para focar no input (UX)
      setTimeout(() => {
        const input = this.windowTarget.querySelector("input, textarea")
        if (input) input.focus()
      }, 100)
    }
  }
}
