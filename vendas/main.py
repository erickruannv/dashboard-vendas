# Trabalho de Banco de Dados
# Dashboard de vendas 

import streamlit as st
import pandas as pd
import plotly.express as px
import psycopg2

st.set_page_config(page_title="Dashboard de Vendas", page_icon="🛒", layout="wide")

st.title("Dashboard de Vendas")
st.caption("Sistema de controle de vendas - Jan a Jun 2025")

conn = psycopg2.connect(
    host="localhost",
    database="Dashboardapp",
    user="postgres",
    password="root"
)

# busca os dados com SQL (JOIN entre as 3 tabelas)
query = """
    SELECT
        c.nome AS cliente,
        p.nome AS produto,
        p.categoria,
        pe.quantidade,
        pe.valor_total AS valor,
        TO_CHAR(pe.data_pedido, 'TMMonth') AS mes
    FROM pedidos pe
    JOIN clientes c ON pe.cliente_id = c.id
    JOIN produtos p ON pe.produto_id = p.id
"""

df = pd.read_sql(query, conn)
conn.close()

# filtros na barra lateral
st.sidebar.header("Filtros")
categoria = st.sidebar.selectbox("Categoria", ["Todas"] + sorted(df["categoria"].unique().tolist()))
mes = st.sidebar.selectbox("Mês", ["Todos"] + df["mes"].unique().tolist())

if categoria != "Todas":
    df = df[df["categoria"] == categoria]

if mes != "Todos":
    df = df[df["mes"] == mes]

st.markdown("---")

# KPIs
col1, col2, col3 = st.columns(3)
col1.metric("Total de Vendas", f"R$ {df['valor'].sum():,.0f}".replace(",", "."))
col2.metric("Total de Pedidos", len(df))
col3.metric("Ticket Médio", f"R$ {int(df['valor'].mean()) if len(df) > 0 else 0}")

st.markdown("---")

# grafico de barras por mes
st.subheader("Vendas por Mês")
vendas_mes = df.groupby("mes")["valor"].sum().reset_index()
fig1 = px.bar(vendas_mes, x="mes", y="valor", labels={"mes": "Mês", "valor": "Total (R$)"})
st.plotly_chart(fig1, use_container_width=True)

# grafico de pizza por categoria
st.subheader("Vendas por Categoria")
vendas_cat = df.groupby("categoria")["valor"].sum().reset_index()
fig2 = px.pie(vendas_cat, names="categoria", values="valor")
st.plotly_chart(fig2, use_container_width=True)

# grafico top 5 produtos
st.subheader("Produtos Mais Vendidos")
top5 = df.groupby("produto")["quantidade"].sum().reset_index().sort_values("quantidade", ascending=False).head(5)
fig3 = px.bar(top5, x="produto", y="quantidade", labels={"produto": "Produto", "quantidade": "Qtd vendida"})
st.plotly_chart(fig3, use_container_width=True)

st.markdown("---")

# tabela de pedidos
st.subheader("Tabela de Pedidos")
st.dataframe(df, use_container_width=True)