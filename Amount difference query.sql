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
   SUM(d.Quantity) as Quantity , 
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
 From dbo.Import_detail_all_New d
INNER JOIN dbo.IMPORT_HEADER_ALL_NEW h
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
 AND h.TRACKING_ID IN( 20524863)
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
         h.First_Load_Date,       h.LAST_MODIFY_DATE,UPDDAT,h.SEC81, h.TRACKING_ID,h.DECLARATION_TYPE_ID
         
 ) imt

 WHERE  NOT  EXISTS (SELECT * FROM ExternalDBs.dbo.customs_import_main im with(nolock)     
                                       WHERE imt.GD_No = im.GD_No     
                                            -- AND  imt.Collectorate_Code = im.Collectorate_Code     
                                           --  AND ISNULL(imt.GD_Type,'') = ISNULL(im.GD_Type,'')    
                                             --AND convert(date,imt.GD_Date,112) = convert(date,im.GD_Date,112)     
                                            -- AND convert(varchar,imt.CDFNO) =convert(varchar,im.CDFNO)    
                                             --AND Convert(date,imt.CDFDATE,112)=Convert(date,im.CDFDATE,112) ---Removing CDF No and date since some numbers are different.09-09-2022    
                                             --AND isnull(imt.Additional_Duty,0)=isnull(im.Additional_Duty,0)    
                                             --AND ISNULL(imt.HSCODE,'') = ISNULL(im.HSCODE,'')    
                                             --AND ISNULL(imt.HSCODE,'') = ISNULL(im.HSCODE,'')    
                                             --AND  dbo.RemoveNonNumericCharacters(ISNULL(IMT.HSCODE,'')) = dbo.RemoveNonNumericCharacters(ISNULL(IM.HSCODE , ''))
               
                                                 
      )    
      
      
      
  -------------------------Remove records having details and header having diff values
  
  ----Making one liner records against each GD----------------------------
  SELECT idan.TRACKING_ID,
   idan.CCLTCD, 
   idan.BETYP,
   CONVERT(DATE, idan.GD_DATE, 112) AS GD_DATE,
   idan.MCHNUM ,
   SUM(ISNULL(idan.TPKVAL, 0))                            AS TPKVAL,
   SUM(ISNULL(idan.SALES_TAX, 0))                         AS SALES_TAX,
   SUM(ISNULL(idan.CUSTOMS_DUTY,0))                       AS CUSTOMS_DUTY,
   SUM(ISNULL(idan.ADDITIONAL_CUSTOM_DUTY,0))             AS ADDITIONAL_CUSTOM_DUTY,
   SUM(ISNULL(idan.GENSALETAX, 0))                        AS GENSALETAX,
   SUM(ISNULL(idan.ADDSALETAX, 0))                        AS ADDSALETAX,
   SUM(ISNULL(idan.REGDUTY, 0))                           AS REGDUTY,
   SUM(ISNULL(idan.FEDERAL_EXCISE_DUTY,0))                AS FEDERAL_EXCISE_DUTY,
   SUM(ISNULL(idan.EDIBLE_OIL_CESS,0))                    AS EDIBLE_OIL_CESS,
   SUM(ISNULL(idan.STAX_LEVIED_AS_CED_IN_VAT_MODE,0))      AS STAX_LEVIED_AS_CED_IN_VAT_MODE INTO #temp2
  FROM dbo.IMPORT_DETAIL_ALL_NEW AS idan 
  WHERE EXISTS (SELECT 1 FROM #temp1 AS  t WHERE  idan.TRACKING_ID = t.TRACKING_ID AND  idan.MCHNUM = t.GD_No   )
  GROUP BY 
   idan.TRACKING_ID,
   idan.CCLTCD,
   idan.BETYP,
   CONVERT(DATE, idan.GD_DATE, 112),
   idan.MCHNUM
   
  ---------------------------------------------------------------------------------

 ----Missmatch-----Criteria--but not implemented     
  SELECT DISTINCT  ihan.TRACKING_ID INTO #TrakingIDs
    FROM dbo.IMPORT_HEADER_ALL_NEW AS ihan 
    INNER JOIN  #temp2  t2
  ON t2.TRACKING_ID = ihan.TRACKING_ID 
   AND (   t2.SALES_TAX <> ihan.SALES_TAX
       OR t2.GENSALETAX <> ihan.GENERAL_SALES_TAX 
       OR t2.ADDSALETAX  <> ihan.ADDITIONAL_SALES_TAX
       OR t2.FEDERAL_EXCISE_DUTY <>  ihan.FED 
   )
   
  SELECT * FROM #temp2
