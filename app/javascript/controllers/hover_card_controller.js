import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["card"]

  connect() {
    // Garante que o balão comece escondido ou na posição padrão
    console.log("Hover Card conectado 🐭")
  }

  follow(event) {
    // Pega a posição do mouse na tela
    const x = event.clientX
    const y = event.clientY

    const card = this.cardTarget

    card.style.position = "fixed"

    // POSIÇÃO X: Centraliza o balão no mouse
    card.style.left = `${x}px`

    // POSIÇÃO Y: Coloca o balão ACIMA do mouse
    // O -20 serve para dar um respiro e alinhar a ponta da seta com o cursor
    card.style.top = `${y - 20}px`

    // translateX(-50%) -> Centraliza horizontalmente
    // translateY(-100%) -> Puxa o balão todo para cima, fazendo o 'top' ser a base dele
    card.style.transform = "translateX(-50%) translateY(-100%)"
  }

  reset() {
    // Quando tirar o mouse, volta para a posição original do CSS (em cima da cabeça)
    const card = this.cardTarget
    card.style.position = "absolute"
    card.style.top = "80px" // Mesmo valor do CSS
    card.style.left = "50%"
    card.style.transform = "translateX(-50%)"
  }
}
