# 🍔 GestorLanchonete

Sistema de gestão para lanchonetes / snack bars. Permite gerenciar o cardápio (sanduíches e ingredientes), abrir e fechar pedidos com regras de desconto e promoção, autenticar usuários por perfil de acesso e acompanhar as vendas por meio de relatórios.

O projeto é composto por três aplicações mantidas neste mesmo repositório:

- **API (Horse)** — servidor REST em console que expõe todos os endpoints e acessa o banco de dados.
- **Desktop (FMX)** — aplicação principal de balcão: cadastros, pedidos, pagamento e relatórios.
- **Mobile (FMX / Android)** — aplicativo do garçom para lançamento de pedidos. *Em desenvolvimento.*

---

## 📑 Sumário

- [1. Instalação e execução](#1-instalação-e-execução)
- [2. Escolhas técnicas e de design](#2-escolhas-técnicas-e-de-design)
- [3. Desafios e considerações](#3-desafios-e-considerações)
- [4. Melhorias — o cenário perfeito](#4-melhorias--o-cenário-perfeito)

---

## 1. Instalação e execução

A aplicação não exige instalação. Basta clonar ou baixar o repositório e executar os arquivos já compilados.

### Pré-requisitos

- Windows
- O banco de dados SQLite já acompanha o projeto na pasta `data/`, com os dados iniciais e o usuário administrador.
- Para compilar o projeto pelo Delphi, é necessário ter o Horse configurado no Delphi.

Caso o Horse não esteja instalado, a biblioteca está incluída no próprio repositório, dentro da pasta `Libs\Horse`.

Adicione os seguintes caminhos ao **Search Path** do Delphi:

```
PDVLanchonete\Libs\Horse\horse-master\src
PDVLanchonete\Libs\Horse\jhonson-master\src
```

### Execução

1. **Inicie a API primeiro.** Execute o `ApiBackendServer` e mantenha-o aberto enquanto utiliza o sistema.
2. **Inicie a aplicação desktop.** Com a API no ar, execute o `GestorLanchonete`.
3. **Faça login** com o usuário administrador pré-cadastrado.

---

## 2. Escolhas técnicas e de design

Ao ler o desafio, a primeira ideia que surgiu foi: seria interessante se o lançamento de pedidos também pudesse funcionar no mobile.

Por isso, optei por uma arquitetura com backend desacoplado em uma API REST. Dessa forma, a mesma API pode atender tanto a aplicação desktop quanto um futuro aplicativo mobile para garçons.

As aplicações foram organizadas em camadas, separando responsabilidades:

- **Model:** entidades e estruturas de dados;
- **Infra:** acesso a banco, repositórios, estruturas genéricas, classes de configuração;
- **Service:** consome os módulos de infra e distribui para a aplicação como serviços;
- **View:** telas e interação com o usuário.

Essa divisão facilita a manutenção do projeto, melhora a organização do código e permite evoluir partes do sistema sem acoplar regras de negócio diretamente à interface.

### Backend

O backend foi desenvolvido utilizando Horse, funcionando como uma API REST em console.

A estrutura principal do backend fica na camada de infraestrutura, dividida em duas responsabilidades principais:

- **Repositories** — responsáveis pelo acesso ao banco de dados e execução das consultas.
- **HTTP Controllers** — responsáveis por registrar rotas, receber requisições, tratar parâmetros e devolver respostas HTTP.

Os repositórios herdam de uma classe genérica, permitindo reaproveitamento de operações comuns de acesso a dados.

Essa separação evita acoplamento entre HTTP e banco de dados:

- Um repositório não sabe que existe uma requisição HTTP.
- Um controller não executa SQL diretamente.
- As rotas ficam centralizadas no propagador `Infra.HTTP.Routes`.

### Fluxo de uma requisição

Exemplo: cadastro de produto via `POST /produtos`.

1. A requisição HTTP chega na API.
2. O Horse identifica a rota registrada em `TProdutoController`.
3. O controller recebe o JSON enviado.
4. O JSON é desserializado para um objeto `TProduto`.
5. O objeto é enviado ao repository responsável.
6. O repository executa o insert no banco de dados.
7. O produto é convertido novamente para JSON.
8. A API retorna a resposta HTTP ao cliente.

### Frontend

**`TNavigationController`**

Responsável pelo gerenciamento de navegação entre telas e pelo ciclo de vida dos frames da aplicação.

Sua função é centralizar a criação, exibição e destruição dos frames, evitando que as telas precisem conhecer diretamente umas às outras.

O acesso a esse controller é realizado através do `TNavigationManager`, que expõe métodos simplificados para a camada de visualização.

**`TApiManager`**

Serviço responsável pela comunicação com a API REST.

Ele atua como um ponto central para as chamadas HTTP da aplicação, distribuindo as requisições para managers específicos de cada entidade do sistema, como produtos, ingredientes, usuários e pedidos.

Essa abordagem evita duplicação de código e centraliza configurações comuns de comunicação, como serialização, tratamento de erros e configuração dos endpoints.

**`TCacheManager`**

Responsável por manter em memória os dados mais utilizados pela aplicação.

Em vez de consultar a API a cada operação, os dados são carregados através do `TApiManager` e armazenados localmente, reduzindo a quantidade de requisições e melhorando a responsividade da interface.

O cache possui um mecanismo de invalidação (`invalidate`), utilizado quando uma alteração é realizada em alguma entidade. Nesse cenário, os dados armazenados são marcados como desatualizados e uma nova consulta é realizada automaticamente na próxima solicitação.

**`TGenericCardManager`**

Responsável pelo gerenciamento do ciclo de vida dos componentes visuais criados dinamicamente durante a utilização do sistema.

Esse manager é utilizado principalmente nas telas de pedidos, onde produtos, categorias e ingredientes são representados por frames gerados em tempo de execução.

A classe centraliza operações como criação, reutilização, atualização e remoção desses componentes, reduzindo a quantidade de código repetido entre telas.

Para cada tipo de card é utilizada uma classe de configuração específica, permitindo personalizar comportamento e aparência sem alterar a lógica principal do manager.

---

## 3. Desafios e considerações

Fazer um PDV completo em apenas quatro dias foi um desafio bem interessante. Sabendo do feriado pela frente, a primeira coisa que fiz foi montar um plano simples para não me perder durante o desenvolvimento:

- **Dia 1:** Backend
- **Dia 2:** Estrutura inicial do frontend e telas de cadastro
- **Dia 3:** Fluxo completo de pedidos
- **Dia 4:** Dashboard, testes e melhorias gerais

Uma das primeiras situações que me chamou atenção foi o requisito de calcular o valor do lanche pela soma dos ingredientes.

Apesar de atender ao que foi pedido, do ponto de vista de negócio eu não vejo isso como uma regra que funciona para todos os casos. Muitas vezes o valor de venda de um produto é definido pelo estabelecimento e não apenas pelo custo dos ingredientes.

Por isso resolvi adicionar uma configuração no cadastro do produto permitindo escolher entre calcular o valor automaticamente pelos ingredientes ou informar o valor manualmente. Dessa forma o requisito continua sendo atendido, mas o sistema fica mais flexível.

Outra decisão que tomei para ganhar tempo foi utilizar uma única tela para cadastro e listagem dos registros. Em um projeto maior eu provavelmente separaria melhor essas responsabilidades, mas para o contexto do desafio achei que era um bom equilíbrio entre produtividade e usabilidade.

À primeira vista a tela pode parecer um pouco confusa, mas as pessoas que testaram conseguiram utilizá-la sem dificuldades após uma breve explicação.

A parte que mais gostei de desenvolver foi o fluxo de pedidos. Como trabalho há alguns anos com sistemas de vendas e PDVs, foi uma área onde consegui aproveitar bastante da minha experiência.

### Sobre a aplicação Android

Como a comunicação é feita através da API REST, também iniciei uma versão Android da aplicação.

Atualmente já é possível realizar cadastros pelo celular apenas configurando o endereço do servidor no `TApiManager`.

O principal trabalho restante seria adaptar a tela de pedidos para um layout vertical, tornando a experiência mais adequada para smartphones.

Mesmo não sendo um requisito obrigatório do desafio, achei interessante iniciar essa estrutura para demonstrar como a arquitetura escolhida permite que desktop e mobile compartilhem o mesmo backend sem grandes alterações.

---

## 4. Melhorias — o cenário perfeito

Com mais tempo disponível, minha principal mudança seria nas telas de cadastro.

Para ganhar velocidade durante o desenvolvimento utilizei componentes mais tradicionais, como o `TListBox`, mas seguindo a mesma abordagem utilizada no fluxo de pedidos eu provavelmente reconstruiria essas telas utilizando frames reutilizáveis. Além de deixar a interface mais consistente, isso reduziria a quantidade de código específico de cada cadastro.

Algumas funcionalidades que também poderiam ser adicionadas com relativa facilidade à estrutura atual seriam:

- Impressão de comprovantes e vias através de um serviço de geração de bitmaps a partir de texto;
- Cadastro de imagens para produtos;
- Gerenciamento de imagens em cache para reduzir carregamentos desnecessários;
- Controle de formas de pagamento para melhorar os relatórios de vendas;
- Melhorias visuais na interface utilizando ícones, gradientes e elementos gráficos para deixar a experiência mais agradável.
- Confirmação visual para ações
- Tela de configurações e parametros do sistema 

Como a arquitetura já está separada em camadas, boa parte dessas funcionalidades poderia ser adicionada sem necessidade de grandes alterações na estrutura principal do projeto.
