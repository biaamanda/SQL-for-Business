-- Estoque Baixo + Alta Venda 
-- Liste produtos com estoque < 100 e vendas > 500. Use JOIN entre Product, ProductInventory e SalesOrderDetail).
Select
    p.ProductID,
    p.Name AS NomeProduto,
    SUM(pi.Quantity) AS EstoqueAtual,
    SUM(sod.OrderQty) AS TotalVendido
FROM Production.Product p
JOIN Production.ProductInventory pi 
    ON p.ProductID = pi.ProductID
JOIN Sales.SalesOrderDetail sod 
    ON p.ProductID = sod.ProductID
GROUP BY p.ProductID, p.Name
HAVING SUM(pi.Quantity) < 100
   AND SUM(sod.OrderQty) > 500
ORDER BY TotalVendido DESC;


-- Excesso de Estoque 
-- Identifique produtos com estoque acima de 500 unidades. Adicione o status "Excesso" usando CASE WHEN).

Select 
    p.ProductID,
    p.Name AS NomeProduto,
    SUM(pi.Quantity) AS EstoqueAtual,
    CASE
        WHEN SUM(pi.Quantity) > 500 THEN 'Excesso'
        ELSE 'Normal'
    END AS StatusEstoque
FROM Production.Product p
JOIN Production.ProductInventory pi 
    ON p.ProductID = pi.ProductID
GROUP BY p.ProductID, p.Name
HAVING SUM(pi.Quantity) > 500
ORDER BY EstoqueAtual DESC;


-- Produtos Críticos por Localização
-- Inclua a tabela Production.Location para mostrar em qual setor do depósito estão os produtos críticos).
Select 
    p.ProductID,
    p.Name AS NomeProduto,
    l.LocationID,
    l.Name AS LocalizacaoDeposito,
    SUM(pi.Quantity) AS EstoqueAtual,
    CASE
        WHEN SUM(pi.Quantity) < 100 THEN 'Crítico'
        ELSE 'Normal'
    END AS StatusEstoque
FROM Production.Product p
JOIN Production.ProductInventory pi 
    ON p.ProductID = pi.ProductID
JOIN Production.Location l 
    ON pi.LocationID = l.LocationID
GROUP BY p.ProductID, p.Name, l.LocationID, l.Name
HAVING SUM(pi.Quantity) < 100;


-- Região + Produto Mais Vendido 
-- Use múltiplos JOINs para encontrar, para cada TerritoryID, qual produto teve maior OrderQty total).

WITH VendasTerritorio AS (
    Select 
        soh.TerritoryID,
        sod.ProductID,
        p.Name AS NomeProduto,
        SUM(sod.OrderQty) AS TotalVendido,
        ROW_NUMBER() OVER (
            PARTITION BY soh.TerritoryID
            ORDER BY SUM(sod.OrderQty) DESC
        ) AS Ranking
    FROM Sales.SalesOrderHeader soh
    JOIN Sales.SalesOrderDetail sod 
        ON soh.SalesOrderID = sod.SalesOrderID
    JOIN Production.Product p 
        ON sod.ProductID = p.ProductID
    WHERE soh.TerritoryID IS NOT NULL
    GROUP BY soh.TerritoryID, sod.ProductID, p.Name
)

SELECT 
    TerritoryID,
    ProductID,
    NomeProduto,
    TotalVendido
FROM VendasTerritorio
WHERE Ranking = 1
ORDER BY TerritoryID;