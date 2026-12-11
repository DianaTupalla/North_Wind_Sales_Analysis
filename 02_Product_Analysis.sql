
use north_wind
GO
-----------------------------
----North_wind Sales Analysis
----SQL Server Project
----Diana Tupalla  
----Product Analysis
-----------------------------



--Business Objective-Evaluate produkt perfomance,demand adn inventory


--Best Selling Products-The 10 best selling products.Products based on quantity sold,include product name ,category,and total quantity

select top 10 p.ProductName,c.CategoryID,c.CategoryName,sum(od.Quantity) Quantity_Sold
from Products p
left join [Order Details] od on p.ProductID=od.ProductID
left join Categories c on p.CategoryID=c.CategoryID
group by  p.ProductName,c.CategoryID,c.CategoryName
order by Quantity_Sold desc


--Highest Revenue Products-The products generating the highest total revenue, total quantity sold,total revenue and average selling price.
  

  select p.ProductName,Round(sum(od.unitprice*od.quantity*(1-discount)),2)as Total_Revenue,sum(od.quantity)as Total_Sold,round(avg(od.unitprice*(1-discount)),2)as Average_price
  from Products p
  Left Join [Order Details] od on p.ProductID=od.ProductID
  group by p.ProductName
  order by Total_Revenue desc
  


 --Low performing products-Products with low sales and low revenue.Products That may requier promotional strategies.
 Select p.ProductName,sum(quantity)as Quantity_Sold,round(sum(od.unitprice*od.quantity*(1-discount)),2)as Total_Revenue
 from products p
 left join [Order Details] od on p.productid=od.productid 
 group by p.productname
 order by Quantity_sold asc,total_revenue asc



 --Inventory Analysis- Products with low stock level and high sales demand
 Select p.ProductID,p.ProductName,p.UnitsInStock AS Stocks,Sum(OD.Quantity)as Sales from Products p
 left join [Order Details] od on p.ProductID=od.ProductID
 group by p.ProductID,p.ProductName,p.UnitsInStock
 ORDER BY Stocks asc,Sales desc




 --Product Performanc By Category- Products performance across categories using total revenue,quantity sold and average product price.ranked categories based on revenue
 select c.CategoryName,Round(sum(od.unitprice*od.quantity*(1-discount)),2)as Total_revenue ,sum(od.quantity)as Quantity_sold,round(avg(od.unitprice*(1-discount)),2)as Average_price  from Products p
 left join [Order Details] od on p.ProductID=od.ProductID
 left join Categories as c on p.CategoryID=c.CategoryID
 group by c.categoryname
 order by Total_revenue desc
