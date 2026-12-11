use north_wind
-----------------------------
----North_wind Sales Analysis
----SQL Server Project
----Diana Tupalla            
-----------------------------

---Customer Revenue Analysis - The top 10 customers based total revenue generated, customer details,total orders,total quantity purchased,and total revenue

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


--PRODUCT Analysis-
--Business Objective-Evaluate product perfomance,demand and inventory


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


 --Category revenue contribution-Categories's percentage contribution to total company revenue, from highest to lowest contribution.
 with cte as
 (select c.CategoryName,coalesce(Round(sum(od.unitprice*od.quantity*(1-od.discount)),2),0)as Total_Revenue
 from products p
 right join Categories c on p.CategoryID=c.CategoryID
 left join [Order Details] od on p.ProductID=od.ProductID
 group by C.CategoryName
 )
 select *,
 ROUnd (Total_revenue *100.0/sum(Total_revenue) OVER(),2)as Revenue_Percentage
 from cte 
 order by Revenue_Percentage desc



 --Category sales comparison-category revenue across diffrent years.Categories expreiencing growth or decline.
with cte as
 (Select CategoryName,Year(o.orderdate)as Order_Year,coalesce(round(sum(od.UnitPrice*Quantity*(1-od.Discount)),2),0)as Total_Revenue
 from Categories c
 left join Products p on c.CategoryID=p.CategoryID
LEFT join [Order Details] od on p.productid=od.productid
LEFT JOIN Orders O ON od.OrderID=o.OrderID
group by CategoryName,Year(o.orderdate)),
cte2 as
(select*,
lag (Total_Revenue) OVER (Partition by CategoryName 
order by order_year) as Previous_Year_Revenue
from cte )
select*,
case 
when Previous_Year_Revenue is null then 'No Previous Year'
 when Total_Revenue > Previous_Year_Revenue THEN 'Growth'
 when Total_Revenue < Previous_Year_Revenue Then 'Decline'
 else'No Change'
 end as Revenue_Status
 from cte2

 --Highest Revenue Categories- the categories with the highest revenue AND their average product and sales quantity.

 WITH CTE as
(select C.CategoryName,p.ProductID,ProductName,c.CategoryID,round(SUM(od.unitprice*od.quantity*(1-od.discount)),2)as Total_Revenue,sum(od.quantity)as Total_Quantity
from Categories c
left join Products p on c.CategoryID=p.CategoryID
left join [Order Details] od on p.ProductID=od.ProductID
group by C.CategoryName,p.ProductID,ProductName,c.CategoryID)
SELECT  CategoryName,Categoryid,
		Round(sum(total_revenue),2)as Product_Revenue,
		Round(avg(total_revenue),2)as Average_Product_Revenue,
		Round(avg(cast(Total_Quantity as decimal(10,2))),2)as Average_Quantity
from cte
group by CategoryName,Categoryid
Order by Product_Revenue desc


--Products within each category based on total revenue, the top3 products in every category 

with cte as
(select p.ProductID,P.ProductName,c.CategoryName,round(sum(od.unitprice*od.quantity*(1-od.discount)),2)as Total_Revenue
from Categories c
left join Products p on c.CategoryID=p.CategoryID
left join [Order Details] od on p.productid=od.productid
group by p.ProductID,P.ProductName,c.CategoryName),
Ranked_Products as
(select *,
DENSE_RANK() over ( Partition by categoryname
order by Total_Revenue desc )
as Product_Rank
from cte
)
SELECT *
FROM Ranked_Products
where Product_Rank <=3
order by CategoryName,Product_Rank


-- Top-performing employees based on total sales revenue,Include employee name, number of orders handled,total quantity sold, and total revenue generated.

select e.EmployeeID,CONCAT(e.FirstName,' ' ,e.LastName)as Full_Name,count(distinct O.OrderID)as Orders,sum(od.quantity)as Total_Quantity,Round(sum(od.unitprice*od.quantity*(1-od.discount)),2)as Total_Revenue
from Employees e
left join Orders o on e.EmployeeID=o.EmployeeID
left join [Order Details] od on o.OrderID=od.OrderID
group by e.employeeid,e.FirstName,e.LastName
order by Total_Revenue desc

-- Employees based on their total sales revenue,Display each employee's name, total revenue, total orders, and sales rank,Identify the top 3 employees using a window function.

with cte as
( select e.EmployeeID,concat(firstname,' ',lastname)as Full_Name,count(distinct o.OrderID)as Total_orders,Round(sum(od.unitprice*od.quantity*(1-od.discount)),2)as Total_Revenue
from Employees e
left join Orders o on e.EmployeeID=o.EmployeeID
left join [Order Details] od on o.OrderID=od.OrderID
group by e.EmployeeID,FirstName,LastName
),
Ranked_Employees as
( select *,
DENSE_RANK() over (order by total_revenue desc)as Sales_Rank
from cte)
select Employeeid,Full_Name,Total_Revenue,Total_Orders,Sales_Rank
from Ranked_Employees 
where Sales_Rank <=3
Order by Sales_Rank









