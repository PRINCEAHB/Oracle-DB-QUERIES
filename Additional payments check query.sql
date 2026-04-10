SELECT RIGHT(REPLICATE('0', 7) + d.NTXNUM, 7) AS NTN,
       '0'                                AS STRN,
       d.CCLTCD                           AS Collectorate_Code,
       d.BETYP                            AS GD_Type,
       d.MCHNUM                           AS GD_No,
       CONVERT(DATE, d.MCHDATE, 112)      AS GD_Date,
       d.MCHNUM                           AS CDFNo,    ----GD no is using to fill cash no
       --CASE 
       --     WHEN d.TRACKING_ID = 18488504 THEN '2023-06-20'
       --     ELSE '2023-06-21'
       --END                                   CDFDate,  -----payment date will be used for cash date
       d.Payment_Date                     AS CDFDate,                 
       '0'                                AS crn,
       0                               AS ST_Rate,
       0                                  AS Quantity,
       0                                  AS STaxable_Import_Value,  ---In case of additinal duty there is no value taxable value.
       ISNULL(d.SALES_TAX, 0) + ISNULL(d.GENERAL_SALES_TAX, 0) AS ST_Paid,
       ISNULL(d.ADDITIONAL_SALES_TAX, 0)  AS VAT_Com_Import,
       ISNULL(d.FED, 0)                   AS FED_Paid,
       0                                  AS FED_RE1,
       (CASE WHEN d.[SYSTEM] = 'PACCS' THEN 2 ELSE 1 END) AS Source_ID,
       d.[SYSTEM]                         AS Source_Name,
       '00000000'                         AS HSCODE,
         d.BWHTYP                           AS BWHTYPE,
       d.FIRST_LOAD_DATE                  AS First_Load_Date,
       d.LAST_MODIFY_DATE                 AS LAST_MODIFY_DATE,
     
       1                                  AS Additional_Duty,
       CASE 
            WHEN d.UPDDAT = 0 THEN NULL
            WHEN d.UPDDAT IS NOT NULL THEN CAST(CAST(d.UPDDAT AS VARCHAR) AS DATETIME)
            WHEN d.UPDDAT IS NULL THEN NULL
       END                                AS upddat,      
       -- CASE 
       --     WHEN d.TRACKING_ID = 18488504 THEN '2023-06-20'
       --     ELSE '2023-06-21'
       --END                                     AS upddat,
       --d.Payment_Date                     AS upddat,
       d.SEC81                            AS SEC81,
       d.DECLARATION_TYPE_ID,
       ''                                 AS Declaration_Type_Description,
       d.TRACKING_ID

       INTO #temp_Add
FROM   IMPORT_HEADER_AFTERCLEAR  d
WHERE  d.BESTAT NOT IN ('C', 'E')
       AND D.GD_NO_Complete in ('KAPE-HC-31951-08-26-2022','KAPE-EB-82759-28-12-2022')
      -- AND d.tracking_id in (26372619)
       AND 
       (    
    (d.DECLARATION_TYPE_ID = 42  AND d.BETYP = 'EB')    
 OR (d.Declaration_Type_ID = 43  AND d.BETYP = 'EB')    
 OR (d.Declaration_Type_ID = 47  AND d.BETYP = 'HC')    
 OR (d.Declaration_Type_ID = 79  AND d.BETYP = 'TI')    
 OR (d.Declaration_Type_ID = 80  AND d.BETYP = 'CR')    
 OR (d.Declaration_Type_ID = 85  AND d.BETYP = 'EB')    
 OR (d.Declaration_Type_ID = 87  AND d.BETYP = 'HC')
OR (d.Declaration_Type_ID = 95  AND d.BETYP = 'EI')    
 OR (d.Declaration_Type_ID = 119 AND d.BETYP = 'EB')    
 OR (d.Declaration_Type_ID = 146 AND d.BETYP = 'FS')    
 OR (d.Declaration_Type_ID = 151 AND d.BETYP = 'EB')    
 OR (d.Declaration_Type_ID = 72  AND d.BETYP = 'HC')     
 )     
 
 AND  NOT EXISTS (SELECT * FROM ExternalDBs.dbo.customs_import_main im with(nolock)       
                                       WHERE      d.MCHNUM                          = im.GD_No       
                                             AND  d.CCLTCD                          = im.Collectorate_Code       
                                             AND  ISNULL(d.BETYP,'')                = ISNULL(im.GD_Type,'')       
                                             AND  CONVERT(varchar, d.MCHDATE, 112)  = convert(varchar,im.GD_Date,112)       
                                             AND  d.MCHNUM                          = im.CDFNO       
                                             AND  Convert(varchar,d.Payment_Date,112)  = Convert(Varchar,im.CDFDATE,112)      
                                             AND  1                                 = isnull(im.Additional_Duty,0)      
                                             AND   '00000000'                       = ISNULL(im.HSCODE,'')      
                                         
              --                               AND 
                                                                                  --(
              --                                                '00000000' = dbo.RemoveNonNumericCharacters(ISNULL(im.HSCODE,''))  
                                                                                  --)
                                            AND d.NTXNUM =   im.NTN     
                  )    
                  


--union all already claimed GD and header all after clearance GD data
SELECT      cim.Tracking_ID ,
       SUM(cim.ST_Paid)        AS ST_Paid  ,
       SUM(cim.VAT_Com_Import) AS VAT_Com_Import,
       SUM(cim.FED_Paid)       AS FED_Paid 
       INTO #temp_Additional_Already_Claimed
FROM (

SELECT cim.Tracking_ID ,
       SUM(cim.ST_Paid)        AS ST_Paid  ,
       SUM(cim.VAT_Com_Import) AS VAT_Com_Import,
       SUM(cim.FED_Paid)       AS FED_Paid 
FROM Customs_Import_Main AS cim 
WHERE cim.Tracking_ID IN (SELECT t.Tracking_ID FROM #temp_Add t   )

GROUP BY cim.Tracking_ID

UNION ALL

SELECT cim.Tracking_ID ,SUM(cim.ST_Paid)        AS ST_Paid  ,
       SUM(cim.VAT_Com_Import) AS VAT_Com_Import,
       SUM(cim.FED_Paid)       AS FED_Paid 
FROM #temp_Add AS cim 
GROUP BY cim.Tracking_ID

) AS cim GROUP BY cim.Tracking_ID 


--DROP TABLE #TempPayments
--select all payments from custom payment table of sales tax and additnal sales tax
--to check al payment against GD 
SELECT cpb.Tracking_ID , 
SUM(CASE WHEN cpb.Duty_ID IN (9,10) AND ISNULL (cpb.Ispaid, 0) = 1 THEN cpb.Breakup_Amount  ELSE 0 END ) AS [Sales_Tax],
SUM(CASE WHEN cpb.Duty_ID = 11 AND ISNULL (cpb.Ispaid, 0) = 1  THEN cpb.Breakup_Amount  ELSE 0 END) AS [Additional_Sales_Tax]
INTO #TempPayments
FROM LINK_ECOMMERCE_185.eCustoms_Rep2.dbo.Custom_Payment_Breakup AS cpb WITH(NOLOCK)
WHERE 
cpb.Tracking_ID IN (SELECT t.Tracking_ID  FROM #temp_Additional_Already_Claimed AS t WITH(NOLOCK ))     
AND cpb.IsActive = 1 --AND ISNULL (cpb.Ispaid, 0) = 1 
--cpb.Tracking_ID IN (19983877,19979586,20087421)    
GROUP BY cpb.Tracking_ID

---
---If all payments do not match with custom import main data plus after clearance table
--SELECT * FROM #temp_Additional_Already_Claimed
--SELECT * FROM #TempPayments
SELECT ta.Tracking_ID  INTO #temp_AmountMismatch  
 --DELETE tcif  
 FROM   #temp_Additional_Already_Claimed AS ta
        INNER JOIN #TempPayments AS tp  
             ON 
               ta.Tracking_ID = tp.Tracking_ID
               AND 
               (ta.ST_Paid <> tp.[Sales_Tax] OR ta.VAT_Com_Import <> tp.[Additional_Sales_Tax] )
               
 -- insert additnal duty bill in custom import main if not exist in miss match temp table
  -- INSERT INTO customs_import_main
  --(
  --  NTN,
  --  STRN,
  --  Collectorate_Code,
  --  GD_Type,
  --  GD_No,
  --  GD_Date,
  --  CDFNO,
  --  CDFDATE,
  --  CRN,
  --  ST_Rate,
  --  Quantity,
  --  STaxable_Import_Value,
  --  ST_Paid,
  --  VAT_Com_Import,
  --  FED_Paid,
  --  FED_RE1,
  --  Source_ID,
  --  Source_Name,
  --  HSCODE,
  --  BWHTYPE,
  --  FIRST_LOAD_DATE,
  --  LAST_MODIFY_DATE,
  --  Additional_Duty,
  --  UPDDAT,
  --  SEC81,
  --  Declaration_Type_ID,
  --  Declaration_Type_Description,
  --  Tracking_ID
  --)

  SELECT * FROM #temp_Add AS ta WHERE NOT EXISTS (SELECT * FROM #temp_AmountMismatch AS t  WHERE t.Tracking_ID = ta.Tracking_ID )


  
