SELECT 
    c.Name AS Categoria_Produto,
    SUM(d.LineTotal) AS Faturamento_Total
FROM Sales.SalesOrderDetail d
JOIN Production.Product p 
    ON d.ProductID = p.ProductID
JOIN Production.ProductSubcategory s 
    ON p.ProductSubcategoryID = s.ProductSubcategoryID
JOIN Production.ProductCategory c 
    ON s.ProductCategoryID = c.ProductCategoryID
GROUP BY c.Name
ORDER BY Faturamento_Total DESC;