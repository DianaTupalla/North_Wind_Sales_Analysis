
use north_wind
GO
-----------------------------
----North_wind Sales Analysis
----SQL Server Project
----Diana Tupalla  
----Category Analysis
-----------------------------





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