# 📊 Projeto BI — Vendas Varejo

Projeto de portfólio que simula o trabalho de um analista de BI numa rede de varejo com 6 lojas (5 físicas em regiões diferentes do Brasil + 1 e-commerce). O objetivo foi ir do dado bruto (planilhas Excel) até um dashboard interativo no Power BI, passando por modelagem relacional, SQL e DAX.

## 🎯 O cenário

A empresa quer entender: quais categorias vendem mais, quais lojas performam melhor, quem são os melhores clientes, e como andam os descontos e devoluções.

## 🛠️ Stack e fluxo do projeto

`Excel/CSV` → `SQLite` (modelagem + queries de validação) → `Power BI` (ODBC + DAX + dashboard)

1. **Dados de origem**: 4 arquivos (planilhas/CSV) simulando exportações de um sistema de vendas — `lojas`, `produtos`, `clientes`, `vendas` (4.200 pedidos).
2. **Modelagem**: banco relacional em SQLite, seguindo **esquema estrela** — `vendas` como tabela fato, `lojas`/`produtos`/`clientes` como dimensões, com chaves estrangeiras e integridade referencial validada.
3. **Validação em SQL**: todas as métricas do dashboard foram primeiro calculadas e validadas em SQL, antes de serem replicadas como medidas DAX — garantindo que os números do Power BI batessem com uma fonte independente.
4. **Conexão**: Power BI ↔ SQLite via driver ODBC (não há conector nativo).
5. **Modelo no Power BI**: tabela calendário dedicada (`CALENDAR()`) relacionada à data de pedido, para permitir análises por mês/trimestre/ano.
6. **Dashboard**: 4 páginas — Visão Geral, Produtos, Clientes e Lojas, Devoluções e Pagamento.

## 📐 Decisões de modelagem

- **Filtro padrão `status_pedido = 'Concluído'`**: a maioria das métricas de faturamento/volume só considera pedidos concluídos, já que pedidos cancelados/devolvidos não representam receita real. Onde esse padrão não foi seguido (ex: "forma de pagamento mais usada", que considera todos os status), isso está documentado explicitamente no próprio dashboard.
- **Preço histórico na fato**: `vendas.preco_unitario_venda` foi mantido separado de `produtos.preco_unitario`, preservando o preço praticado no momento da venda (que pode diferir do preço de catálogo atual).
- **Região da loja vs. região do cliente**: análises geográficas usam a região onde a *loja* está localizada, não a região do cliente — escolha feita para manter consistência com o mapa e evitar atribuir vendas do e-commerce a regiões sem operação física.

## 🐛 Bugs identificados e corrigidos ao longo do projeto

Alguns problemas técnicos reais surgiram durante o desenvolvimento — documentá-los aqui porque mostram o processo de depuração, não só o resultado final:

- **Divisão inteira no SQLite**: `100 * SUM(...) / COUNT(*)` truncava o resultado antes de arredondar, distorcendo o ranking de taxa de devolução por categoria. Corrigido forçando ponto flutuante (`100.0 * ...`).
- **Ordenação de eixo temporal**: o gráfico de faturamento por mês estava ordenado pelo valor (decrescente) em vez de cronologicamente, fazendo a série temporal parecer uma queda constante quando na verdade era volátil. Corrigido com uma coluna auxiliar de ordenação (`AnoMesNum`) e "Ordenar por Coluna".
- **Geocodificação por região não reconhecida**: o Bing Maps (usado pelo visual de mapa do Power BI) não reconhece bem "região" nem "estado" brasileiro isolado. Resolvido concatenando o nome do país (`"São Paulo, Brasil"`) numa coluna auxiliar.

## 📈 Principais insights

- O faturamento total no período foi de **R$ 2,92 Mi**, com ticket médio de **R$ 741,82** sobre 8.157 unidades vendidas em pedidos concluídos.
- A taxa de devolução geral é de **6,33%**, representando cerca de R$ 188,9 Mil em faturamento perdido — proporção relativamente baixa e consistente entre as métricas de pedidos e de valor.
- **Vestuário, Eletrônicos e Esporte** concentram a maior parte do faturamento por categoria.
- A **região Sul** teve o maior crescimento de faturamento entre 2024 e 2025 (+9,19%), enquanto o **Nordeste** apresentou queda expressiva e consistente (-28,66%, presente em 10 dos 12 meses — não um evento isolado).
- A **Loja Sul POA** tem a maior taxa de devolução (8,15%), quase o dobro da Loja Centro SP (4,40%).
- O segmento **Corporativo tem o menor ticket médio** (R$ 708,67) entre os três segmentos de cliente — Pequena Empresa lidera (R$ 764,28).
- A forma de pagamento mais usada é bem distribuída entre as 5 opções (19-21% cada), com pouca variação regional — a exceção é o Boleto, mais usado no Sul (23,9%) e menos no Nordeste (18,3%).

## ⚠️ Nota sobre os dados

Os dados são sintéticos (gerados por script), realistas o suficiente para simular um projeto de portfólio, mas sem uma causa de negócio real por trás de padrões como a queda no Nordeste ou a maior taxa de devolução no Sul. Os padrões identificados são estatisticamente válidos nos dados, mesmo sem uma explicação causal real associada a eles.

## 🗂️ Estrutura do dashboard

- **Página 1 — Visão Geral**: KPIs principais, faturamento por mês, mapa por região, faturamento por categoria, crescimento 2024→2025, e callouts com as principais respostas de negócio.
- **Página 2 — Produtos**: Top 10 produtos por faturamento, faturamento por categoria x produto, dispersão custo x preço x volume de vendas.
- **Página 3 — Clientes e Lojas**: faturamento por segmento de cliente, ranking de lojas, top 10 clientes por faturamento.
- **Página 4 — Devoluções e Pagamento**: faturamento perdido em cancelamentos/devoluções, formas de pagamento mais usadas (geral e por região).
