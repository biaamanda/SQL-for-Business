SELECT TOP 10
    p.Name AS Nome_Produto,
    p.SafetyStockLevel AS Nivel_Seguranca_Exigido,
    SUM(i.Quantity) AS Estoque_Atual,
    (p.SafetyStockLevel - SUM(i.Quantity)) AS Deficit_Estoque
FROM Production.Product p
JOIN Production.ProductInventory i 
    ON p.ProductID = i.ProductID
GROUP BY p.Name, p.SafetyStockLevel
HAVING SUM(i.Quantity) < p.SafetyStockLevel
ORDER BY Deficit_Estoque DESC;

SELECT
    p.ProductID,
    p.Name                                    AS produto,
    p.SafetyStockLevel                        AS nivel_seguranca,
    pi.Quantity                               AS estoque_atual,
    p.ReorderPoint                            AS ponto_reposicao,
    (pi.Quantity - p.SafetyStockLevel)        AS folga_estoque,
    CASE
        WHEN pi.Quantity < p.SafetyStockLevel THEN 'CRÍTICO'
        WHEN pi.Quantity < p.ReorderPoint     THEN 'ATENÇÃO'
        ELSE 'NORMAL'
    END                                       AS status_estoque
FROM Production.Product p
JOIN Production.ProductInventory pi
    ON p.ProductID = pi.ProductID
WHERE p.FinishedGoodsFlag = 1
ORDER BY folga_estoque ASC;