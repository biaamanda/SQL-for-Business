SELECT
    YEAR(OrderDate) AS Ano,
    SUM(TotalDue) AS ReceitaAnual
FROM Sales.SalesOrderHeader
GROUP BY YEAR(OrderDate)
ORDER BY Ano;