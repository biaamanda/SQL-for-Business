-- Criar CTE receita por cliente
-- calcule a receita total de cada cliente usando SalesOrderHeader e agrupe por CustomerID

WITH receita as (
SELECT 
    c.CustomerID,
    p.FirstName,
    p.LastName,
    SUM(soh.TotalDue) AS ReceitaTotal
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
GROUP BY c.CustomerID, p.FirstName, p.LastName
)

Select *
From Receita
Order by ReceitaTotal desc;

-- Classificar clientes com CASE
-- aplique a segmentação VIP / Alto Valor / Comum sobre o resultado da CTE anterior

WITH receita as (
SELECT 
    c.CustomerID,
    p.FirstName,
    p.LastName,
    SUM(soh.TotalDue) AS ReceitaTotal
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
GROUP BY c.CustomerID, p.FirstName, p.LastName
)

Select 
    CustomerID,
    FirstName,
    LastName,
    ReceitaTotal,
    CASE
        WHEN ReceitaTotal >= 50000 then 'VIP'
        WHEN ReceitaTotal between 10000 and 49999.99 then 'Alto Valor'
        ELSE 'Comum'
    END AS SegmentacaoCliente
From Receita;

-- Criar tabela temporária de vendas
-- use SELECT INTO #vendas_temp para consolidar os dados de pedidos com filtro de data

Select 
    soh.SalesOrderID,
    soh.CustomerID,
    soh.OrderDate,
    sod.ProductID,
    sod.OrderQty,
    sod.LineTotal
INTO #vendas_temp
FROM Sales.SalesOrderHeader soh
JOIN Sales.SalesOrderDetail sod 
    ON soh.SalesOrderID = sod.SalesOrderID
WHERE soh.OrderDate >= '2023-01-01';

-- Identificar top produtos por cliente
-- a partir da temp table, faça o JOIN com Production.Product e classifique por receita

Select
    vt.CustomerID,
    p.Name AS NomeProduto,
    SUM(vt.LineTotal) AS ReceitaProduto,
    CASE
        WHEN SUM(vt.LineTotal) >= 10000 THEN 'Produto Premium'
        WHEN SUM(vt.LineTotal) BETWEEN 5000 AND 9999.99 THEN 'Produto Relevante'
        ELSE 'Produto Comum'
    END AS ClassificacaoProduto
FROM #vendas_temp vt
JOIN Production.Product p 
    ON vt.ProductID = p.ProductID
GROUP BY vt.CustomerID, p.Name
ORDER BY vt.CustomerID, ReceitaProduto DESC;