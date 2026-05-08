--Identifique clientes com mais de 3 compras registradas no banco de dados.
SELECT 
    c.CustomerID,
    p.FirstName,
    p.LastName,
    COUNT(*) AS QuantidadePedidos
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
GROUP BY c.CustomerID, p.FirstName, p.LastName
HAVING COUNT(*) > 3
Order by QuantidadePedidos desc;

--Liste clientes que gastaram mais de R$ 5.000 no total de suas compras.
SELECT 
    c.CustomerID,
    p.FirstName,
    p.LastName,
    SUM(soh.TotalDue) AS TotalGasto
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
GROUP BY c.CustomerID, p.FirstName, p.LastName
HAVING SUM(soh.TotalDue) > 5000;

--Encontre clientes cuja última compra foi antes de 2023 — candidatos à reativação.
SELECT 
    c.CustomerID,
    p.FirstName,
    p.LastName,
    MAX(soh.OrderDate) AS UltimaCompra
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
GROUP BY c.CustomerID, p.FirstName, p.LastName
HAVING MAX(soh.OrderDate) < '2023-01-01';

--Identifique clientes que compraram a partir de 2025 — base ativa e engajada.
SELECT DISTINCT
    c.CustomerID,
    p.FirstName,
    p.LastName
FROM Sales.SalesOrderHeader soh
JOIN Sales.Customer c ON soh.CustomerID = c.CustomerID
JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
WHERE soh.OrderDate >= '2025-01-01';