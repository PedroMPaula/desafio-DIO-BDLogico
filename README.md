# 🛒 E-Commerce — Projeto Lógico de Banco de Dados

Projeto desenvolvido como parte do desafio da DIO (Digital Innovation One), com foco em modelagem lógica de banco de dados relacional para um cenário de e-commerce.

---

## 📌 Descrição do Projeto

O banco de dados `ecommerce` representa um sistema de vendas online com suporte a clientes (PF e PJ), produtos, pedidos, fornecedores, vendedores, estoques, pagamentos e entregas.

---

## 🗂️ Esquema Lógico

### Tabelas e Relacionamentos

| Tabela | Descrição |
|---|---|
| `clients` | Clientes PF (CPF) ou PJ (CNPJ) — nunca os dois |
| `product` | Catálogo de produtos com categoria e avaliação |
| `orders` | Pedidos com status, frete, status de entrega e rastreio |
| `payments` | Formas de pagamento por cliente (múltiplas permitidas) |
| `productStorage` | Estoques físicos com localização e quantidade |
| `storageLocation` | Relaciona produtos a estoques (N:M) |
| `supplier` | Fornecedores com CNPJ |
| `productSupplier` | Relaciona produtos a fornecedores com quantidade (N:M) |
| `seller` | Vendedores (PF ou PJ) |
| `productSeller` | Relaciona produtos a vendedores com quantidade (N:M) |
| `productOrder` | Itens de cada pedido com quantidade e disponibilidade (N:M) |

---

## 🔧 Refinamentos Aplicados

### 1. Cliente PJ e PF
A tabela `clients` possui os campos `CPF` (Pessoa Física) e `CNPJ` (Pessoa Jurídica) com uma constraint `CHECK` que garante que apenas um deles pode estar preenchido por registro:

```sql
constraint chk_pf_or_pj check (
    (CPF is not null and CNPJ is null) or
    (CPF is null and CNPJ is not null)
)
```

### 2. Múltiplas Formas de Pagamento
A tabela `payments` utiliza chave primária composta `(idClient, idPayment)`, permitindo que cada cliente cadastre quantas formas de pagamento desejar. Os tipos suportados são: `Boleto`, `Cartão`, `Pix` e `Dois cartões`.

### 3. Entrega com Status e Rastreio
A tabela `orders` foi expandida com dois campos:
- `deliveryStatus`: enum com os valores `Aguardando`, `Despachado`, `Em trânsito`, `Entregue`, `Devolvido`
- `trackingCode`: código alfanumérico de rastreamento (nullable, pois pode ainda não ter sido gerado)

---

## 📊 Queries SQL

O projeto contém 12 queries que cobrem todos os requisitos solicitados:

| # | Pergunta / Objetivo | Cláusulas |
|---|---|---|
| 1 | Quantos pedidos foram feitos por cada cliente? | SELECT, GROUP BY, ORDER BY, LEFT JOIN |
| 2 | Algum vendedor também é fornecedor? | SELECT, INNER JOIN (CNPJ cruzado) |
| 3 | Relação de produtos, fornecedores e estoques | SELECT, INNER JOIN múltiplos |
| 4 | Nomes dos fornecedores e seus produtos | SELECT, INNER JOIN, ORDER BY |
| 5 | Pedidos confirmados com frete acima da média | SELECT, WHERE, subquery AVG |
| 6 | Valor total estimado por pedido (atributo derivado) | SELECT, expressão derivada com SUM |
| 7 | Clientes com mais de 1 forma de pagamento | GROUP BY, HAVING, GROUP_CONCAT |
| 8 | Fornecedores que fornecem mais de 1 produto | GROUP BY, HAVING |
| 9 | Produtos em estoque com avaliação > 4.5 | SELECT, WHERE, INNER JOIN |
| 10 | Pedidos com rastreio e status (visão completa) | JOIN complexo, COALESCE, CASE |
| 11 | Ranking de produtos mais pedidos | GROUP BY, ORDER BY, COUNT DISTINCT |
| 12 | Resumo PF vs PJ: pedidos e gastos | CASE, GROUP BY, LEFT JOIN |

---

## 🚀 Como Executar

1. Clone o repositório:
```bash
git clone https://github.com/seu-usuario/ecommerce-db.git
```

2. Acesse o MySQL:
```bash
mysql -u root -p
```

3. Execute o script:
```bash
source ecommerce_project.sql;
```

Ou via linha de comando:
```bash
mysql -u root -p < ecommerce_project.sql
```

---

## 🛠️ Tecnologias

- MySQL 8.0+
- SQL (DDL + DML + DQL)

---

## 📁 Estrutura do Repositório

```
ecommerce-db/
│
├── ecommerce_project.sql   # Script completo (DDL + INSERT + Queries)
└── README.md               # Documentação do projeto
```

---

## 👤 Autor

Desenvolvido como desafio de projeto — DIO Bootcamp.
