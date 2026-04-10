--Export Main table
select * from Customs_Export_Main 
where NTN = '1258874' 
--and SB_TYPE ='EC'     
AND CONVERT(DATE, SB_Date, 112)  >= '2024-05-01' AND CONVERT(DATE, SB_Date, 112) <= '2024-05-31'



--Export Header all table
select * from Export_header_all 
WHERE SBNO = 513 AND SBDATE = '2024-15-02' 

--Export details all table
select * from export_detail_all    
WHERE SBNO = 513 AND SBDATE = '2024-15-02' 

--Export Header all new table
select * from export_header_all_temp_new where Tracking_ID=21814835
 where GD_NO_Complete in ('TLCE-SB-31368-25-04-2024')

--Export details all new table
select * from export_detail_all_temp_new 
 where GD_NO_Complete in ('TLCE-SB-31368-25-04-2024')

--Export Form-E Table
 select * from export_fe 
 where GD_NO_Complete in ('KPPE-SB-284799-28-06-2024')




