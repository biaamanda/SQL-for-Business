-- 2. visao geral

-- receita total
SELECT SUM(TotalDue) AS receita_total
FROM Sales.SalesOrderHeader;

-- quantidade de pedido
SELECT COUNT(*) AS total_pedidos
FROM Sales.SalesOrderHeader;

-- ticket medio
SELECT
    AVG(TotalDue) AS ticket_medio
FROM Sales.SalesOrderHeader;

-- evolucao de vendas
-- mensal
SELECT
    YEAR(OrderDate) AS Ano,
    MONTH(OrderDate) AS Mes,
    SUM(TotalDue) AS ReceitaMensal
FROM Sales.SalesOrderHeader
GROUP BY YEAR(OrderDate), MONTH(OrderDate)
ORDER BY Ano, Mes;

-- anual
SELECT
    YEAR(OrderDate) AS Ano,
    SUM(TotalDue) AS ReceitaAnual
FROM Sales.SalesOrderHeader
GROUP BY YEAR(OrderDate)
ORDER BY Ano;



-- 3. analise
-- produto
-- mais vendido
SELECT TOP 10
    p.Name AS Nome_Produto,
    SUM(d.OrderQty) AS Volume_Total_Vendido
FROM Sales.SalesOrderDetail d
JOIN Production.Product p 
    ON d.ProductID = p.ProductID
GROUP BY p.Name
ORDER BY Volume_Total_Vendido DESC;

-- mais rentveis
SELECT TOP 10
    p.Name AS Nome_Produto,
    SUM(d.LineTotal) AS Receita_Liquida,
    SUM(d.LineTotal) - SUM(p.StandardCost * d.OrderQty) AS Margem_Lucro_Estimada
FROM Sales.SalesOrderDetail d
JOIN Production.Product p 
    ON d.ProductID = p.ProductID
GROUP BY p.Name
ORDER BY Margem_Lucro_Estimada DESC;

-- categorias lideres de faturamento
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

-- clientes
-- mais compram em volume
SELECT TOP 10
    c.CustomerID,
    p.FirstName + ' ' + p.LastName          AS nome_cliente,
    COUNT(DISTINCT soh.SalesOrderID)         AS total_pedidos,
    SUM(sod.LineTotal)                       AS receita_total,
    AVG(soh.TotalDue)                        AS ticket_medio
FROM Sales.Customer c
JOIN Person.Person p
    ON c.PersonID = p.BusinessEntityID
JOIN Sales.SalesOrderHeader soh
    ON c.CustomerID = soh.CustomerID
JOIN Sales.SalesOrderDetail sod
    ON soh.SalesOrderID = sod.SalesOrderID
WHERE soh.Status = 5
GROUP BY c.CustomerID, p.FirstName, p.LastName
ORDER BY receita_total DESC;

-- mais geram receita
SELECT TOP 10
    c.CustomerID,
    p.FirstName + ' ' + p.LastName AS Nome_Cliente,
    SUM(soh.TotalDue) AS Receita
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c
    ON soh.CustomerID = c.CustomerID
JOIN Person.Person p
    ON c.PersonID = p.BusinessEntityID
GROUP BY 
    c.CustomerID,
    p.FirstName,
    p.LastName
ORDER BY Receita DESC;

-- clientes recorrentes 
SELECT
    c.CustomerID,
    p.FirstName + ' ' + p.LastName AS Nome_Cliente,
    COUNT(soh.SalesOrderID) AS Total_Pedidos
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c
    ON soh.CustomerID = c.CustomerID
JOIN Person.Person p
    ON c.PersonID = p.BusinessEntityID
GROUP BY
    c.CustomerID,
    p.FirstName,
    p.LastName
HAVING COUNT(soh.SalesOrderID) > 10
ORDER BY Total_Pedidos DESC;

-- perfil de compra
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

-- operacao e inventario
-- produto com risco de ruptura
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

-- excesso de inventario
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