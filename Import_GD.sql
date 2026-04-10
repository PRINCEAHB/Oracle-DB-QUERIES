--Import main
SELECT * FROM Customs_Import_Main 
where NTN = '2020135' 
and  GD_No in (116891 ) and GD_Type ='HC' and Collectorate_Code in ('KPFI','KAPS','KPPI')
----AND ISNULL(Declaration_Type_ID, 0) = 0 
AND CONVERT(DATE, GD_Date, 112)  >= '2024-01-01'
AND CONVERT(DATE, GD_Date, 112) <= '2024-01-31'
ORDER BY gd_Date DESC 


select 166574 + 191682

SELECT * FROM Customs_Import_Main where TRACKING_ID in (20818680,20818883,20819005,20819086,20819154)


--Import details_all_New table 
select tracking_id,GD_NO_COMPLETE,HS_CODE, sales_tax,ADDSALETAX ,VERSION_ID
from dbo.IMPORT_DETAIL_ALL_NEW 
where GD_NO_COMPLETE IN ('KOSK-EB-806-21-08-2023')


--Import header_all_New table
select tracking_id,GD_NO_COMPLETE, custom_duty,sales_tax,ADDITIONAL_SALES_TAX
from dbo.IMPORT_HEADER_ALL_NEW  
where GD_NO_COMPLETE IN ('KOSK-EB-806-21-08-2023')


--Import link_externalDBs import main returns.
SELECT * FROM [LINK_ECOMMERCE_185].ExternalDBs.dbo.Customs_Import_Main_returns 
WHERE NTN = '4232868' and GD_No in (102318)		
AND CONVERT(DATE,GD_Date, 112) >= '2020-11-12' ORDER BY cim.GD_Date DESC
 


--Import Paymnet breakup_temp table 
select * from PAYMENT_BREAKUP_TEMP where TRACKING_ID in (22502004)
where GD_NO_COMPLETE IN ('KPFI-HC-14299-10-11-2023','KPFI-HC-14220-10-11-2023','KPFI-HC-17549-09-12-2023','KAPS-HC-58348-12-12-2023','KAPS-HC-58347-12-12-2023','KPPI-HC-32319-28-12-2023')

--Import Detail_clreance table
select * from IMPORT_DETAIL_CLEARANCE where TRACKING_ID in (22502004)
where GD_NO_COMPLETE IN ('KPFI-HC-14299-10-11-2023','KPFI-HC-14220-10-11-2023','KPFI-HC-17549-09-12-2023','KAPS-HC-58348-12-12-2023','KAPS-HC-58347-12-12-2023','KPPI-HC-32319-28-12-2023')

--Import Header_afterclear Table
select * from IMPORT_HEADER_AFTERCLEAR where TRACKING_ID in (22502004)
where GD_NO_COMPLETE IN ('KPFI-HC-14299-10-11-2023','KPFI-HC-14220-10-11-2023','KPFI-HC-17549-09-12-2023','KAPS-HC-58348-12-12-2023','KAPS-HC-58347-12-12-2023','KPPI-HC-32319-28-12-2023')


--Import detail all table
select  * from dbo.IMPORT_DETAIL_ALL 
WHERE CCLTCD = 'KAPW' AND MCHNUM = '83310'

--Import header all table
select  * from dbo.IMPORT_HEADER_ALL 
WHERE MCHNUM = '193820' AND CCLTCD = 'KAPW' 

--Import details_all_New table 
select *--tracking_id ,customs_duty,sales_tax,income_tax 
from dbo.IMPORT_DETAIL_ALL_NEW 
WHERE  MCHNUM = '193820' AND CCLTCD = 'KAPW' AND BETYP = 'PP'

--Import header_all_New table
select tracking_id, custom_duty,sales_tax,income_tax 
from dbo.IMPORT_HEADER_ALL_NEW 
WHERE  MCHNUM = '6923' AND NTXNUM = '3311398'

select * from PAYMENT_BREAKUP_TEMP 




--check all tables 
SELECT * FROM sys.tables 
--WHERE name LIKE '#%';

--see columns name
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'EXPORT_DETAIL_ALL_TEMP_NEW';

  drop table #temp_ahb
  SELECT *
INTO #temp_Ahb
FROM Customs_Import_Main_New
WHERE tracking_id IN (21600052, 21599564, 21515879)

SELECT * FROM #temp_Ahb 
--set ntn =null 
where GD_ID =2432840

