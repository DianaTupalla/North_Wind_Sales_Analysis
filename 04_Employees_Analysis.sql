
use north_wind
GO
-----------------------------
----North_wind Sales Analysis
----SQL Server Project
----Diana Tupalla  
----Employees Analysis
-----------------------------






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









