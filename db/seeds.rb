# db/seeds.rb

require "open-uri"

puts "🧹 Limpando banco de dados..."
# Ordem importante para não quebrar chaves estrangeiras
Article.destroy_all
Term.destroy_all
User.destroy_all
puts "**********************"

# 1. Criar Usuários
puts "👤 Criando Usuários..."
# Admin
User.create!(email: 'admin@admin.com', password: 'coding4newbs', admin: true)
# Usuário comum
User.create!(email: 'user@user.com', password: '123123')
puts "✅ Usuários criados!"

puts "📚 Criando Conteúdo (Termos + Artigos)..."

# Definição dos dados
# NOTA: Substituímos as URLs externas por 'placehold.co' para garantir que o seed nunca quebre.
data = [
  {
    term_name: "Active Record",
    term_desc: "O Active Record é a camada do M (Model) no padrão MVC do Rails. Ele é responsável pela representação dos dados e lógica de negócios, além de realizar o mapeamento objeto-relacional (ORM).",
    articles: [
      {
        title: "CRUD na prática com Rails",
        # Imagem Verde (Success)
        image_url: "https://placehold.co/800x400/238636/ffffff/png?text=CRUD+Rails",
        filename: "crud.png",
        content: <<~MARKDOWN
          ## Introdução ao CRUD

          CRUD é o acrônimo para as quatro operações básicas em qualquer banco de dados relacional: **C**reate (Criar), **R**ead (Ler), **U**pdate (Atualizar) e **D**elete (Excluir).

          ### 1. Create (Criação)
          ```ruby
          User.create(nome: "Henrique", email: "henrique@exemplo.com")
          ```

          ### 2. Read (Leitura)
          * `User.all`: Retorna todos os usuários.
          * `User.find(1)`: Busca o usuário com ID 1.

          ### 3. Update (Atualização)
          ```ruby
          user.update(nome: "Novo Nome")
          ```

          ### 4. Delete (Exclusão)
          ```ruby
          user.destroy
          ```
        MARKDOWN
      },
      {
        title: "Validations: Garantindo a integridade",
        # Imagem Roxa (Primary)
        image_url: "https://placehold.co/800x400/8957e5/ffffff/png?text=Validations",
        filename: "validations.png",
        content: <<~MARKDOWN
          ## Por que validar?

          Validações protegem seu banco de dados de dados inválidos.

          ### Principais Validações

          **Presence**
          ```ruby
          validates :name, presence: true
          ```

          **Uniqueness**
          ```ruby
          validates :email, uniqueness: true
          ```

          **Length**
          ```ruby
          validates :password, length: { minimum: 6 }
          ```
        MARKDOWN
      }
    ]
  },
  {
    term_name: "MVC (Model-View-Controller)",
    term_desc: "Padrão de arquitetura de software que separa a aplicação em três componentes principais: Model (dados), View (interface) e Controller (interação).",
    articles: [
      {
        title: "MVC Explicado: O fluxo do Rails",
        # Imagem Dark Blue (Background)
        image_url: "https://placehold.co/800x400/0d1117/ffffff/png?text=MVC+Architecture",
        filename: "mvc.png",
        content: <<~MARKDOWN
          ## Entendendo a Arquitetura

          ### 1. O Router (O Porteiro)
          Tudo começa no `config/routes.rb`.

          ### 2. O Controller (O Gerente)
          Recebe o pedido e coordena.
          ```ruby
          def index
            @articles = Article.all
          end
          ```

          ### 3. O Model (O Especialista)
          Conversa com o banco de dados SQL.

          ### 4. A View (O Artista)
          Gera o HTML final que o usuário vê.
        MARKDOWN
      }
    ]
  },
  {
    term_name: "Gems",
    term_desc: "Gems são pacotes de código Ruby (bibliotecas) que resolvem problemas específicos.",
    articles: [
      {
        title: "Gems essenciais para projetos Rails",
        # Imagem Laranja (Warning/Highlight)
        image_url: "https://placehold.co/800x400/f0883e/ffffff/png?text=Ruby+Gems",
        filename: "gems.png",
        content: <<~MARKDOWN
          ## Não reinvente a roda

          ### Devise
          A solução padrão para autenticação.
          ```ruby
          gem 'devise'
          ```

          ### Pundit
          Para controle de acesso (Autorização).

          ### Simple Form
          Facilita a criação de formulários HTML.

          ### Rubocop
          Padronização de código.
        MARKDOWN
      }
    ]
  }
]

# Loop de Criação com Proteção contra Erros
data.each do |item|
  # Cria o Termo
  term = Term.create!(
    name: item[:term_name],
    description: item[:term_desc]
  )
  puts "   Termo criado: #{term.name}"

  # Cria os Artigos do Termo
  item[:articles].each do |art|
    article = Article.create!(
      name: art[:title],
      content: art[:content],
      term: term
    )

    # --- BLOCO DE PROTEÇÃO (TRY/CATCH) ---
    # Se a imagem falhar, o script NÃO quebra.
    begin
      puts "      📸 Baixando imagem para: #{article.name}..."
      file = URI.open(art[:image_url])
      article.photo.attach(io: file, filename: art[:filename], content_type: 'image/png')
    rescue OpenURI::HTTPError => e
      puts "      ⚠️  ERRO 404: Imagem não encontrada. O artigo foi criado sem foto."
    rescue => e
      puts "      ⚠️  ERRO GENÉRICO na imagem: #{e.message}"
    end
    # -------------------------------------

    puts "      ✅ Artigo salvo!"
  end
end

puts "**********************"
puts "🚀 Finalizado! Banco de dados pronto."
