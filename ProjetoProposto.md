# Projeto BI — Vendas Varejo

Projeto de prática para quem está começando em BI. Você vai receber 4 planilhas
Excel "cruas" (como se tivessem sido exportadas de um sistema de vendas),
importá-las para um banco SQLite, modelar os dados e construir um dashboard
no Power BI.

## O cenário

Você é o analista de BI de uma rede de varejo com 6 lojas (5 físicas em
regiões diferentes do Brasil + 1 e-commerce). A empresa quer entender como
estão as vendas de 2024 e 2025: quais categorias vendem mais, quais lojas
performam melhor, quem são os melhores clientes e como andam os descontos e
devoluções.

## Os dados

Pasta `dados_excel/` (planilhas) e `dados_csv/` (mesmos dados já convertidos
para CSV, prontos para importar):

| Arquivo | O que é | Linhas | Chave |
|---|---|---|---|
| `lojas` | Cadastro das lojas | 6 | `loja_id` |
| `produtos` | Catálogo de produtos | 35 | `produto_id` |
| `clientes` | Cadastro de clientes | 150 | `cliente_id` |
| `vendas` | Pedidos de venda (2024–2025) | 4.200 | `pedido_id` |

`vendas` é a tabela fato: cada linha é um item vendido em um pedido, e
se conecta às outras três por `loja_id`, `produto_id` e `cliente_id`. Isso é
um **esquema estrela** (star schema) — o padrão mais comum em BI. Vale a pena
entender esse conceito antes de começar; é a base de quase todo modelo de
dados em Power BI. (Os nomes não têm mais prefixo `dim_`/`fato_` nos
arquivos, mas vale saber que `vendas` é a fato e as outras três são
dimensões — é assim que se fala no mercado.)

Colunas de `vendas` que merecem atenção:
- `preco_unitario_venda`: preço do produto no momento da venda.
- `percentual_desconto`: desconto aplicado (0, 0.05, 0.10...). O valor
  faturado é `quantidade * preco_unitario_venda * (1 - percentual_desconto)`.
- `status_pedido`: `Concluído`, `Cancelado` ou `Devolvido`. Pedidos
  cancelados/devolvidos normalmente **não** devem entrar no faturamento —
  isso é intencional, é parte do exercício perceber e tratar isso.

Os dados são sintéticos (gerados por script), mas realistas o suficiente
para um projeto de portfólio.

## Passo a passo

### 1. Instalar as ferramentas
- [DBeaver Community](https://dbeaver.io/download/) (gratuito) — para criar
  o banco SQLite e importar os dados.
- [Power BI Desktop](https://powerbi.microsoft.com/desktop/) (gratuito,
  Windows) — para os dashboards.

### 2. As planilhas já estão convertidas em CSV
Os arquivos de `dados_csv/` (`lojas.csv`, `produtos.csv`, `clientes.csv`,
`vendas.csv`) são a mesma informação de `dados_excel/`, só que em CSV — que é
o formato que o DBeaver importa mais facilmente. Se quiser praticar esse
passo você mesmo, pode abrir os `.xlsx` no Excel e usar **Arquivo > Salvar
Como > CSV (separado por vírgulas)** — é uma tarefa comum no dia a dia de um
analista.

### 3. Criar o banco SQLite no DBeaver
1. No DBeaver: `Database > New Database Connection` → escolha **SQLite**.
   Se pedir para baixar o driver JDBC, aceite.
2. No campo do arquivo, aponte para um caminho novo, por exemplo
   `banco/vendas.db` (crie a pasta `banco/` antes) — o DBeaver cria o
   arquivo do banco na hora de conectar.
3. Com a conexão aberta, clique com o botão direito no banco (no
   **Database Navigator**) → **Import Data** (também aparece como
   "Data Transfer" dependendo da versão).
4. Escolha **CSV** como origem e selecione `vendas.csv`. No assistente,
   confira o nome da tabela de destino (`vendas`) e os tipos de coluna
   sugeridos — ajuste números para `INTEGER`/`REAL` e mantenha a data como
   texto no formato `AAAA-MM-DD` (o SQLite não tem um tipo de data rígido).
5. Repita o import para `lojas.csv`, `produtos.csv` e `clientes.csv`.
6. Confira o resultado num editor SQL (`SQL Editor > New SQL Script`):
   ```sql
   SELECT * FROM vendas LIMIT 10;
   ```

Se quiser um desafio extra: em vez de deixar o assistente criar as tabelas
sozinho, crie você mesmo as tabelas com `CREATE TABLE` (tipos e chaves
primárias corretos) antes de importar os dados — no DBeaver dá pra fazer
isso direto num SQL Editor, antes do passo 3.

### 4. Conectar o Power BI ao SQLite
Power BI Desktop tem conector nativo:
`Obter Dados > Banco de Dados > Banco de Dados SQLite` → aponte para o
arquivo `vendas.db`. Importe as 4 tabelas.

(Se esse conector não aparecer na sua versão, é possível usar `Obter Dados >
ODBC` com o driver ODBC do SQLite — mas tente primeiro o conector nativo,
é mais simples.)

### 5. Modelar os dados
Na visão **Modelo** do Power BI:
- Confirme que existem relacionamentos entre `vendas` e as 3 tabelas de
  dimensão (loja_id, produto_id, cliente_id). O Power BI costuma detectar
  sozinho, mas vale conferir se a cardinalidade está "um para muitos" (1
  dimensão → N vendas).
- Crie uma tabela calendário (`Nova Tabela` com `CALENDAR()` ou
  `CALENDARAUTO()` em DAX) e relacione com `data_pedido`. Isso é o padrão de
  mercado para analisar por mês/trimestre/ano em vez de usar a coluna de
  data direto da fato.

### 6. Dashboard — sugestão de páginas e visuais

**Página 1 — Visão Geral**
- Cartões (KPIs): Faturamento Total, Ticket Médio, Quantidade Vendida, Taxa
  de Cancelamento/Devolução.
- Gráfico de linhas: Faturamento Total por mês (2024 vs 2025).
- Gráfico de barras: Faturamento por Categoria de produto.
- Mapa ou barras: Faturamento por Estado/Região.
- Segmentadores (slicers): Ano, Região, Categoria.

**Página 2 — Produtos**
- Top 10 produtos por faturamento (tabela ou barras horizontais).
- Faturamento por Categoria x Subcategoria (matriz ou treemap).
- Dispersão: custo x preço x quantidade vendida (opcional, mais avançado).

**Página 3 — Clientes e Lojas**
- Ranking de lojas por faturamento.
- Faturamento por segmento de cliente (Pessoa Física / Pequena Empresa /
  Corporativo).
- Top 10 clientes por faturamento.

**Página 4 (desafio) — Qualidade dos Pedidos**
- Faturamento perdido em cancelamentos/devoluções (uma medida separada,
  somando os pedidos com esse status ao invés de excluí-los).
- Formas de pagamento mais usadas.

### 7. Perguntas de negócio para responder no dashboard
Escreva as respostas (pode ser num bloco de texto no próprio Power BI ou num
arquivo à parte):
1. Qual região teve o maior crescimento de faturamento de 2024 para 2025?
2. Quais 3 categorias de produto concentram a maior parte do faturamento?
3. Existe alguma loja com taxa de cancelamento/devolução muito acima das
   outras?
4. O segmento "Corporativo" tem ticket médio maior que "Pessoa Física"?
5. Qual forma de pagamento é mais usada, e isso varia por região?

## Dicas gerais
- Prefira sempre criar uma **medida DAX** a usar uma coluna calculada quando
  o cálculo envolver agregação (soma, contagem, etc.) — é a prática padrão
  de mercado e o dashboard fica muito mais rápido.
- Nomeie os visuais e organize por página — um dashboard bagunçado conta
  pior a história do que os números em si.
- Não se preocupe em deixar bonito na primeira tentativa. Primeiro faça
  funcionar (dados certos, números batendo), depois refine o visual.

## Arquivos deste projeto
- `dados_excel/` — as 4 planilhas de origem, em Excel.
- `dados_csv/` — as mesmas 4 tabelas, já convertidas para CSV (use estas
  para importar no DBeaver).
