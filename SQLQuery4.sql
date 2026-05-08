-- Qual produto teve maior quantidade vendida?
-- AWC Logo Cap

SELECT TOP 1 p.Name, SUM(sod.LineTotal) AS ReceitaTotal
FROM Sales.SalesOrderDetail sod
JOIN Production.Product p ON sod.ProductID = p.ProductID
GROUP BY p.Name
ORDER BY ReceitaTotal DESC;

-- Qual produto gerou mais receita?
-- O produto que gerou mais rentabilidade foi a Mountain-200 Black, 38
SELECT TOP 10 p.Name, SUM(d.LineTotal) AS Receita
FROM Sales.SalesOrderDetail d
JOIN Production.Product p
ON d.ProductID = p.ProductID
GROUP BY p.Name
ORDER BY Receita DESC

-- Qual cliente fez mais pedidos?
-- Dalton Perez fex um total de 28 pedidos
SELECT TOP 1 c.CustomerID, p.FirstName, p.LastName, COUNT(*) AS QuantidadePedidos
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
GROUP BY c.CustomerID, p.FirstName, p.LastName
ORDER BY QuantidadePedidos DESC;

-- Qual cliente gerou mais faturamento?
-- Roger Harui com faturamento toal de 989184.082.
SELECT TOP 1 c.CustomerID, p.FirstName, p.LastName, SUM(soh.TotalDue) AS FaturamentoTotal
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
GROUP BY c.CustomerID, p.FirstName, p.LastName
ORDER BY FaturamentoTotal DESC;