SELECT TOP 10
    p.Name AS Nome_Produto,
    SUM(d.OrderQty) AS Volume_Total_Vendido
FROM Sales.SalesOrderDetail d
JOIN Production.Product p 
    ON d.ProductID = p.ProductID
GROUP BY p.Name
ORDER BY Volume_Total_Vendido DESC;