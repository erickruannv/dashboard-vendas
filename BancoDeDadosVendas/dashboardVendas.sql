--  1. CRIAÇÃO DAS TABELAS

CREATE TABLE clientes (
    id      SERIAL PRIMARY KEY,
    nome    VARCHAR(100) NOT NULL,
    cidade  VARCHAR(80)  NOT NULL,
    email   VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE produtos (
    id        SERIAL PRIMARY KEY,
    nome      VARCHAR(100)  NOT NULL,
    categoria VARCHAR(50)   NOT NULL,
    preco     DECIMAL(10,2) NOT NULL
);

CREATE TABLE pedidos (
    id          SERIAL PRIMARY KEY,
    cliente_id  INT REFERENCES clientes(id),
    produto_id  INT REFERENCES produtos(id),
    quantidade  INT           NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    data_pedido DATE          NOT NULL
);


--  2. INSERÇÃO DE DADOS

INSERT INTO clientes (nome, cidade, email) VALUES
    ('Ana Silva',        'São Paulo',    'ana@email.com'),
    ('Bruno Costa',      'Teresina',     'bruno@email.com'),
    ('Carla Mendes',     'Fortaleza',    'carla@email.com'),
    ('Diego Lima',       'Recife',       'diego@email.com'),
    ('Eva Rocha',        'Brasília',     'eva@email.com'),
    ('Fabio Nunes',      'Teresina',     'fabio@email.com'),
    ('Gabi Souza',       'São Paulo',    'gabi@email.com'),
    ('Hugo Pinto',       'Curitiba',     'hugo@email.com'),
    ('Iris Dias',        'Salvador',     'iris@email.com'),
    ('Joao Melo',        'Manaus',       'joao@email.com'),
    ('Katia Alves',      'Teresina',     'katia@email.com'),
    ('Lucas Ferro',      'Belo Horizonte','lucas@email.com'),
    ('Mariana Luz',      'Fortaleza',    'mariana@email.com'),
    ('Nathan Cruz',      'Rio de Janeiro','nathan@email.com'),
    ('Olga Freitas',     'Porto Alegre', 'olga@email.com');

INSERT INTO produtos (nome, categoria, preco) VALUES
    ('Notebook Dell',       'Eletronicos', 3200.00),
    ('Fone Bluetooth',      'Eletronicos',  260.00),
    ('Tablet Samsung',      'Eletronicos', 1800.00),
    ('Smartphone Motorola', 'Eletronicos', 1500.00),
    ('Camiseta Nike',       'Roupas',        70.00),
    ('Tenis Adidas',        'Roupas',       380.00),
    ('Cesta Basica',        'Alimentos',     90.00),
    ('Whey Protein',        'Alimentos',    140.00),
    ('Clean Code',          'Livros',        95.00),
    ('Design Patterns',     'Livros',        95.00),
    ('Arquitetura Limpa',   'Livros',       110.00);

INSERT INTO pedidos (cliente_id, produto_id, quantidade, valor_total, data_pedido) VALUES
    (1,  1, 1, 3200.00, '2025-01-05'),
    (2,  5, 3,  210.00, '2025-01-12'),
    (3,  7, 2,  180.00, '2025-01-20'),
    (4,  9, 1,   95.00, '2025-01-28'),
    (5,  2, 2,  520.00, '2025-02-03'),
    (6,  6, 1,  380.00, '2025-02-10'),
    (7,  1, 1, 3200.00, '2025-02-18'),
    (8,  8, 3,  420.00, '2025-02-25'),
    (9, 10, 2,  190.00, '2025-03-04'),
    (10, 3, 1, 1800.00, '2025-03-11'),
    (11, 5, 5,  350.00, '2025-03-19'),
    (12, 2, 1,  260.00, '2025-03-27'),
    (13, 7, 4,  360.00, '2025-04-02'),
    (14, 4, 1, 1500.00, '2025-04-09'),
    (15, 9, 3,  285.00, '2025-04-16'),
    (1,  6, 2,  760.00, '2025-04-23'),
    (2,  1, 1, 3200.00, '2025-05-01'),
    (3,  8, 2,  280.00, '2025-05-08'),
    (4, 11, 4,  440.00, '2025-05-15'),
    (5,  5, 2,  140.00, '2025-05-22'),
    (6,  3, 2, 3600.00, '2025-06-03'),
    (7,  4, 3, 4500.00, '2025-06-10'),
    (8,  6, 1,  380.00, '2025-06-17'),
    (9,  7, 6,  540.00, '2025-06-24'),
    (10,10, 2,  190.00, '2025-06-30');


--  3. CONSULTAS SQL — KPIs DO DASHBOARD

SELECT
    COUNT(*)                        AS total_pedidos,
    SUM(valor_total)                AS total_vendas,
    ROUND(AVG(valor_total), 2)      AS ticket_medio,
    MIN(valor_total)                AS menor_pedido,
    MAX(valor_total)                AS maior_pedido
FROM pedidos;

SELECT
    TO_CHAR(data_pedido, 'MM/YYYY')  AS mes,
    SUM(valor_total)                 AS receita_mensal,
    COUNT(*)                         AS qtd_pedidos
FROM pedidos
GROUP BY TO_CHAR(data_pedido, 'MM/YYYY')
ORDER BY MIN(data_pedido) ASC;

SELECT
    pr.categoria,
    COUNT(p.id)                     AS qtd_pedidos,
    SUM(p.valor_total)              AS total_vendas,
    ROUND(AVG(p.valor_total), 2)    AS ticket_medio
FROM pedidos p
JOIN produtos pr ON p.produto_id = pr.id
GROUP BY pr.categoria
ORDER BY total_vendas DESC;

SELECT
    pr.nome                         AS produto,
    pr.categoria,
    SUM(p.quantidade)               AS unidades_vendidas,
    SUM(p.valor_total)              AS receita_gerada
FROM pedidos p
JOIN produtos pr ON p.produto_id = pr.id
GROUP BY pr.nome, pr.categoria
ORDER BY unidades_vendidas DESC
LIMIT 5;

SELECT
    cl.nome                         AS cliente,
    cl.cidade,
    COUNT(p.id)                     AS total_pedidos,
    SUM(p.valor_total)              AS total_gasto
FROM pedidos p
JOIN clientes cl ON p.cliente_id = cl.id
GROUP BY cl.nome, cl.cidade
ORDER BY total_gasto DESC
LIMIT 5;

SELECT
    cl.nome,
    SUM(p.valor_total) AS total_gasto
FROM pedidos p
JOIN clientes cl ON p.cliente_id = cl.id
GROUP BY cl.nome
HAVING SUM(p.valor_total) > (
    SELECT AVG(total) FROM (
        SELECT SUM(valor_total) AS total
        FROM pedidos
        GROUP BY cliente_id
    ) AS sub
)
ORDER BY total_gasto DESC;

SELECT
    p.id                            AS pedido,
    cl.nome                         AS cliente,
    pr.nome                         AS produto,
    pr.categoria,
    p.quantidade,
    p.valor_total,
    p.data_pedido
FROM pedidos p
JOIN clientes cl ON p.cliente_id = cl.id
JOIN produtos pr ON p.produto_id  = pr.id
WHERE p.valor_total > 500
ORDER BY p.valor_total DESC;