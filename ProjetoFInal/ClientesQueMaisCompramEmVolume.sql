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