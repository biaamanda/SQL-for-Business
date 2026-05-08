-- Classificar por Preço 
-- retorne o nome do produto, o ListPrice e a faixa de preço (Barato / Médio / Caro) usando CASE WHEN)

SELECT 
    p.ProductID,
    p.Name,
    p.ListPrice,
    CASE 
        WHEN p.ListPrice < 100 THEN 'Barato'
        WHEN p.ListPrice BETWEEN 100 AND 999.99 THEN 'Médio'
        ELSE 'Caro'
    END AS FaixaPreco
FROM Production.Product p
WHERE p.ListPrice > 0;

-- Classificar por Volume 
-- Classifique os produtos em Alto, Médio e Baixo volume de vendas usando SUM(OrderQty) e CASE WHEN)

SELECT 
    p.ProductID,
    p.Name,
    SUM(sod.OrderQty) AS VolumeVendas,
    CASE 
        WHEN SUM(sod.OrderQty) >= 1000 THEN 'Alto Volume'
        WHEN SUM(sod.OrderQty) BETWEEN 500 AND 999 THEN 'Médio Volume'
        ELSE 'Baixo Volume'
    END AS ClassificacaoVolume
FROM Sales.SalesOrderDetail sod
JOIN Production.Product p ON sod.ProductID = p.ProductID
GROUP BY p.ProductID, p.Name;

-- Criar Categorias de Receita 
-- Agrupe produtos pela receita gerada e classifique-os em Receita Alta, Média e Baixa. Mostre também a receita numérica

SELECT 
    p.ProductID,
    p.Name AS NomeProduto,
    SUM(sod.LineTotal) AS ReceitaTotal,
    CASE 
        WHEN SUM(sod.LineTotal) >= 500000 THEN 'Receita Alta'
        WHEN SUM(sod.LineTotal) BETWEEN 100000 AND 499999.99 THEN 'Receita Média'
        ELSE 'Receita Baixa'
    END AS CategoriaReceita
FROM Sales.SalesOrderDetail sod
JOIN Production.Product p ON sod.ProductID = p.ProductID
GROUP BY p.ProductID, p.Name
ORDER BY ReceitaTotal desc;

-- Identificar Produtos Estratégicos 
-- incluir uma quarta categoria: "Produto Promissor" (alto volume, mas receita média)

SELECT 
    p.ProductID,
    p.Name AS NomeProduto,
    SUM(sod.OrderQty) AS VolumeVendas,
    SUM(sod.LineTotal) AS Receita,
    CASE 
        WHEN SUM(sod.OrderQty) >= 1000 
             AND SUM(sod.LineTotal) BETWEEN 100000 AND 499999.99 
            THEN 'Produto Promissor'
        ELSE 'Produto Comum'
    END AS CategoriaEstrategica
FROM Sales.SalesOrderDetail sod
JOIN Production.Product p ON sod.ProductID = p.ProductID
GROUP BY p.ProductID, p.Name
ORDER BY Receita desc;