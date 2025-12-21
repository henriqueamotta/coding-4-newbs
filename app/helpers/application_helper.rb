module ApplicationHelper
  def markdown(text)
    # Opções de como o HTML será gerado
    options = {
      filter_html:     true,   # Não deixa o usuário injetar HTML malicioso
      hard_wrap:       true,   # Quebra de linha vira <br>
      link_attributes: { rel: 'nofollow', target: "_blank" }, # Links abrem em nova aba
      space_after_headers: true,
      fenced_code_blocks: true # Importante para os blocos de código (```)
    }

    # Extensões do Markdown
    extensions = {
      autolink:           true,
      superscript:        true,
      disable_indented_code_blocks: true
    }

    # Cria o renderizador
    renderer = Redcarpet::Render::HTML.new(options)
    markdown = Redcarpet::Markdown.new(renderer, extensions)

    # Converte o texto e diz pro Rails que é seguro (.html_safe)
    markdown.render(text).html_safe
  end
end
