---import GD
EXEC sp_CustomsImportGD_Status 'PQIB-HC-12711-26-12-2024' 

----import details
select * from IMPORT_DETAIL_ALL_NEW -- WHERE TRACKING_ID IN (26547957) 
where GD_NO_Complete in ('PQIB-HC-13867-29-11-2025')

---import header
select * from IMPORT_header_ALL_NEW -- where tracking_id IN (26547957)
where GD_NO_Complete in ('LAWI-HC-4988-01-02-2025')

----import header afterclear
select * from IMPORT_HEADER_AFTERCLEAR --where TRACKING_ID in (17325405)
where GD_NO_Complete in ('KAPW-HC-165651-11-05-2022',
'KAPW-HC-165652-11-05-2022',
'KAPW-HC-166132-12-05-2022',
'KAPW-HC-171580-20-05-2022',
'KAPW-HC-171578-20-05-2022',
'KAPW-HC-172245-23-05-2022',
'KAPW-HC-177720-04-06-2022')


/*272500772
KEWB-HC-7322-11-11-2025
*/

---custom import main
select * from Customs_Import_Main where NTN ='1543974'  and GD_No in (171578,165651,165652,166132,171580,172245,177720  ) 
AND CONVERT(DATE, gd_Date, 112)  >= '2025-04-01' AND CONVERT(DATE, gd_Date, 112) <= '2025-04-30'

---import main
select * from Customs_Import_Main WHERE TRACKING_ID IN (18436402,17038913,17689802,17082028,17681172,17662029,17530686,18117232,17377449,18204871,18016748,17941369)


select * from GD_ITEM_SECUIRTY_DETAILS where tracking_id IN (26472898) and DUTY_ID in (9,10,11)

select * from vw_Import_detial_all_New

---Export GD
EXEC sp_CustomsExportGD_Status 'LPAE-EC-157461-03-JUN-25' 

--export main
select * from Customs_Export_Main where NTN ='7280248' --and SB_No='4634079'
AND CONVERT(DATE, sb_Date, 112)  >= '2025-04-01' AND CONVERT(DATE, sb_Date, 112) <= '2025-04-30'

---EXPORT_COURIER_ALL
select * from EXPORT_COURIER_ALL where NTN_CNIC='4634079'
AND CONVERT(DATE, sbDate, 112)  >= '2025-04-01' AND CONVERT(DATE, sbDate, 112) <= '2025-04-30'

--EXPORT_DETAIL_ALL_TEMP_NEW
select * from EXPORT_DETAIL_ALL_TEMP_NEW where GD_NO_Complete='KPEX-EF-136996-04-02-2024'

---EXPORT_HEADER_ALL_TEMP_NEW
select * from EXPORT_HEADER_ALL_TEMP_NEW where GD_NO_Complete='KPEX-EF-136996-04-02-2024'
/*


*/

---------------Alt+shif arrow key after selection enter ',


SELECT s.name AS SchemaName,
       t.name AS TableName
FROM sys.tables t
JOIN sys.schemas s ON t.schema_id = s.schema_id
ORDER BY s.name, t.name;