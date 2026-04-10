SELECT  * INTO #temp1 FROM
(

SELECT  RIGHT(REPLICATE('0', 7) + h.ntxnum, 7) AS NTN,
        --ISNULL(
        --    ISNULL(
        --        RIGHT(REPLICATE('0', 2) + CAST(STRCLT AS VARCHAR), 2) + RIGHT(REPLICATE('0', 2) + CAST(STRCIR AS VARCHAR), 2)
        --        + RIGHT(REPLICATE('0', 4) + CAST(STRCOM AS VARCHAR), 4)
        --        + RIGHT(REPLICATE('0', 3) + CAST(STRSRL AS VARCHAR), 3) + RIGHT(REPLICATE('0', 2) + CAST(STRCHK AS VARCHAR), 2),
        --        STRN
        --    ),
        --    ''
        --)                          AS STRN,
      '0'  AS STRN,
   
 Collectorate_Code,
GD_Type,
GD_No,
GD_Date,    
 --'not exists'  AS crn,
d.CDFNo,
d.CDFDate,
--h.CRNNO AS crn,
'0' AS crn,


   Null as ST_Rate,
   SUM(d.Quantity) as Quantity ,  d.UoM,
Sum(ISNULL( ISNULL(d.TIMPVL, 0) + ISNULL(d.TDUTY, 0) + ISNULL(d.TFRF, 0) + ISNULL(d.REGDUTY, 0) + ISNULL(d.CEDAMT, 0) + ISNULL(d.OTHAMT, 0)+isnull(d.TOT_ADD_CUSDUTY,0),0))
AS STaxable_Import_Value,
Sum( ISNULL(d.TSTAX, 0) ) as ST_Paid,
Sum( ISNULL(d.GTASTAX, 0) ) as VAT_Com_Import,
sum(CASE
             WHEN h.SYSTEM = 'WeBOC' THEN ISNULL(d.TFEDVAT, 0)
             WHEN h.SYSTEM = 'ONE-CUSTOM' THEN (ISNULL(d.cedamt, 0) + ISNULL(d.tamt5, 0))
             ELSE 0
         END) AS FED_Paid,
        sum(CASE
             WHEN h.SYSTEM = 'WeBOC' THEN (ISNULL(d.WeBOCPTAMT2, 0))
             WHEN h.SYSTEM='ONE-CUSTOM' THEN  d.TAMT3
             ELSE 0
        END) AS FED_RE1,        
   (CASE WHEN h.SYSTEM = 'PACCS' THEN 2 ELSE 1 END) AS Source_ID,
        h.SYSTEM                   AS Source_Name,        
 d.HSCODE ,

h.First_Load_Date,
        h.LAST_MODIFY_DATE,
        h.BWHTYP ,
       '0' AS Additional_Duty,
case when UPDDAT =0 then null
               when upddat is not null then Cast(CAST(h.UPDDAT AS VARCHAR) AS DATETIME)
               when UPDDAT is null then null end  as upddat,
               h.SEC81 as SEC81,h.DECLARATION_TYPE_ID,''  AS Declaration_Type_Description   ,  
 h.TRACKING_ID    
 From (
              ---------------View------------------------------
              SELECT * FROM (

SELECT t.TRACKING_ID, t.Collectorate_Code, t.GD_Type, t.GD_No, t.GD_Date,
       t.ST_Rate, t.CDFNO, t.CDFDate, t.HSCode,t.UoM, t.Quantity, t.TIMPVL, t.TDUTY,
       t.TFRF,
       t.REGDUTY -  ISNULL(s.REGDUTY,0) AS REGDUTY,
       t.CEDAMT, 
       t.OTHAMT, 
       t.TSTAX AS TSTAX1,
       ISNULL(s.SALESTAX,0)  SALESTAX,
       t.TSTAX   - (ISNULL(s.SALESTAX,0) + ISNULL(s.GENSALETAX,0) ) AS TSTAX,
       t.gtastax - ISNULL(s.Additional_Sales_Tax,0) AS gtastax,
       t.TFEDVAT - ISNULL(s.CEDUTY,0) AS TFEDVAT,
       t.ptamt2,
       t.tamt5,
       t.TAMT3,
       t.TOT_ADD_CUSDUTY -  ISNULL(s.ADDCUSDUTY,0) AS TOT_ADD_CUSDUTY,
       t.WeBOCPTAMT2,
       t.VERSION_ID
       
  FROM (    
SELECT TRACKING_ID,  
       CCLTCD                           AS Collectorate_Code,  
       BETYP                            AS GD_Type,  
       MCHNUM                           AS GD_No,  
       CAST( MCHDATE AS DATE)      AS GD_Date,   
         NULL                             AS ST_Rate,  
       CAST(SUBSTRING(CSHNO, 8, 6) AS BIGINT) AS CDFNO,  
       CONVERT(DATE, CSHDAT, 112)       AS CDFDate,  
       REPLACE(HS_CODE, '.', '') AS HSCode,  
       ISNULL(  
           (  
               CASE   
                    WHEN pctchp = 15  
               AND pctsub BETWEEN 7 AND 18   
                   THEN SUM(ISNULL(CAST((QUANTITY / 1000) AS FLOAT), 0))   
                   ELSE SUM(ISNULL(QUANTITY, 0))   
                   END  
           ),  
           0  
       )                                AS Quantity,  
       QUANTITY_UNIT_CODE               AS UoM,  
       SUM(ISNULL(TPKVAL, 0))           AS TIMPVL,  
       SUM(ISNULL(CUSTOMS_DUTY, 0))     AS TDUTY,  
       SUM(ISNULL(FRF, 0))              AS TFRF,  
       SUM(ISNULL(REGDUTY, 0))          AS REGDUTY,  
       SUM(ISNULL(FEDERAL_EXCISE_DUTY, 0)) AS CEDAMT, -- in one custom as DEDAMT  
       --   SUM(ISNULL(POTHAMT, 0))  AS OTHAMT,  
       0 AS OTHAMT,  
       ISNULL(  
           (  
               CASE   
                    WHEN CSHDAT > '2019-06-30' THEN (SUM(ISNULL(GENSALETAX, 0)) + SUM(ISNULL(SALES_TAX, 0)))
                    ELSE SUM(ISNULL(SALES_TAX, 0))  
               END  
           ),  
           0  
       )                                AS TSTAX,  
       SUM(ISNULL(ADDSALETAX, 0))       AS gtastax,  
       ISNULL(  
           (  
               CASE   
                    WHEN (  
                             pctchp = 72  
                             AND pctsub IN (6, 7, 13, 14, 15, 16, 17, 18, 21, 22, 23, 24, 27, 28, 29)  
                         )  
               OR (pctchp = 15 AND pctsub BETWEEN 7 AND 18)   
                  THEN SUM(  
                      ISNULL(STAX_LEVIED_AS_CED_IN_VAT_MODE, ISNULL(EDIBLE_OIL_CESS, 0))  
                  ) ELSE 0   
                  END  
           ),  
           0  
       )                                AS TFEDVAT,  
       SUM(ISNULL(EDIBLE_OIL_CESS, 0))  AS ptamt2,  
       SUM(ISNULL(SPECIAL_FED, 0))      AS tamt5, ---in one custom only  
       --SUM(ISNULL(PTAMT3, 0))           AS TAMT3, ---this is in case of one custom  
       0 AS TAMT3,  
       SUM(ISNULL(ADDITIONAL_CUSTOM_DUTY, 0)) AS TOT_ADD_CUSDUTY,  
       --ISNULL(bwhtype, 0)               AS bwhtype,  
       ISNULL(  
           (  
               CASE   
                    WHEN pctchp = 15  
               AND pctsub BETWEEN 7 AND 18   
                   THEN SUM(ISNULL(EDIBLE_OIL_CESS, 0)) ELSE 0   
                   END  
           ),  
           0  
       )                                AS WeBOCPTAMT2,
       VERSION_ID
       
FROM   IMPORT_DETAIL_ALL_NEW  
WHERE TRACKING_ID = 26745715
--WHERE  MCHNUM = 103265  
--       AND CONVERT (DATE, MCHDATE, 112)  = '2023-01-02'   
           --BETYP IN ('HC', 'EB', 'EX','DP','TI', 'EL')   OR (BETYP IN ('EI') AND CDFDate >= '2021-06-01') --EI (Export Processing Zone GDs will be allowed from 2021-07-01 as per direction of Ashfaq Ahmad CM (Dev)) Dated 10-02-2022  
GROUP BY  
       TRACKING_ID,  
       CCLTCD,  
       BETYP,  
       MCHNUM,  
       CAST( MCHDATE AS DATE),  
       CAST(SUBSTRING(CSHNO, 8, 6) AS BIGINT),  
       CSHDAT,  
       REPLACE(HS_CODE, '.', ''),  
       PCTCHP,  
       PCTSUB,  
       PCTCOD  ,
       VERSION_ID,
       QUANTITY_UNIT_CODE
             
       --ISNULL(bwhtype, 0)     
       
) AS t  LEFT JOIN (


        SELECT 
    TRACKING_ID,
    HS_CODE,
   VERSION_ID,
    ISNULL([7], 0) AS CUSDUTY, 
    ISNULL([9], 0) AS SALESTAX, 
    ISNULL([10], 0) AS GENSALETAX, 
    ISNULL([11], 0) AS Additional_Sales_Tax, 
    ISNULL([17], 0) AS REGDUTY,
    ISNULL([24], 0) AS CEDUTY,
    ISNULL([26], 0) AS ITAX,
    ISNULL([40], 0) AS ADDCUSDUTY
FROM
    (
        SELECT 
            gisd.TRACKING_ID, 
            gisd.DUTY_ID, 
            gisd.VERSION_ID, 
            gisd.DUTY_AMOUNT,
            idan.HS_CODE
        FROM GD_ITEM_SECUIRTY_DETAILS AS gisd
        INNER JOIN IMPORT_DETAIL_ALL_NEW AS idan 
            ON idan.ITEM_ID = gisd.ITEM_ID
            AND idan.TRACKING_ID = gisd.TRACKING_ID
            AND idan.VERSION_ID = gisd.VERSION_ID
        WHERE  
            gisd.DUTY_ID IN (7, 9, 10, 11, 17, 24, 26, 40) 
            AND gisd.IS_ACTIVE = 1 
           AND idan.TRACKING_ID = 26745715
    ) AS SourceTable
PIVOT
    (
        SUM(DUTY_AMOUNT)  
        FOR DUTY_ID IN ([7], [9], [10], [11], [17], [24], [26], [40])  
    ) AS PivotTable
               )  AS s ON t.TRACKING_ID = s.TRACKING_ID AND t.HSCode = REPLACE( s.HS_CODE,'.','')  AND t.VERSION_ID = s.VERSION_ID 
               
               
) AS temp 
 -----------------------View End


) d
INNER JOIN import_header_all_new h
               ON     d.Collectorate_Code = h.ccltcd
               AND d.GD_Type = h.betyp
               AND d.GD_No = h.mchnum
               AND CONVERT(DATE, d.GD_Date, 112) = CONVERT(DATE, h.mchdate, 112)
               --AND d.cdfno = h.
               --AND d.cdfdate = h.cdfdate
WHERE  ISNULL(h.ntxnum,'0') <> '0'  AND ISNULL(h.ntxnum,'0000000') <> '0000000'
--AND d.GD_No = 103265  AND CONVERT (DATE, d.GD_Date, 112)  = '2023-01-02'   -- specific GD check 
 AND  h.bestat NOT IN ('C', 'E') 
 AND CONVERT (DATE, d.GD_Date, 112)  >= '2022-07-01' --old date '2023-01-01' 
 AND h.TRACKING_ID = 26745715
Group By RIGHT(REPLICATE('0', 7) + h.ntxnum, 7) ,
        --ISNULL(
        --    ISNULL(
        --        RIGHT(REPLICATE('0', 2) + CAST(STRCLT AS VARCHAR), 2) + RIGHT(REPLICATE('0', 2) + CAST(STRCIR AS VARCHAR), 2) 
        --        + RIGHT(REPLICATE('0', 4) + CAST(STRCOM AS VARCHAR), 4) 
        --        + RIGHT(REPLICATE('0', 3) + CAST(STRSRL AS VARCHAR), 3) + RIGHT(REPLICATE('0', 2) + CAST(STRCHK AS VARCHAR), 2),
        --        STRN
        --    ),
        --    ''
        --),
        Collectorate_Code, GD_Type, GD_No, GD_Date,
        --h.CRNNO,
         d.CDFNo, d.CDFDate,HSCode,h.BWHTYP,h.system,
         h.First_Load_Date,       h.LAST_MODIFY_DATE,UPDDAT,h.SEC81, h.TRACKING_ID,h.DECLARATION_TYPE_ID,d.UoM
         
 ) imt

WHERE  NOT  EXISTS (SELECT 1 FROM ExternalDBs.dbo.customs_import_main im with(nolock)     
                                       WHERE imt.GD_No = im.GD_No     
                                             AND  imt.Collectorate_Code = im.Collectorate_Code     
                                             AND ISNULL(imt.GD_Type,'') = ISNULL(im.GD_Type,'')    
                                             AND convert(date,imt.GD_Date,112) = convert(date,im.GD_Date,112)     
                                            -- AND convert(varchar,imt.CDFNO) =convert(varchar,im.CDFNO)    
                                             --AND Convert(date,imt.CDFDATE,112)=Convert(date,im.CDFDATE,112) ---Removing CDF No and date since some numbers are different.09-09-2022    
                                             --AND isnull(imt.Additional_Duty,0)=isnull(im.Additional_Duty,0)    
                                             --AND ISNULL(imt.HSCODE,'') = ISNULL(im.HSCODE,'')    
                                             --AND ISNULL(imt.HSCODE,'') = ISNULL(im.HSCODE,'')    
                                             AND  dbo.RemoveNonNumericCharacters(ISNULL(IMT.HSCODE,'')) = dbo.RemoveNonNumericCharacters(ISNULL(IM.HSCODE , ''))
               
                                                 
      )    
      
       
ALTER TABLE #temp1
ADD APPLICABLE_RATE VARCHAR(1000);          
      
  -------------------------Remove records having details and header having diff values
  
  ----Making one liner records against each GD----------------------------
  SELECT idan.TRACKING_ID,
   idan.CCLTCD, 
   idan.BETYP,
   CONVERT(DATE, idan.GD_DATE, 112) AS GD_DATE,
   idan.MCHNUM ,
   SUM(ISNULL(idan.TPKVAL, 0))                                                 AS TPKVAL,
   SUM(ISNULL(idan.SALES_TAX, 0))                AS SALES_TAX,
   SUM(ISNULL(idan.CUSTOMS_DUTY,0))                                            AS CUSTOMS_DUTY,
   SUM(ISNULL(idan.ADDITIONAL_CUSTOM_DUTY,0))                                  AS ADDITIONAL_CUSTOM_DUTY,
   SUM(ISNULL(idan.GENSALETAX, 0))              AS GENSALETAX,
   SUM(ISNULL(idan.ADDSALETAX, 0))    AS ADDSALETAX,
   SUM(ISNULL(idan.REGDUTY, 0))                                                AS REGDUTY,
   SUM(ISNULL(idan.FEDERAL_EXCISE_DUTY,0))        AS FEDERAL_EXCISE_DUTY,
   SUM(ISNULL(idan.EDIBLE_OIL_CESS,0))                                         AS EDIBLE_OIL_CESS,
   SUM(ISNULL(idan.STAX_LEVIED_AS_CED_IN_VAT_MODE,0))                          AS STAX_LEVIED_AS_CED_IN_VAT_MODE INTO #TempOneLiner
  FROM IMPORT_DETAIL_ALL_NEW AS idan 
   
  WHERE EXISTS (SELECT 1 FROM #temp1 AS  t WHERE  idan.TRACKING_ID = t.TRACKING_ID AND  idan.MCHNUM = t.GD_No   )
  GROUP BY 
   idan.TRACKING_ID,
   idan.CCLTCD,
   idan.BETYP,
   CONVERT(DATE, idan.GD_DATE, 112),
   idan.MCHNUM
   
  ---------------------------------------------------------------------------------
  --DROP TABLE #temp2
  SELECT 
  t.TRACKING_ID,
  t.TPKVAL,
  t.SALES_TAX - s.SALESTAX AS SALESTAX,
  t.CUSTOMS_DUTY - s.CUSDUTY AS CUSDUTY,
  t.ADDITIONAL_CUSTOM_DUTY ,
  t.GENSALETAX - s.GENSALETAX AS GENSALETAX,
  t.ADDSALETAX - s.Additional_Sales_Tax AS ADDSALETAX,
  t.REGDUTY,
  t.FEDERAL_EXCISE_DUTY,
  t.EDIBLE_OIL_CESS,
  t.STAX_LEVIED_AS_CED_IN_VAT_MODE
  INTO #temp2
  FROM #TempOneLiner AS t LEFT JOIN
(
              SELECT tt.TRACKING_ID , SUM (tt.SALESTAX) AS SALESTAX, SUM (tt.GENSALETAX) AS GENSALETAX , SUM(tt.Additional_Sales_Tax) Additional_Sales_Tax, SUM(tt.CUSDUTY) AS    CUSDUTY
              
                 FROM (
        SELECT 
    TRACKING_ID,
    HS_CODE,
    VERSION_ID,
    ISNULL([7], 0) AS CUSDUTY, 
    ISNULL([9], 0) AS SALESTAX, 
    ISNULL([10], 0) AS GENSALETAX, 
    ISNULL([11], 0) AS Additional_Sales_Tax, 
    ISNULL([17], 0) AS REGDUTY,
    ISNULL([24], 0) AS CEDUTY,
    ISNULL([26], 0) AS ITAX,
    ISNULL([40], 0) AS ADDCUSDUTY
FROM
    (
        SELECT 
            gisd.TRACKING_ID, 
            gisd.DUTY_ID, 
            gisd.VERSION_ID, 
            gisd.DUTY_AMOUNT,
            idan.HS_CODE
        FROM GD_ITEM_SECUIRTY_DETAILS AS gisd
        INNER JOIN IMPORT_DETAIL_ALL_NEW AS idan 
            ON idan.ITEM_ID = gisd.ITEM_ID
            AND idan.TRACKING_ID = gisd.TRACKING_ID
            AND idan.VERSION_ID = gisd.VERSION_ID
        WHERE  
            gisd.DUTY_ID IN (7, 9, 10, 11, 17, 24, 26, 40) 
            AND gisd.IS_ACTIVE = 1 
            AND idan.TRACKING_ID = 25383576
          
    ) AS SourceTable
PIVOT
    (
        SUM(DUTY_AMOUNT)  
        FOR DUTY_ID IN ([7], [9], [10], [11], [17], [24], [26], [40])  
    ) AS PivotTable 
               ) AS tt GROUP BY tt.TRACKING_ID
)  AS s ON t.TRACKING_ID = s.TRACKING_ID 
  
  
  ---------------------------------------------------------------------------------
    
 
 ----Missmatch-----Criteria--but not implemented     
 --Commented on 20-02-2025 since not in use
  --SELECT DISTINCT  ihan.TRACKING_ID INTO #TrakingIDs
  --  FROM IMPORT_HEADER_ALL_NEW AS ihan 
  --  INNER JOIN  #temp2  t2
  --ON t2.TRACKING_ID = ihan.TRACKING_ID 
  -- AND (   t2.SALES_TAX <> ihan.SALES_TAX
  --     OR t2.GENSALETAX <> ihan.GENERAL_SALES_TAX 
  --     OR t2.ADDSALETAX  <> ihan.ADDITIONAL_SALES_TAX
  --     OR t2.FEDERAL_EXCISE_DUTY <>  ihan.FED 
  --)
----------------------------------------------------------------
-----------------------------------------------------------------------------------
--Tracking IDs Matching criteria Header and detail----------------------- --------- 
---------------------------------------------------------------------------------
--SELECT * FROM #temp2
--DROP TABLE #TrakingIDsMatched
   SELECT DISTINCT  ihan.TRACKING_ID INTO #TrakingIDsMatched
    FROM IMPORT_HEADER_ALL_NEW AS ihan 
    INNER JOIN  #temp2  t2
  ON t2.TRACKING_ID = ihan.TRACKING_ID 
   AND 
   (
   
                                 (        
                                                                           (ihan.DECLARATION_TYPE_ID = 42  AND  ihan.BETYP  = 'EB')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 43  AND  ihan.BETYP = 'EB')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 47  AND  ihan.BETYP = 'HC')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 79  AND  ihan.BETYP = 'TI')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 80  AND  ihan.BETYP = 'CR')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 85  AND  ihan.BETYP = 'EB')    
                                                             OR (ihan.Declaration_Type_ID = 156 AND  ihan.BETYP = 'EB')    ---Adding as per CRF 136  allowing input adjustment CRM:0001326 Dated 27-06-2024
                                                            OR (ihan.DECLARATION_TYPE_ID = 87  AND  ihan.BETYP = 'HC')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 95  AND  ihan.BETYP = 'EI')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 119 AND  ihan.BETYP = 'EB')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 146 AND  ihan.BETYP = 'FS')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 151 AND  ihan.BETYP = 'EB')   
                                                             OR (ihan.Declaration_Type_ID = 72  AND  ihan.BETYP = 'HC')     ---Adding as per CRF 11 allowing input adjustment on Home cnsumption on TP
                                                            OR (ihan.Declaration_Type_ID = 102 AND  ihan.BETYP = 'EL')    
                                                             OR (ihan.Declaration_Type_ID = 133 AND  ihan.BETYP = 'EL') 
                                                             OR (ihan.Declaration_Type_ID = 115 AND ihan.BETYP = 'EB')      --Dated 29-10-2024 Allowing EX-bond POL GDs for adjustment as per direction of GM SD Shahid Sharif 
                                             )
                                                              AND (   
                                                    ( ISNULL(t2.SALESTAX,0) <= ISNULL(ihan.SALES_TAX,0)            OR ABS(ISNULL(t2.SALESTAX,0)  - ISNULL(ihan.SALES_TAX,0))             < 100) 
                                                And (ISNULL(t2.GENSALETAX,0) <= ISNULL(ihan.GENERAL_SALES_TAX,0)    OR  ABS(ISNULL(t2.GENSALETAX,0) - ISNULL(ihan.GENERAL_SALES_TAX,0))    < 100 )
                                                AND (ISNULL(t2.ADDSALETAX,0) <= ISNULL(ihan.ADDITIONAL_SALES_TAX,0) OR abs(ISNULL(t2.ADDSALETAX,0) - ISNULL(ihan.ADDITIONAL_SALES_TAX,0))  < 100 )
                                                AND (ISNULL(t2.FEDERAL_EXCISE_DUTY,0) <=  ISNULL(ihan.FED ,0)       OR ABS(ISNULL(t2.FEDERAL_EXCISE_DUTY,0) -  ISNULL(ihan.FED ,0))        < 100 )
                                                              )
                                                              
                                 --                                                              AND (   ISNULL(t2.SALESTAX,0)  <= ISNULL(ihan.SALES_TAX,0)
                                 --               And ISNULL(t2.GENSALETAX,0) <= ISNULL(ihan.GENERAL_SALES_TAX,0) 
                                 --               AND ISNULL(t2.ADDSALETAX,0) <= ISNULL(ihan.ADDITIONAL_SALES_TAX,0)
                                 --               AND ISNULL(t2.FEDERAL_EXCISE_DUTY,0) <=  ISNULL(ihan.FED ,0)
                                 --)

               
    
               )
   

---------------------------------------------------------------------------------
--End Matching criteria
-----------------------------------------------------------------------------------  


-----------------------------------------------------------------------------------  
--Tracking IDs Matching criteria Header and detail 
--plus already imported records in Customs import main 
--Dated 20-02-2025
-----------------------------------------------------------------------------------  
SELECT
  t2.Tracking_ID
,SUM(isnull (t2.STaxable_Import_Value,0)) AS STaxable_Import_Value
,SUM(isnull (t2.ST_Paid,0)) AS ST_Paid
,SUM(isnull (t2.VAT_Com_Import,0)) AS VAT_Com_Import
,SUM(isnull (t2.FED_Paid,0)) AS FED_Paid INTO #temp3
FROM (
SELECT t1.TRACKING_ID,t1.DECLARATION_TYPE_ID,t1.Collectorate_Code, t1.GD_Type, t1.GD_No, t1.GD_Date,t1.STaxable_Import_Value,
       t1.ST_Paid, t1.VAT_Com_Import, t1.FED_Paid
  FROM #temp1 AS t1 WHERE EXISTS ( SELECT 1 FROM #TrakingIDsMatched t WHERE t.TRACKING_ID = t1.TRACKING_ID AND t1.NTN = t1.NTN )
UNION 
SELECT cim.Tracking_ID, cim.Declaration_Type_ID, cim.Collectorate_Code,
       cim.GD_Type, cim.GD_No, cim.GD_Date,cim.STaxable_Import_Value, cim.ST_Paid,
       cim.VAT_Com_Import, cim.FED_Paid 
  FROM ExternalDBs.dbo.Customs_Import_Main AS cim WHERE EXISTS ( SELECT 1 FROM #TrakingIDsMatched t WHERE t.TRACKING_ID = cim.TRACKING_ID )
) AS t2  GROUP BY t2.Tracking_ID


SELECT DISTINCT  ihan.TRACKING_ID INTO #TrakingIDsMatched2
    FROM IMPORT_HEADER_ALL_NEW AS ihan 
    INNER JOIN  #temp3  t3
  ON t3.TRACKING_ID = ihan.TRACKING_ID 
   AND 
   
               (
                                 (        
                                                                           (ihan.DECLARATION_TYPE_ID = 42  AND  ihan.BETYP  = 'EB')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 43  AND  ihan.BETYP = 'EB')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 47  AND  ihan.BETYP = 'HC')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 79  AND  ihan.BETYP = 'TI')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 80  AND  ihan.BETYP = 'CR')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 85  AND  ihan.BETYP = 'EB')    
                                                             OR (ihan.Declaration_Type_ID = 156 AND  ihan.BETYP = 'EB')    ---Adding as per CRF 136  allowing input adjustment CRM:0001326 Dated 27-06-2024
                                                            OR (ihan.DECLARATION_TYPE_ID = 87  AND  ihan.BETYP = 'HC')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 95  AND  ihan.BETYP = 'EI')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 119 AND  ihan.BETYP = 'EB')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 146 AND  ihan.BETYP = 'FS')    
                                                             OR (ihan.DECLARATION_TYPE_ID = 151 AND  ihan.BETYP = 'EB')   
                                                             OR (ihan.Declaration_Type_ID = 72  AND  ihan.BETYP = 'HC')     ---Adding as per CRF 11 allowing input adjustment on Home cnsumption on TP
                                                            OR (ihan.Declaration_Type_ID = 102 AND  ihan.BETYP = 'EL')    
                                                             OR (ihan.Declaration_Type_ID = 133 AND  ihan.BETYP = 'EL') 
                                                             OR (ihan.Declaration_Type_ID = 115 AND ihan.BETYP = 'EB')      --Dated 29-10-2024 Allowing EX-bond POL GDs for adjustment as per direction of GM SD Shahid Sharif 
                                             )
                                 --AND (   ISNULL(t3.ST_Paid,0)  = (ISNULL(ihan.SALES_TAX,0) + ISNULL(ihan.GENERAL_SALES_TAX,0))
                                 --              -- And ISNULL(t3.GENSALETAX,0) <= ISNULL(ihan.GENERAL_SALES_TAX,0) 
                                 --               AND ISNULL(t3.VAT_Com_Import,0) = ISNULL(ihan.ADDITIONAL_SALES_TAX,0)
                                 --               AND ISNULL(t3.FED_Paid,0) =  ISNULL(ihan.FED ,0)
                                 --)
                                 
                                                              AND (   (ISNULL(t3.ST_Paid,0)  <= (ISNULL(ihan.SALES_TAX,0) + ISNULL(ihan.GENERAL_SALES_TAX,0)) OR  ABS(ISNULL(t3.ST_Paid,0)  - (ISNULL(ihan.SALES_TAX,0) + ISNULL(ihan.GENERAL_SALES_TAX,0))) <10 )
                                               -- And ISNULL(t3.GENSALETAX,0) <= ISNULL(ihan.GENERAL_SALES_TAX,0) 
                                                AND (ISNULL(t3.VAT_Com_Import,0) <= ISNULL(ihan.ADDITIONAL_SALES_TAX,0) OR ABS(ISNULL(t3.VAT_Com_Import,0) - ISNULL(ihan.ADDITIONAL_SALES_TAX,0)) < 10
                                                AND (ISNULL(t3.FED_Paid,0) <=  ISNULL(ihan.FED ,0) OR ABS(ISNULL(t3.FED_Paid,0) -  ISNULL(ihan.FED ,0) ) <10    )                ---Dated 13-03-2025, making FED zero that is less than Header's FED value 
                                     )
               )
               )
   
-----------------------------------------------------------------------------------  
--End of Tracking IDs Matching criteria Header and detail plus already imported records in Customs import main 
-----------------------------------------------------------------------------------  
-----------------------------------------------------------------------------------  
--Updating rated in temp table Dated 09-04-2025 Edited by Shahid Sharif
-----------------------------------------------------------------------------------  
SELECT
    TRACKING_ID,
    GD_NO_COMPLETE,
    HS_CODE,
    STRING_AGG(RATE_APPLICABLE, ', ') AS Duty_list INTO #tempRates
FROM (
    SELECT DISTINCT
    idr.TRACKING_ID,
    idr.GD_NO_COMPLETE,
    --REPLACE (idr.HS_CODE, '.') AS HS_CODE,
    dbo.RemoveNonNumericCharacters(ISNULL(idr.HS_CODE,'')) AS HS_CODE,
  CONCAT(
        CASE
            WHEN idr.DUTY_SUB_TYPE = '%'
                THEN ROUND(CAST(idr.RATE_APPLICABLE AS FLOAT), 2) * 100
            ELSE idr.RATE_APPLICABLE
        END,
        idr.DUTY_SUB_TYPE
    ) AS RATE_APPLICABLE
FROM
    IMPORT_DUTY_RATE AS idr
WHERE
      idr.DUTY_ID IN (9)  -- Only sales tax will be loaded 9= ST, 10=GST, 11=VAT
       AND EXISTS ( SELECT 1 FROM #temp1 AS t WHERE t.TRACKING_ID = idr.TRACKING_ID)
--    idr.TRACKING_ID = 25204071
--    AND idr.HS_CODE = '8536.2010'
) AS distinct_rates
GROUP BY
    TRACKING_ID,
    GD_NO_COMPLETE,
    HS_CODE;

UPDATE cim SET cim.APPLICABLE_RATE = tr.Duty_list  
 --SELECT *
FROM #temp1 AS cim INNER JOIN #tempRates AS tr ON cim.Tracking_ID = tr.Tracking_ID AND cim.HSCODE = tr.HS_CODE
-----------------------------------------------------------------------------------  
--End Updating rated in temp table
-----------------------------------------------------------------------------------  
 

  --SELECT COUNT(*) FROM temp_Customs_Import_Main_ShahidSE;
  --125315
  
  --DELETE FROM temp_Customs_Import_Main_ShahidSE
  --temp_Customs_Import_Main_ShahidSE
    INSERT INTO Customs_Import_Main (
  NTN
,STRN
,Collectorate_Code
,GD_Type
,GD_No
,GD_Date
,CDFNO
,CDFDATE
,CRN
,ST_Rate
,Quantity
, UoM
,STaxable_Import_Value
,ST_Paid
,VAT_Com_Import
,FED_Paid
,FED_RE1
,Source_ID
,Source_Name
,HSCODE
,FIRST_LOAD_DATE
,LAST_MODIFY_DATE
,BWHTYPE
,Additional_Duty
,UPDDAT
,SEC81
,Declaration_Type_ID
,Declaration_Type_Description
,Tracking_ID
,APPLICABLE_RATE  )

  SELECT * FROM #temp1 AS t1 WHERE EXISTS ( SELECT 1 FROM #TrakingIDsMatched2 t WHERE t.TRACKING_ID = t1.TRACKING_ID ) 
