# Dashboard de Vendas

**Aluno:** Erick Ruan Nunes Vieira  
**Disciplina:** Banco de Dados — 3º Período Engenharia de Software  

---

## Sobre o sistema

Sistema de controle de vendas de um e-commerce. Registra pedidos de clientes com informações de produto, categoria, quantidade e valor no período de janeiro a junho de 2025.

---

## Tecnologias

- PostgreSQL (banco de dados)
- Python + Streamlit (dashboard)
- Plotly (gráficos)

---

## Como rodar

```bash
python -m pip install streamlit plotly pandas psycopg2-binary
python -m streamlit run main.py
```

---

## Tabelas

```sql
CREATE TABLE clientes (
    id     SERIAL PRIMARY KEY,
    nome   VARCHAR(100),
    cidade VARCHAR(80),
    email  VARCHAR(100)
);

CREATE TABLE produtos (
    id        SERIAL PRIMARY KEY,
    nome      VARCHAR(100),
    categoria VARCHAR(50),
    preco     DECIMAL(10,2)
);

CREATE TABLE pedidos (
    id          SERIAL PRIMARY KEY,
    cliente_id  INT REFERENCES clientes(id),
    produto_id  INT REFERENCES produtos(id),
    quantidade  INT,
    valor_total DECIMAL(10,2),
    data_pedido DATE
);
```

---

## Consultas SQL

```sql
-- Total de vendas, ticket médio e pedidos
SELECT COUNT(*) AS total_pedidos,
       SUM(valor_total) AS total_vendas,
       AVG(valor_total) AS ticket_medio
FROM pedidos;

-- Vendas por mês
SELECT TO_CHAR(data_pedido, 'TMMonth') AS mes,
       SUM(valor_total) AS receita
FROM pedidos
GROUP BY mes
ORDER BY MIN(data_pedido) ASC;

-- Vendas por categoria
SELECT p.categoria, SUM(pe.valor_total) AS total
FROM pedidos pe
JOIN produtos p ON pe.produto_id = p.id
GROUP BY p.categoria
ORDER BY total DESC;

-- Top 5 produtos mais vendidos
SELECT p.nome, SUM(pe.quantidade) AS total_vendido
FROM pedidos pe
JOIN produtos p ON pe.produto_id = p.id
GROUP BY p.nome
ORDER BY total_vendido DESC
LIMIT 5;
```

## Print do Dashboard

<img width="1568" height="751" alt="image" src="https://github.com/user-attachments/assets/043e6363-0674-4f00-b2fc-c78908aa9a07" />

<img width="1568" height="753" alt="image" src="https://github.com/user-attachments/assets/0e44fc4b-0eb0-4d8c-b8b2-1802db2036b2" />

<img width="1568" height="755" alt="image" src="https://github.com/user-attachments/assets/736d71b6-00f6-4ac2-8597-5a678c79bc28" />


---

## Arquivos

```
├── main.py      ← dashboard
├── banco.sql    ← tabelas e dados
└── README.md
```
