select  computer_no
from eFBR_Rep.DBO.Reg_Main rm where RM.NTN = '4173715';
--where CNIC = '4230141900549' ;

--vat return main  return_status 1 draft,2verified,3 submitted 
 SELECT * FROM VAT_Rep.DBO.VAT_Rtn_Main where COMPUTER_NO ='4964622'  
 and tax_period in ('201910','201912','202006')
 and REVISION_COUNT =1;


---annex-c
select * from VAT_Rep.DBO.VAT_DSI_Details where RETURN_ID in (17465730) and buyer_ntn ='1017895-3'

---annex-a
select * from VAT_Rep.DBO.VAT_DPI_Details where  RETURN_ID in (17465730)and DOC_NO_NUM ='20210529'


SELECT * FROM eFBR_Rep.DBO.Revision_Request rr
WHERE rr.Document_Id IN (
  SELECT vrm.Return_ID
  FROM VAT_Rep.DBO.VAT_Rtn_Main vrm
  INNER JOIN eFBR_Rep.DBO.Reg_Main rm 
  ON vrm.Computer_No = rm.Computer_No
  WHERE rm.NTN = '4173715'
   -- AND rm.isActive = 1
    AND vrm.isActive = 1)
    AND vrm.Tax_Period in (201910,201912,202006))

SELECT rm.Tax_Office_ID, * FROM Reg_Main AS rm WHERE rm.NTN = '2660120'

SELECT rr.Submit_Coll_Code, *   FROM Revision_Request AS rr WHERE rr.Document_Id = 21254475

SELECT * FROM Ref_Tax_Offices AS rto WHERE rto.Tax_Office_ID IN (20, 38)

UPDATE Revision_Request SET Submit_Coll_Code = 20 WHERE Revision_Request_Id =  992656

SELECT * FROM Ref_Tax_Offices AS rto WHERE rto.Tax_Office_ID IN (20, 38,30)
SELECT * FROM Ref_Tax_Office_Categories AS rtoc 
SELECT rr.Submit_Coll_Code, *   FROM Revision_Request AS rr WHERE rr.Document_Id = 21254475



