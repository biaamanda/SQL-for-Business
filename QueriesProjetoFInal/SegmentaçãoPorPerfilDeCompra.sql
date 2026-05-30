WITH receita_clientes AS (
    SELECT
        CustomerID,
        SUM(TotalDue) AS receita
    FROM Sales.SalesOrderHeader
    GROUP BY CustomerID
)
SELECT
    CustomerID,
    receita,
    CASE
        WHEN receita > 50000 THEN 'VIP'
        WHEN receita > 20000 THEN 'Alto Valor'
        ELSE 'Comum'
    END AS categoria_cliente
FROM receita_clientes
ORDER BY receita DESC;