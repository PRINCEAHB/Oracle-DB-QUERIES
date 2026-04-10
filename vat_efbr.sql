
SELECT s.name AS SchemaName,
       t.name AS TableName
FROM sys.tables t
JOIN sys.schemas s ON t.schema_id = s.schema_id
ORDER BY s.name, t.name;

-----efbr
select * from efbr.dbo.crest_blocked_units where ntn ='2281929'
select * from efbr.dbo.Ref_Tax_Office_Categories
select * from efbr.dbo.Ref_Tax_Offices
select rm.ntn,rm.Computer_No,rm.isActive,rm.Tax_Office_ID from efbr.dbo.Reg_Main as rm
select ru.User_ID,ru.User_NTN from efbr.dbo.Reg_Users ru
select * from efbr.dbo.Sec_Assigned_Groups

SELECT rm.Tax_Office_ID,Computer_No FROM efbr.dbo.Reg_Main AS rm WHERE rm.NTN = '6501936'

SELECT rr.Submit_Coll_Code   FROM efbr.dbo.Revision_Request AS rr WHERE rr.Document_Id = 21254475

SELECT * FROM efbr.dbo.Ref_Tax_Offices AS rto WHERE rto.Tax_Office_ID IN (19,20, 38)

UPDATE Revision_Request SET Submit_Coll_Code = 20 WHERE Revision_Request_Id =  992656

SELECT * FROM efbr.dbo.Ref_Tax_Offices AS rto WHERE rto.Tax_Office_ID IN (20, 38,30)

SELECT * FROM efbr.dbo.Ref_Tax_Office_Categories AS rtoc 
SELECT rr.Submit_Coll_Code, *   FROM efbr.dbo.Revision_Request AS rr WHERE rr.Document_Id = 21254475


SELECT * FROM efbr.dbo.Sec_Assigned_Groups AS sag WHERE sag.[User_ID] IN (
SELECT ru.[User_ID] FROM efbr.dbo.Reg_Users AS ru WHERE ru.User_NTN = '1363811'
)

select computer_no from eFBR.dbo.Reg_Main where Computer_No = 640


SELECT rm.Computer_No,rm.NTN FROM efbr.dbo.Reg_Main AS rm WHERE NTN = '3041425'

  
SELECT * FROM efbr.dbo.Sec_Assigned_Groups AS sag WHERE sag.[User_ID] = 7150403879595

-----vat
--vat return main  return_status 1 draft,2verified,3 submitted vat_rtn_main
 SELECT * FROM VAT.DBO.VAT_RTN_MAIN where COMPUTER_NO =5077704  and tax_period =202106
 --and REVISION_COUNT =1;

 ---annex-c
select * from VAT.DBO.VAT_DSI_DETAILS where RETURN_ID in (21277845,15786936) and buyer_ntn in ('1017895-3')
---annex-a
select * from VAT.DBO.VAT_DPI_DETAILS where  RETURN_ID in (21277337) and DOC_NO_NUM ='20210529'

-----------------Print reset query
--UPDATE vpdq SET  isActive = 0,isCreated = 0
SELECT *
FROM VAT.dbo.VAT_Rtn_Main AS vrm
INNER JOIN vat.dbo.VAT_Print_Document_Queue AS vpdq ON  vpdq.Document_ID = vrm.Return_ID AND vpdq.isActive = 1
WHERE vrm.Computer_No IN  (SELECT rm.Computer_No FROM eFBR.dbo.Reg_Main AS rm WHERE rm.NTN IN ( '3628843','2296169','3604143') AND rm.isActive = 1)
AND vrm.isActive = 1 AND vrm.Return_Status= 3 AND ((vrm.Tax_Period BETWEEN 201206 AND 201212) OR vrm.Tax_Period = 201501)


SELECT vpdq.*
FROM   VAT.dbo.VAT_Rtn_Main  AS vrm
       INNER JOIN eFBR.dbo.Reg_Main  AS rm
            ON  vrm.Computer_No = rm.Computer_No
           AND vrm.isActive = 1
            AND rm.isActive = 1
            AND vrm.Return_Status = 3
            AND vrm.Tax_Period =201807
            AND rm.NTN IN ('8915182', '' ) ----Update NTN
       INNER JOIN vat.dbo.VAT_Print_Document_Queue AS vpdq ON vpdq.Document_ID = vrm.Return_ID order by Tax_Period desc


	--   request_status --=-1 not submitted 0--submitted 1-approved 2-rejected
	select ntn,Computer_No from eFBR.dbo.Reg_Main where ntn='5380635'
UPDATE rr
SET
    rr.request_status = 1,
    rr.Status_Date = GETDATE(),
    rr.Remarks = 'FBR-3775701-Q1V1B7-Allow CIR',
    rr.Revision_Valid_Upto = DATEADD(day, 30, GETDATE())
--select rr.*
FROM VAT.dbo.VAT_Rtn_Main AS vrm
INNER JOIN eFBR.dbo.Revision_Request AS rr
    ON vrm.Return_ID = rr.Document_Id
   AND rr.IsActive = 1
WHERE vrm.Computer_No IN (
        SELECT rm.Computer_No
        FROM eFBR.dbo.Reg_Main AS rm
        WHERE rm.NTN = '5380635'
        --  AND rm.isActive = 1
      )
  AND vrm.Tax_Period = 202007
 -- AND vrm.Return_Status = 3
  and rr.Request_Status=0
  AND vrm.isActive = 1 and Document_Type = 'SM'

  select * from Ref_Tax_Offices where Tax_Office_ID=105

  select * from vat.dbo.VAT_Rtn_Main where Computer_No=2840045 and isactive = 1 and return_status = 3 order by Tax_Period desc

UPDATE Sec_Assigned_Groups SET Group_ID = 3  WHERE [User_ID] IN (
SELECT ru.[User_ID] FROM Reg_Users AS ru WHERE ru.User_NTN = '2878470'
)


UPDATE vpdq SET vpdq.isCreated = 0, isActive = 0
--SELECT vrm.*
FROM   VAT.dbo.VAT_Rtn_Main  AS vrm
       INNER JOIN eFBR.dbo.Reg_Main  AS rm
            ON  vrm.Computer_No = rm.Computer_No
            AND vrm.isActive = 1
            AND rm.isActive = 1
            AND vrm.Return_Status = 3
            AND vrm.Tax_Period BETWEEN 202107 AND 202111
            AND rm.NTN IN ('0676659' ) ----Update NTN
       INNER JOIN vat.dbo.VAT_Print_Document_Queue AS vpdq ON vpdq.Document_ID = vrm.Return_ID


  update efbr.dbo.crest_blocked_units
  SET isactive = 0,
    update_date = GETDATE(),
    remarks = remarks + 'FBR-3733181-C2T3L6'
WHERE ntn = '2457445';

select computer_no from efbr.dbo.Reg_Main where NTN='3041425'


 SELECT * FROM VAT.dbo.VAT_RTN_MAIN --where return_id in (21277843,15396862);
 where COMPUTER_NO ='6641544' 

 


