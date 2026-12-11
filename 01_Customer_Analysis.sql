use north_wind
GO
-----------------------------
----North_wind Sales Analysis
----SQL Server Project
----Diana Tupalla  
----Customer Analysis
-----------------------------



--Customer Revenue Analysis - The top 10 customers based total revenue generated, customer details,total orders,total quantity purchased,and total revenue

Select top 10 c.CustomerID,c.Companyname,ContactTitle,c.ContactName,Country,City,count(Distinct o.OrderID)as Orders ,Sum(od.Quantity)as Total_Quantity_Purchased,round(sum(UnitPrice*od.Quantity*(1-od.Discount)),0)as Total_Revenue
From Customers c left join orders o on c.customerid=o.customerid
left join [Order Details] od on o.orderid=od.orderid
group by c.CustomerID,c.Companyname,ContactTitle,c.ContactName,Country,City
order by Total_Revenue desc



--Customer Segmentation-Segment customer into high value,medium value,and low value based on their total spending
 WITH CTE  as
 (
 Select   c.CustomerID,c.CompanyName,c.ContactName,c.ContactTitle,c.Country,c.city,round(sum(od.unitprice*od.quantity*(1-discount)),0)as Total_spent
 from Customers c left join Orders o on c.CustomerID=o.customerid
 left join [Order Details] od on o.OrderID=od.OrderID
 group by c.CustomerID,c.CompanyName,c.ContactName,c.ContactTitle,c.Country,c.city)
select *,
 case 
 when Total_spent>=100000 then'High Value'
 when Total_spent>=50000 then'Medium Value'
 when Total_spent>=1 then 'Low Value'
 else 'No Value' 
 end as Value_spent
 From cte 

 --Repeat Customer Analysis- Customers who have placed more than one order , their total orders,total revenue,and average order value
 WITH CTE AS
 (Select c.CustomerID,c.companyname,c.Contactname,c.country,c.city ,count(distinct o.orderid)as Orders,round(sum(od.unitprice*od.Quantity*(1-discount)),0)as Total_Revenue,Round(sum(od.unitprice*od.quantity*(1-discount))/(count(distinct o.OrderID)),0) as Average_Order_Value
 from Customers c
 left join Orders o on c.CustomerID=o.CustomerID
 left join [Order Details] od on o.OrderID=od.OrderID
 group by c.CustomerID,c.companyname,c.Contactname,c.country,c.city)
 Select*
 from cte
  where Orders >=2


  --Inactive Customer Analysis-Customers who have not placed any orders during the last 6 months,AND their last order
  WITH Cte as
  (select  c.CustomerID,c.CompanyName,c.ContactName,c.Country,c.City,Max(o.OrderDate)as Last_order 
  from Customers c
  left join Orders o on c.CustomerID=o.CustomerID
  group by c.CustomerID,c.CompanyName,c.ContactName,c.Country,c.City)
  select *
  from cte
  where Last_order is null
	or	datediff(month,Last_order,GETDATE()) >=6



--Customer Geographic Analysis- Customer distribution and total revenue by country .The countries with the highest number of customers and highest revenue.
SElect c.Country,COUNT(DISTINCT C.CustomerID)as Customers_by_Country,Round(sum(od.unitprice*od.quantity*(1-discount)),0)as Total_Revenue from Customers c
left join orders o on c.customerid=o.customerid
left join [order details] od on o.orderid=od.orderid
group by c.country
ORDER BY Total_Revenue desc