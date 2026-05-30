WITH inventario_vendas AS (
    SELECT
        p.ProductID,
        p.Name                                AS produto,
        pi.Quantity                           AS estoque_atual,
        p.ReorderPoint,
        COALESCE(SUM(sod.OrderQty), 0)        AS total_vendido_12m
    FROM Production.Product p
    JOIN Production.ProductInventory pi
        ON p.ProductID = pi.ProductID
    LEFT JOIN Sales.SalesOrderDetail sod
        ON p.ProductID = sod.ProductID
    LEFT JOIN Sales.SalesOrderHeader soh
        ON sod.SalesOrderID = soh.SalesOrderID
        AND soh.OrderDate >= DATEADD(MONTH, -12, GETDATE())
    WHERE p.FinishedGoodsFlag = 1
    GROUP BY p.ProductID, p.Name, pi.Quantity, p.ReorderPoint
)
SELECT
    produto,
    estoque_atual,
    ReorderPoint,
    total_vendido_12m,
    ROUND(CAST(estoque_atual AS FLOAT)
          / NULLIF(total_vendido_12m, 0), 1)  AS meses_cobertura,
    CASE
        WHEN estoque_atual > ReorderPoint * 3
         AND total_vendido_12m < 10            THEN 'EXCESSO CRÍTICO'
        WHEN estoque_atual > ReorderPoint * 2  THEN 'EXCESSO MODERADO'
        ELSE 'NORMAL'
    END                                        AS classificacao
FROM inventario_vendas
ORDER BY meses_cobertura DESC;