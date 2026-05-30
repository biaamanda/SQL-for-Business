SELECT TOP 10
    p.Name AS Nome_Produto,
    SUM(d.LineTotal) AS Receita_Liquida,
    SUM(d.LineTotal) - SUM(p.StandardCost * d.OrderQty) AS Margem_Lucro_Estimada
FROM Sales.SalesOrderDetail d
JOIN Production.Product p 
    ON d.ProductID = p.ProductID
GROUP BY p.Name
ORDER BY Margem_Lucro_Estimada DESC;