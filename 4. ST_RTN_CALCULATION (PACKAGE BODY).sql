create or replace PACKAGE BODY                    ST_RTN_CALCULATION AS

   Procedure Update_Form_Purchases(p_form_id in Number) AS
    -- BEGIN
   V_Sale_Oil_Sector Number;

BEGIN

Begin
Select NVL(Sum(Vat_Amount),0) Into V_Sale_Oil_Sector
From Iris_Strv.Domestic_Documents where Form_id_sale=p_form_id and doc_Type_id=4
and TRANSACTION_TYPE_ID=180 and Org_id=1 and tax_Type_id=3;

Exception when others then
V_Sale_Oil_Sector:=0;
End; 
    --update IRIS.WF_DATA a set Col_A=0, Col_B=0, COL_C=0 where Amount_Code in ('100101','100102','100213','100408') and a.transaction_id=p_form_id;
        
        Merge Into IRIS.WF_DATA a
        Using
        ( Select  B.Transaction_ID Form_ID, a.Amount_Code, 
       Round ( Case When Amount_Code in ('100101') Then round(GROSS_VALUE,0)
                  When Amount_Code in ('100102') Then GROSS_VALUE_UNREGISTERED
                  When Amount_Code in ('100104') Then GROSS_VALUE_Fixed
                 
                  End)  Col_A,
            Round ( Case When Amount_Code in ('100101') Then round(TAXABLE_VALUE_DP,0)
                  When Amount_Code in ('100102') Then TAXABLE_VALUE_UnRegistered
                  When Amount_Code in ('100104') Then TAXABLE_VALUE_Fixed
                  When Amount_Code in ('100228') Then TAXABLE_VALUE_COTTON_GINNERS
                  End)  Col_b,
           Round ( Case When Amount_Code in ('100101') Then round((VAT_INVOLVED_DP - V_Sale_Oil_Sector),0)
                  When Amount_Code in ('100102') Then VAT_INVOLVED_UnRegistered
                  When Amount_Code in ('100104') Then VAT_INVOLVED_Fixed
                  When Amount_Code in ('100213') Then VAT_WITHHELD_DP
                  When Amount_Code in ('100228') Then VAT_WITHHELD_COTTON_GINNERS
                 -- When Amount_Code in ('100213') Then TOTAL_FED_CHARGED
                  End)  Col_C
    From IRIS.Sa_Amounts a  JOin (SELECT pi.form_ID as transaction_id,

                       SUM (
                       CASE
                          WHEN pi.Purchased_Type IN (130, 131)
                          THEN
                          CASE  WHEN PI.DOC_TYPE_ID = 9
                                                        THEN
                                                             -1*NVL (pi.Purchase_Value, 0)
                                        ELSE NVL (pi.Purchase_Value, 0) END
                          ELSE
                             0
                       END)
                       TAXABLE_VALUE_COTTON_GINNERS,
                    SUM (
                       CASE
                          WHEN pi.Purchased_Type IN (130, 131)
                          THEN
                           CASE  WHEN PI.DOC_TYPE_ID = 9
                                                        THEN
                                                             -1*NVL (PI.VAT_Withheld, 0)
                                        ELSE NVL (PI.VAT_Withheld, 0) END
                             
                          ELSE
                             0
                       END)
                       VAT_WITHHELD_COTTON_GINNERS,
                    SUM (
                       CASE
                          WHEN    Splr_Type = 2
                               OR Splr_Type = 3
                               OR NVL (pi.fixed_asset, 0) = 1
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN pi.Purchased_Type = 11
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN pi.Doc_Type_ID = 7
                                      THEN
                                         0
                                      ELSE
                                         CASE
                                            WHEN     1 = 1 --wf.Tax_Period >= '201307'
                                                 AND ( --pi.Purchased_Type = 2
                                                      --OR
                                                      pi.Purchased_Type = 7 -- OR pi.Purchased_Type = 10
                                                                           )
                                                 AND (   pi.SELLER_Province_ID =
                                                            1
                                                      OR pi.SELLER_Province_ID =
                                                            3
                                                      OR pi.SELLER_Province_ID =
                                                            4)
                                            THEN
                                               0
                                            ---------------------------------------------------------
                                            WHEN /*   wf.Tax_Period >= '201307'
                                                AND wf.Tax_Period <= '201307' */
                                                1     = 1
                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                      OR pi.Purchased_Type = 10)
                                                 AND (   pi.SELLER_Province_ID =
                                                            1
                                                      OR pi.SELLER_Province_ID =
                                                            5 --OR pi.Seller_Province_ID = 3
                                                             --OR pi.Seller_Province_ID = 4
                                                     )
                                            THEN
                                               0
                                            ---------------------------------------------------------

                                            ELSE
                                               CASE
                                                  WHEN pi.Doc_Type_ID = 3
                                                  THEN
  --                                                   NVL (pi.Purchase_Value, 0)
  case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                                                  ELSE
                                                     CASE
                                                        WHEN pi.doc_type_id = 9
                                                        THEN
                                                             -1
  --                                                         * NVL (
  --                                                              pi.Purchase_Value,
  --                                                              0)
  * ( case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end) 
                                                        ELSE
  --                                                         NVL (
  --                                                            pi.Purchase_Value,
  --                                                            0)
  case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                                                     END
                                               END
                                         END
                                   END
                             END
                       END)
                       AS GROSS_VALUE,
                    ------

                    SUM (
                       CASE
                          WHEN NVL (pi.fixed_asset, 0) = 1 
                          THEN
    --                         pi.Purchase_Value
    case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                          ELSE
                             0
                       END)
                       AS GROSS_VALUE_Fixed,
                    SUM (
                       CASE
                          WHEN Splr_Type = 1
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN    pi.Doc_Type_id = 7
                                     OR NVL (pi.fixed_asset, 0) = 1
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN     1 = 1 /*wf.Tax_Period >= '201307'*/
                                           AND (      -- pi.Purchased_Type = 2
                                                --OR
                                                pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
                                                                     )
                                           AND (   pi.Seller_Province_ID = 1
                                                OR pi.Seller_Province_ID = 3
                                                OR pi.Seller_Province_ID = 4)
                                      THEN
                                         0
                                      ---------------------------------------------------------
                                      WHEN     1 = 1 /*wf.Tax_Period >= '201307'*/
                                           AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                OR pi.Purchased_Type = 10)
                                           AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
                                                                         --OR pi.Seller_Province_ID = 4
                                               )
                                      THEN
                                         0
                                      ---------------------------------------------------------

                                      ELSE
                                         CASE
                                            WHEN pi.Doc_Type_id = 3
                                            THEN
   --                                            NVL (pi.Purchase_Value, 0)
   case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                                            ELSE
   --                                            NVL (pi.Purchase_Value, 0)
   case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                                         END
                                   END
                             END
                       END)
                       AS GROSS_VALUE_UnRegistered,
                    SUM (
                       CASE
                          WHEN    Splr_Type = 2
                               OR Splr_Type = 3
                               OR NVL (pi.fixed_asset, 0) = 1
                              -- or NVL (PI.IS_INADMIS, 0) = 1
                              --  or NVL (PI.IS_INADMIS, 0) > 0
                                or NVL (PI.IS_INADMIS, 0) > 0 and NVL(REASON_NON_CRED_ID,0)=0
                              -- or ( NVL (pi.SPLR_TRUST_STATUS, 0) <> 1 and pi.FORM_SI_ID<>'444444444444444487')
                              or ( NVL (pi.SPLR_TRUST_STATUS, 0) <> 1 and pi.FORM_SI_ID not in ('999999999999999987','444444444444444487','219121912191219100'))
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN pi.Purchased_Type = 11
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN pi.Doc_Type_ID = 7
                                      THEN
                                         0
                                      ELSE
                                         CASE
                                            WHEN     1 = 1 --wf.Tax_Period >= '201307'
                                                 AND ( --pi.Purchased_Type = 2
                                                      --OR
                                                      pi.Purchased_Type = 7 -- OR pi.Purchased_Type = 10
                                                                           )
                                                 AND (   pi.SELLER_Province_ID =
                                                            1
                                                      OR pi.SELLER_Province_ID =
                                                            3
                                                      OR pi.SELLER_Province_ID =
                                                            4)
                                            THEN
                                               0
                                            ---------------------------------------------------------
                                            WHEN /*   wf.Tax_Period >= '201307'
                                                AND wf.Tax_Period <= '201307' */
                                                1     = 1
                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                      OR pi.Purchased_Type = 10)
                                                 AND (   pi.SELLER_Province_ID =
                                                            1
                                                      OR pi.SELLER_Province_ID =
                                                            5 --OR pi.Seller_Province_ID = 3
                                                             --OR pi.Seller_Province_ID = 4
                                                     )
                                            THEN
                                               0
                                            ---------------------------------------------------------

                                            ELSE
                                               CASE
                                                  WHEN pi.Doc_Type_ID = 3 AND NVL(PI.VAT_AMOUNT,0)>0
                                                  THEN
    --                                                 NVL (pi.PURCHASE_VALUE , 0)
    case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                                                  ELSE
                                                     CASE
                                                        WHEN pi.doc_type_id = 9 AND NVL(PI.VAT_AMOUNT,0)>0
                                                        THEN
   --                                                          -1
    --                                                       * NVL (
   --                                                             pi.PURCHASE_VALUE,
   --                                                             0)
   -1 * (case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end)
                                                       WHEN NVL(PI.VAT_AMOUNT,0)>0 or pi.rate_id not in (133,123,28,10) THEN-- WHEN NVL(PI.VAT_AMOUNT,0)>0 THEN
  --                                                         NVL (
  --                                                           pi.PURCHASE_VALUE,
  --                                                           0)
  case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                                                        ELSE
                                                           0
                                                     END
                                               END
                                         END
                                   END
                             END
                       END)
                       AS TAXABLE_VALUE_DP,
                    SUM (
                       CASE
                          WHEN NVL (pi.fixed_asset, 0) = 1
                          THEN
                           --  pi.Purchase_Value
                           case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                          ELSE
                             0
                       END)
                       AS TAXABLE_VALUE_Fixed,
                    SUM (
                       CASE
                          WHEN Splr_Type = 1 OR NVL (pi.fixed_asset, 0) = 1
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN    pi.Rate_ID = 10
                                     OR pi.Purchased_Type = 4
                                     OR pi.Purchased_Type = 40
                                     OR pi.Purchased_Type = 6
                                     OR pi.Purchased_Type = 11
                                     OR pi.Cr_Disallowed > 0
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN pi.Doc_Type_id = 7
                                      THEN
                                         0
                                      ELSE
                                         CASE
                                            WHEN     1 = 1 /*wf.Tax_Period >= '201307'*/
                                                 AND ( -- pi.Purchased_Type = 2
                                                      --OR
                                                      pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
                                                                           )
                                                 AND (   pi.Seller_Province_ID =
                                                            1
                                                      OR pi.Seller_Province_ID =
                                                            3
                                                      OR pi.Seller_Province_ID =
                                                            4)
                                            THEN
                                               0
                                            ---------------------------------------------------------
                                            WHEN /* wf.Tax_Period >= '201307'*/
                                                1     = 1
                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                      OR pi.Purchased_Type = 10)
                                                 AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
                                                                               --OR pi.Seller_Province_ID = 4
                                                     )
                                            THEN
                                               0
                                            ---------------------------------------------------------


                                            ELSE
                                               CASE
                                                  WHEN pi.Doc_Type_id = 3
                                                  THEN
                                                  --   -NVL (pi.Purchase_Value,
                                                    --       0)
                                                    -1 * ( case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end)
                                                  ELSE
                                                  --   NVL (pi.Purchase_Value, 0)
                                                  case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                                               END
                                         END
                                   END
                             END
                       END)
                       AS TAXABLE_VALUE_UnRegistered,
                    SUM (
                       CASE
                          WHEN    Splr_Type = 2
                               OR Splr_Type = 3
                               OR NVL (pi.fixed_asset, 0) = 1
                             --  or NVL (PI.IS_INADMIS, 0) = 1
                              --  or NVL (PI.IS_INADMIS, 0) > 0  
                                or NVL (PI.IS_INADMIS, 0) > 0 and NVL(REASON_NON_CRED_ID,0)=0
                             -- or ( NVL (pi.SPLR_TRUST_STATUS, 0) <> 1 and pi.FORM_SI_ID<>'444444444444444487')
                             or ( NVL (pi.SPLR_TRUST_STATUS, 0) <> 1 and pi.FORM_SI_ID not in ('999999999999999987','444444444444444487','219121912191219100'))
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN pi.Purchased_Type = 11
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN pi.Doc_Type_ID = 7
                                      THEN
                                         0
                                      ELSE
                                         CASE
                                            WHEN     1 = 1 --wf.Tax_Period >= '201307'
                                                 AND ( --pi.Purchased_Type = 2
                                                      --OR
                                                      pi.Purchased_Type = 7 -- OR pi.Purchased_Type = 10
                                                                           )
                                                 AND (   pi.SELLER_Province_ID =
                                                            1
                                                      OR pi.SELLER_Province_ID =
                                                            3
                                                      OR pi.SELLER_Province_ID =
                                                            4)
                                            THEN
                                               0
                                            ---------------------------------------------------------
                                            WHEN /*   wf.Tax_Period >= '201307'
                                                AND wf.Tax_Period <= '201307' */
                                                1     = 1
                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                      OR pi.Purchased_Type = 10)
                                                 AND (   pi.SELLER_Province_ID =
                                                            1
                                                      OR pi.SELLER_Province_ID =
                                                            5 --OR pi.Seller_Province_ID = 3
                                                             --OR pi.Seller_Province_ID = 4
                                                     )
                                            THEN
                                               0
                                            ---------------------------------------------------------

                                            ELSE
                                               CASE
                                                  WHEN pi.Doc_Type_ID = 3 AND NVL(PI.VAT_AMOUNT,0)>0
                                                  THEN
                                                     NVL (pi.VAT_AMOUNT , 0)
                                                  ELSE
                                                     CASE
                                                        WHEN pi.doc_type_id = 9 AND NVL(PI.VAT_AMOUNT,0)>0
                                                        THEN
                                                             -1
                                                           * NVL (
                                                                pi.VAT_AMOUNT,
                                                                0)
                                                        ELSE
--                                                           NVL (
--                                                              pi.VAT_AMOUNT,
--                                                              0)
                    NVL(pi.VAT_AMOUNT,0)---Nvl(V_Sale_Oil_Sector,0))
                                                     END
                                               END
                                         END
                                   END
                             END
                       END)
                       AS VAT_INVOLVED_DP,
                    SUM (
                       CASE
                        -- WHEN   NVL (pi.fixed_asset, 0) = 1 and NVL (PI.IS_INADMIS, 0) = 0
                         WHEN   NVL (pi.fixed_asset, 0) = 1 or NVL (PI.IS_INADMIS, 0) > 0 and NVL(REASON_NON_CRED_ID,0)=0
                                and NVL (pi.SPLR_TRUST_STATUS, 0) = 1
                          THEN pi.VAT_Amount
                          ELSE 0
                       END)
                       AS VAT_INVOLVED_Fixed,
                    SUM (
                       CASE
                         -- WHEN Splr_Type = 1 OR NVL (pi.fixed_asset, 0) = 1 or  NVL (PI.IS_INADMIS, 0) = 1
                         -- WHEN Splr_Type = 1 OR NVL (pi.fixed_asset, 0) = 1 or  NVL (PI.IS_INADMIS, 0) > 0
                          WHEN Splr_Type = 1 OR NVL (pi.fixed_asset, 0) = 1 or  NVL (PI.IS_INADMIS, 0) > 0 and NVL(REASON_NON_CRED_ID,0)=0
                          or NVL (pi.SPLR_TRUST_STATUS, 0) <> 1
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN    pi.Rate_ID = 10
                                     OR pi.Rate_ID = 5
                                     OR pi.Purchased_Type = 4
                                     OR pi.Purchased_Type = 40
                                     OR pi.Purchased_Type = 6
                                     OR pi.Purchased_Type = 11
                                     OR pi.Cr_Disallowed > 0
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN pi.Doc_Type_id = 7
                                      THEN
                                         0
                                      ELSE
                                         CASE
                                            WHEN     1 = 1 /*wf.Tax_Period >= '201307'*/
                                                 AND ( --pi.Purchased_Type = 2
                                                      --OR
                                                      pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
                                                                           )
                                                 AND (   pi.Seller_Province_ID =
                                                            1
                                                      OR pi.Seller_Province_ID =
                                                            3
                                                      OR pi.Seller_Province_ID =
                                                            4)
                                            THEN
                                               0
                                            ---------------------------------------------------------
                                            WHEN     1 = 1 /*wf.Tax_Period >= '201307'*/
                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                      OR pi.Purchased_Type = 10)
                                                 AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
                                                                               --OR pi.Seller_Province_ID = 4
                                                     )
                                            THEN
                                               0
                                            ---------------------------------------------------------


                                            ELSE
                                               CASE
                                                  WHEN pi.Doc_Type_id = 3
                                                  THEN
                                                     -ROUND (
                                                         NVL (pi.VAT_Amount, 0),
                                                         0)
                                                  ELSE
                                                     ROUND (
                                                        NVL (pi.VAT_Amount, 0),
                                                        0)
                                               END
                                         END
                                   END
                             END
                       END)
                       AS VAT_INVOLVED_UnRegistered,
                    SUM (
                       CASE
                          WHEN Purchased_Type = 55 AND pi.Rate_ID = 90
                          THEN
                             CASE
                                WHEN pi.Doc_Type_id = 7
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN     1 = 1 /*wf.Tax_Period >= '201307'*/
                                           AND (       --pi.Purchased_Type = 2
                                                --OR
                                                pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
                                                                     )
                                           AND (   pi.Seller_Province_ID = 1
                                                OR pi.Seller_Province_ID = 3
                                                OR pi.Seller_Province_ID = 4)
                                      THEN
                                         0
                                      ---------------------------------------------------------
                                      WHEN     1 = 1 /* wf.Tax_Period >= '201307'*/
                                           AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                OR pi.Purchased_Type = 10)
                                           AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
                                                                         --OR pi.Seller_Province_ID = 4
                                               )
                                      THEN
                                         0
                                      ---------------------------------------------------------

                                      ELSE
                                         CASE
                                            WHEN pi.Doc_Type_id = 3
                                            THEN
                                               -NVL (pi.FED_Charged, 0)
                                            ELSE
                                               NVL (pi.FED_Charged, 0)
                                         END
                                   END
                             END
                          ELSE
                             0
                       END)
                       Total_FED_Charged,
                    SUM (
                       CASE
--                          WHEN PI.Doc_Type_ID = 3 THEN NVL (PI.VAT_WITHHELD, 0)
 --                         ELSE NVL (PI.VAT_WITHHELD, 0)
                         --   WHEN PI.Doc_Type_ID = 7 THEN NVL (PI.VAT_WITHHELD, 0)
-- 14122024                        WHEN PI.Doc_Type_ID = 7 THEN NVL (PI.VAT_WITHHELD, 0) When PI.Form_Si_id=444444444444444487 Then 0 WHEN pi.Purchased_Type IN (130, 131) THEN 0
--                            WHEN PI.Doc_Type_ID = 7 THEN NVL (PI.VAT_WITHHELD, 0) When PI.Form_Si_id=444444444444444487 Then 0 WHEN pi.Purchased_Type IN (130,131,158,143,174,167) THEN 0
--                            --ELSE 0
--                            ELSE NVL (PI.VAT_WITHHELD, 0)
                         WHEN PI.Doc_Type_ID = 7 THEN NVL (PI.VAT_WITHHELD, 0)
                            ELSE 0
                       END)
                       VAT_WITHHELD_DP
               ----

               /** WORKFLOW TABLE JOIN HAS BEEN COMMENTED BY WAJAHAT ABBASI because system
                will be launched in 20210 and calcuation cannot be performed on criteria provided for workflow.**/
               FROM Form_Purchase_Invoices pi
              WHERE  pi.Form_ID = p_form_id
              AND (nvl(pi.org_id,0) = 1
              or (nvl(pi.vat_amount,0) > 0 and nvl(pi.org_id,0) <>1))
             --   AND NVL (PI.IS_INADMIS, 0) = 0 --AND WF.TRANSACTION_ID=:p_form_id
           --AND (Splr_Trust_Status NOT IN (9, 4, 5))
              GROUP BY pi.Form_ID) b On 1=1
    Where Amount_Code in ('100101','100102','100213',/*'100408,'*/'100228')
    
    ) b on (a.Transaction_id=b.Form_ID and a.amount_code=b.amount_code) 
    When Matched Then Update 
--          set a.Col_A=B.Col_A, A.Col_b=B.COl_B, A.Col_C=B.Col_C
            set a.Col_A=round(B.Col_A), A.Col_b=round(B.COl_B), A.Col_C=round(B.Col_C)
    When Not Matched Then 
          Insert (A.Transaction_ID,A.Amount_Code,A.Col_A,A.Col_B,A.COl_C, SOURCE_REGISTRATION_NO_A, SOURCE_REGISTRATION_NO_B
          )
          Values (B.Form_ID,B.Amount_Code,B.Col_A,B.Col_B,B.COl_C,'0','0');
          COMMIT;

  EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Form_Purchases');
          ROLLBACK;  

  END Update_Form_Purchases;
  --------------------------------------------------------
  --Procedure for 6a in-admissible amount calculation
  
  Procedure Update_Amount_Code_100109 (p_form_id in Number) AS
  
  v_bus_act_iris VARCHAR2(20);
  v_period date;
  BEGIN
  
  begin
  select nvl(bus_act_iris,0) into v_bus_act_iris 
    from IRIS.REGISTRATION r join IRIS.WORKFLOW w on R.REGISTRATION_NO = W.REGISTRATION_NO
   where W.TRANSACTION_ID = p_form_id;
   
   Exception when others then
     v_bus_act_iris := 0;
  end;
 
  /*  select * from iris_strv.domestic_documents
   where seller_reg_no in ('0712242', '0801137','2748840','1543137','9014201','2228080','2972920','3011207','3016682','3041094','3044052','3048930','3557321','3801689') 
    and extra_tax>0 and buyer_reg_no is null;*/
  
                                    
   /*Select si.FORM_ID ,'100109' AMOUNT_CODE,
    round(sum(case when si.buyer_type=2  then si.sale_Value end )/sum(si.sale_value)*sum(pi.vat_amount))  Col_c
   from iris_strv.form_sale_invoices si join iris_strv.form_purchase_invoices pi on 1=1
    join iris_strv.domestic_documents dd on si.FORM_ID =dd.form_id_sale 
  where  si.FORM_ID = p_form_id
     and (invoice_source <>1 or  si.rate_id not in (28,133) or v_bus_act_iris not like '%6%') 
     /* NVL(SUM(Case When (v_bus_act_iris like '%1%' and B.BUYER_TYPE = 2) Then (B.VAT_AMOUNT / 100) * 80
           WHEN (v_bus_act_iris not like '%1%' and B.BUYER_TYPE = 2) Then (B.VAT_AMOUNT / 100) * 90
           WHEN (v_bus_act_iris like '%6%' and b.SALE_VALUE <= 100000  and B.BUYER_TYPE = 2) THEN B.VAT_AMOUNT
           WHEN (b.rate_id in (28,133)) THEN B.VAT_AMOUNT
      End),0)  Col_C
    From FORM_SALE_INVOICES b 
                   --    Join R.REGISTRATION_NO = B.BUYER_REGNO*/
   
   -- GROUP BY si.FORM_ID *
--    SELECT DISTINCT FORM_ID , AMOUNT_CODE,COL_C
--FROM 
--(
--SELECT 
--si.FORM_ID ,'100109' AMOUNT_CODE,ROUND(SALE_VALUE_UNR/TOTAL_SALE_VALUE*INPUT) COL_C
--FROM 
--(Select 
--SI.FORM_ID,SUM(CASE WHEN BUYER_TYPE=2 THEN SALE_VALUE ELSE 0 END) SALE_VALUE_UNR, SUM(SALE_VALUE) TOTAL_SALE_VALUE
-- from   iris_strv.form_sale_invoices si 
--GROUP BY SI.FORM_ID ) SI
--JOIN (
--SELECT PI.FORM_ID,SUM(VAT_AMOUNT) INPUT
--FROM IRIS_STRV.form_purchase_invoices PI
--GROUP BY FORM_ID ) PI ON SI.FORM_ID=PI.FORM_ID ) SI
--JOIN IRIS_STRV.DOMESTIC_DOCUMENTS DD on si.FORM_ID =dd.form_ID_SALE 
--LEFT JOIN IRIS_STRV.REF_VAT_SMDISCOS DIS ON DIS.REGISTRATION_NO = DD.SELLER_REG_NO  
--where  si.FORM_ID = p_form_id
--and invoice_source <>1 
--and DD.rate_id not in (28,133) 
--and COL_C =CASE WHEN v_bus_act_iris  like '%6%' AND COL_C<100000 THEN 0 ELSE COL_C END
--and DD.SALE_VALUE = case when (DIS.REGISTRATION_NO = DD.SELLER_REG_NO AND NVL(DD.EXTRA_TAX,0) > 0 AND (DD.BUYER_REG_NO IS NULL OR DD.BUYER_CNIC IS NULL)) THEN 0 ELSE DD.SALE_VALUE END
--    
if v_period < to_date('01-JUL-2022') then

   Merge Into IRIS.WF_DATA a
   Using 
   (
       -- SELECT SI.TRNSACTION_ID,'100109' AMOUNT_CODE,ROUND(SALE_VALUE_UNR/TOTAL_SALE_VALUE*INPUT) COL_C
       SELECT SI.TRNSACTION_ID,'100109' AMOUNT_CODE,case when TOTAL_SALE_VALUE = 0 or ROUND(SALE_VALUE_UNR / TOTAL_SALE_VALUE * INPUT) <0 then 0
                                             else ROUND(SALE_VALUE_UNR / TOTAL_SALE_VALUE * INPUT) end COL_C 
           FROM 
            (
            select Form_id_Sale TRNSACTION_ID, 
                    Sum(Case when 
                                     (Buyer_Type_id in (2,4) and  (Buyer_Reg_No is Null or NVL(dd.BUYER_VERIFICATION_STATUS,3)=3) and Buyer_CNIC is Null
                                     ) 
                                and  Nvl(Invoice_Source,0)<>1   --Post
                                and  DD.rate_id not in (28,133)  --Exemption
                               -- and  (v_bus_act_iris like '%6%' and Sale_Value>100000) --Retailers
                                 and  ( (v_bus_act_iris Not like '%6%' and 1=1) or (v_bus_act_iris like '%6%' and Sale_Value>100000)) --Retailers
                                and  ( (Dis.Registration_No is null and 1=1 ) or (Dis.Registration_No is Not Null and Nvl(Extra_Tax,0)=0) ) --Utility Companies
                                and  (VRG.Registration_No is Null ) --Exclusing List Maintain 6a
                        Then Sale_Value Else 0 End
                        ) SALE_VALUE_UNR,
                   Sum(Sale_Value) TOTAL_SALE_VALUE
            From iris_Strv.Domestic_Documents dd
            Left Join IRIS_STRV.SA_VAT_SMDISCOS DIS ON DIS.REGISTRATION_NO = DD.SELLER_REG_NO 
            Left Join IRIS_STRV.VAT_RULE_GRNTORREVACCESSTONTN VRG On VRG.ruleid=32 And VRG.REGISTRATION_NO = DD.SELLER_REG_NO 
            Where 
                dd.form_id_sale=p_form_id 
            and dd.doc_Status in (2,5)
            and dd.doc_Type_id = 4
            and Ddoc_id in (Select SI.Ddoc_id from iris_strv.form_sale_invoices si Where Si.Form_id=p_form_id)
            
            group by Form_id_Sale
            ) SI
         JOIN (
               SELECT WD.TRANSACTION_ID FORM_ID,nvl(MAX(COL_C),0) INPUT
                FROM IRIS.WF_DATA WD
                where WD.TRANSACTION_ID=p_form_id
                AND AMOUNT_CODE='100105'
                GROUP BY TRANSACTION_ID
            ) PI ON SI.TRNSACTION_ID=PI.FORM_ID 

--                SELECT PI.FORM_ID,SUM(VAT_AMOUNT) INPUT
--                FROM IRIS_STRV.form_purchase_invoices PI
--                where Pi.form_id=p_form_id
--                GROUP BY FORM_ID 
--             )PI ON SI.TRNSACTION_ID=PI.FORM_ID 
             
    ) b 
      on (a.Transaction_ID=b.TRNSACTION_ID  and a.amount_code=b.amount_code) 
    
    When Matched Then Update 
          set A.Col_C = Nvl(b.COl_C,0)
          
    When Not Matched Then 
          Insert (A.Transaction_ID,A.Amount_Code,A.Col_A,A.Col_B,A.COl_C,SOURCE_REGISTRATION_NO_A, SOURCE_REGISTRATION_NO_B)
          Values (B.TRNSACTION_ID,B.Amount_Code,0,0,B.COl_C,0,0);
           else --if v_period < to_date('01-JUL-2022') then
     
   Merge Into IRIS.WF_DATA a
   Using 
   (
       -- SELECT SI.TRNSACTION_ID,'100109' AMOUNT_CODE,ROUND(SALE_VALUE_UNR/TOTAL_SALE_VALUE*INPUT) COL_C
       SELECT SI.TRNSACTION_ID,'100109' AMOUNT_CODE,case when TOTAL_SALE_VALUE = 0 or ROUND(SALE_VALUE_UNR / TOTAL_SALE_VALUE * INPUT) <0 then 0
                                             else ROUND(SALE_VALUE_UNR / TOTAL_SALE_VALUE * INPUT) end COL_C 
           FROM 
            (
            select Form_id_Sale TRNSACTION_ID, 
                    Sum(Case when 
                                     (Buyer_Type_id in (5) and  (Buyer_Reg_No is Null or NVL(dd.BUYER_VERIFICATION_STATUS,3)=3) and Buyer_CNIC is Null
                                     ) 
                                and  Nvl(Invoice_Source,0)<>1   --Pos
                                and  DD.rate_id not in (28,133)  --Exemption
                               -- and  (v_bus_act_iris like '%6%' and Sale_Value>100000) --Retailers
                                 and  ( (v_bus_act_iris Not like '%6%' and 1=1) or (v_bus_act_iris like '%6%' and Sale_Value>100000)) --Retailers
                                and  ( (Dis.Registration_No is null and 1=1 ) or (Dis.Registration_No is Not Null and Nvl(Extra_Tax,0)=0) ) --Utility Companies
                                and  (VRG.Registration_No is Null ) --Exclusing List Maintain 6a
                        Then Sale_Value Else 0 End
                        ) SALE_VALUE_UNR,
                   Sum(Sale_Value) TOTAL_SALE_VALUE
            From iris_Strv.Domestic_Documents dd
            Left Join IRIS_STRV.SA_VAT_SMDISCOS DIS ON DIS.REGISTRATION_NO = DD.SELLER_REG_NO 
            Left Join IRIS_STRV.VAT_RULE_GRNTORREVACCESSTONTN VRG On VRG.ruleid=32 And VRG.REGISTRATION_NO = DD.SELLER_REG_NO 
            Where 
                dd.form_id_sale=p_form_id 
            and dd.doc_Status in (2,5)
            and dd.doc_Type_id = 4
            and dd.buyer_type_id = 5
            and (v_bus_act_iris like '%1%' or v_bus_act_iris like '%2%')
            and Ddoc_id in (Select SI.Ddoc_id from iris_strv.form_sale_invoices si Where Si.Form_id=p_form_id)
            
            group by Form_id_Sale
            ) SI
         JOIN (
               SELECT WD.TRANSACTION_ID FORM_ID,nvl(MAX(COL_C),0) INPUT
                FROM IRIS.WF_DATA WD
                where WD.TRANSACTION_ID=p_form_id
                AND AMOUNT_CODE='100105'
                GROUP BY TRANSACTION_ID
            ) PI ON SI.TRNSACTION_ID=PI.FORM_ID 

--                SELECT PI.FORM_ID,SUM(VAT_AMOUNT) INPUT
--                FROM IRIS_STRV.form_purchase_invoices PI
--                where Pi.form_id=p_form_id
--                GROUP BY FORM_ID 
--             )PI ON SI.TRNSACTION_ID=PI.FORM_ID 
             
    ) b 
      on (a.Transaction_ID=b.TRNSACTION_ID  and a.amount_code=b.amount_code) 
    
    When Matched Then Update 
          set A.Col_C = Nvl(b.COl_C,0)
          
    When Not Matched Then 
          Insert (A.Transaction_ID,A.Amount_Code,A.Col_A,A.Col_B,A.COl_C,SOURCE_REGISTRATION_NO_A, SOURCE_REGISTRATION_NO_B)
          Values (B.TRNSACTION_ID,B.Amount_Code,0,0,B.COl_C,0,0);
          
    end if;

    

   -- end if; --if v_bus_act_iris = 0 then
    
    COMMIT; 
   EXCEPTION WHEN OTHERS THEN
        IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || ' v_bus_act_iris '||v_bus_act_iris ||
                                     ', ERROR-' || SQLERRM,
                                     'SYSTEM',
                                     'ST_RTN_CALCULATION.Update_Amount_Code_100109');
  END Update_Amount_Code_100109; 
  --------------------------------------------------------
  Procedure Update_Form_Import (p_form_id in Number) AS
  BEGIN
      
     -- update IRIS.WF_DATA a set Col_A=0, Col_B=0, COL_C=0 where Amount_Code in ('100103','100104') and a.transaction_id=p_form_id;
  
       Merge Into IRIS.WF_DATA a
        Using
        ( Select  B.Transaction_ID Form_ID, a.Amount_Code, 
       Round(Case When Amount_Code in ('100103') Then GROSS_VALUE 
                  When Amount_Code in ('100104') Then GROSS_VALUE_Fixed
                  End)  Col_A,
            --Case When Amount_Code in ('100101') Then TAXABLE_VALUE  old
              Round(Case When Amount_Code in ('100103') Then TAXABLE_VALUE 
                  When Amount_Code in ('100104') Then TAXABLE_VALUE_Fixed
                  End)  Col_b,
            --Case When Amount_Code in ('100101') Then VAT_INVOLVED old
              Round(Case When Amount_Code in ('100103') Then VAT_INVOLVED 
                  When Amount_Code in ('100104') Then VAT_INVOLVED_Fixed
                  End)  Col_C
    From IRIS.Sa_Amounts a  JOin (SELECT fgd.FORM_ID AS TRANSACTION_ID,
            SUM (
               CASE
                  WHEN    Imp_Type = 13
                       OR Imp_Type = 50
                       OR Imp_Type = 51
                       OR Imp_Type = 52
                       OR NVL (fgd.IS_FIXED_ASSET, 0) = 1
                  --OR Imp_Type = 58

                  THEN
                     0
                  ELSE
                     Imp_Value
               END)
               Gross_VALUE,
            SUM (
               CASE
                  WHEN    Imp_Type = 13
                       OR Imp_Type = 14
                       OR Rate_ID = 17
                       OR GD_Type = 19
                       OR GD_Type = 20
                       OR Imp_Type = 50
                       OR Imp_Type = 51
                       OR Imp_Type = 52
                       --OR Imp_Type = 58
                       OR Imp_Type = 60
                       OR GD_Type = 25
                       OR NVL (fgd.IS_FIXED_ASSET, 0) = 1
                     Or NVL (fgd.IS_INADMISSIBLE, 0) = 1 and NVL (fgd.REASON_NON_CREDIT_INPUT, 0) = 0
                  THEN
                     0
                  ELSE
                     Imp_Value
               END)
               TAXABLE_VALUE,
            SUM (
               CASE
                  WHEN    Imp_Type = 13
                       OR Imp_Type = 14
                       OR Rate_ID = 17
                       --OR Rate_ID = 13
                       OR Imp_Type = 50
                       OR Imp_Type = 51
                       OR Imp_Type = 52
                       OR Imp_Type = 58
                       --OR NVL (fgd.IS_FIXED_ASSET, 0) = 1 Or NVL (fgd.IS_INADMISSIBLE, 0) = 1
                       OR NVL (fgd.IS_FIXED_ASSET, 0) = 1 Or NVL (fgd.IS_INADMISSIBLE, 0) = 1 and NVL (fgd.REASON_NON_CREDIT_INPUT, 0) = 0
                  THEN
                     0
                  ELSE
                       NVL (Imp_TAX, 0)
                     + NVL (vat_commercial_imp, 0)
                     +                                                  --CASE
                       --WHEN
                       --df.Tax_Period <= '201310'
                       --THEN
                       --   0
                       --ELSE
                       CASE
                          WHEN (Imp_Type = 60 OR Imp_Type = 61) THEN Imp_FED --61 = Non Manufactures allowed by FBR
                          ELSE 0
                       END
               --END
               END)
               VAT_INVOLVED,
            SUM (
               CASE
                  WHEN    Imp_Type = 50
                       OR Imp_Type = 51
                       OR Imp_Type = 52
                       OR Imp_Type = 58
                       OR Imp_Type = 60
                  THEN
                     0
                  ELSE
                     NVL (vat_commercial_imp, 0)
               END)
               Spec_VAT,
            SUM (
               CASE
                  WHEN NVL (fgd.IS_FIXED_ASSET, 0) = 1 THEN Imp_Value
                  ELSE 0
               END)
               Gross_VALUE_Fixed,
            SUM (
               CASE
                  WHEN NVL (fgd.IS_FIXED_ASSET, 0) = 1 THEN Imp_Value
                  ELSE 0
               END)
               TAXABLE_VALUE_Fixed,
            SUM (
               CASE
                  WHEN NVL (fgd.IS_FIXED_ASSET, 0) = 1
                  THEN
                     NVL (IMP_FED, 0) + NVL (IMP_FED_RE, 0) + NVL (IMP_TAX, 0)
                  ELSE
                     0
               END)
               VAT_INVOLVED_Fixed,
            SUM (
               CASE
                  WHEN Imp_Type = 58 THEN NVL (Imp_TAX, 0) + NVL (vat_commercial_imp, 0)
                  ELSE 0
               END)
               TotalSalesTax_Palm,
            SUM (CASE WHEN Imp_Type = 58 THEN NVL (Imp_TAX, 0) ELSE 0 END)
               TotalImportTax_Palm,
            SUM (CASE WHEN Imp_Type = 58 THEN NVL (Imp_FED, 0) ELSE 0 END)
               TotalImportFED_Palm
       FROM Form_GDI_DETAILS fgd                   
      WHERE 1 = 1  
        AND fgd.form_id = p_form_id      
        AND fgd.CASE_STATUS_CODE = 1 
        ---AND nvl(FGD.IMP_TAX,0) > 0
        AND (nvl(FGD.IMP_TAX,0) > 0 or NVL(FGD.CLAIM_ORG_ID,0)=1)

        --AND NVL (fgd.IS_INADMISSIBLE, 0) = 0

   GROUP BY fgd.FORM_ID) b On 1=1 
    and Amount_Code in ('100103')
    
    ) b on (a.Transaction_ID=b.Form_ID    and a.amount_code=b.amount_code) 
    When Matched Then Update 
          set a.Col_A=Nvl(round(b.Col_A),0), 
              A.Col_b=Nvl(round(b.Col_B),0), 
              A.Col_C=Nvl(round(b.COl_C),0)
    When Not Matched Then 
          Insert (A.Transaction_ID,A.Amount_Code,A.Col_A,A.Col_B,A.COl_C,SOURCE_REGISTRATION_NO_A, SOURCE_REGISTRATION_NO_B)
          Values (B.Form_ID,B.Amount_Code,B.Col_A,B.Col_B,B.COl_C,0,0);
          COMMIT;

  EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Form_Import');
          ROLLBACK; 

  End Update_Form_Import;
  --------------------------------------------------------
  Procedure Update_Form_Sales(p_form_id in Number) AS
  BEGIN
  
       -- update IRIS.WF_DATA a set Col_A=0, Col_B=0, COL_C=0 where 
       -- Amount_Code in ('100201','100202','100204','100221','100223','100207','100217','100208','100209','100225')
       -- and a.transaction_id=p_form_id;
        
        Merge Into IRIS.WF_DATA a
        Using
        ( Select  B.Form_id Form_ID, a.Amount_Code, 
             
      Round (Case  When Amount_Code in ('100201') Then GROSS_VALUE 
              When Amount_Code in ('100202') Then GROSS_VALUE_REDUCED
              When Amount_Code in ('100204') Then Null
              When Amount_Code in ('100221') Then Null
              When Amount_Code in ('100223') Then Null
              When Amount_Code in ('100207') Then Electric_qty
               When Amount_Code in ('100217') Then Null
               When Amount_Code in ('100208') Then ReRoll_Qty
               When Amount_Code in ('100209') Then RemeltableScrapQty
               When Amount_Code in ('100225') Then Electric_qtyToMarbleInd
               WHEN AMOUNT_CODE IN ('100222') THEN NULL
              End)  Col_A,
           Round( Case When Amount_Code in ('100201') Then TAXABLE_VALUE
                  When Amount_Code in ('100202') Then TAXABLE_VALUE_REDUCED
                  When Amount_Code in ('100223') Then TAXABLE_VALUE_ELECRETAILER
                  When Amount_Code in ('100217') Then Null --ELECTRIC_TO_CNG_STATION_VAL
                  When Amount_Code in ('100204') Then Null
                  When Amount_Code in ('100221') Then Null
                  When Amount_Code in ('100207') Then Null
                  When Amount_Code in ('100208') Then Null
                  When Amount_Code in ('100209') Then Null
                  When Amount_Code in ('100225') Then null
                  WHEN AMOUNT_CODE IN ('100222') THEN NULL
                  End)  Col_b,
            Round(Case When Amount_Code in ('100201') Then VAT_INVOLVED 
                  When Amount_Code in ('100202') Then VAT_INVOLVED_REDUCED
                  When Amount_Code in ('100204') Then EXTRA_VAT
                  When Amount_Code in ('100221') Then FURTHER_TAX_UNREGISTERED
                  WHEN AMOUNT_CODE IN ('100222') THEN EXTRA_VAT
                  When Amount_Code in ('100223') Then VAT_INVOLVED_ELECRETAILER
                  When Amount_Code in ('100207') Then ELECTRIC_AMOUNT
                   When Amount_Code in ('100217') Then Null --ELECTRIC_TO_CNG_STATION_TAX
                   When Amount_Code in ('100208') Then ReRoll_Amount
                   When Amount_Code in ('100209') Then RemeltableScrapAmount
                   When Amount_Code in ('100225') Then Electric_AmountToMarbleInd
                   When Amount_Code in ('100210') Then VAT_WITHHELD        
                  End)  Col_C
    From IRIS.Sa_Amounts a  JOin ( SELECT si.form_id,
            tax_period,
/*            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.sale_type = 57
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.doc_type_id = 5
                              THEN
                                 sale_value
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 10
                                    THEN
                                       -1 * sale_value
                                    ELSE
                                       sale_value
                                 END
                           END
                     END
               END)
               gross_value,*/
               SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
 --22102022                       WHEN si.sale_type = 57
                            WHEN si.sale_type in  (57,62,138) THEN ---Remove Sale Type 62 Electricity supply to retailer 26-09-22 as per CRF-65

 --22102022                       THEN
                           0
                        ------------------------sro 78,81,82 check---------------------------------------------------
                                  ELSE
                                  CASE WHEN  sro_id in (372,392) and SRO_ITEM_ID in (18145,18148,18149)
                                  THEN 
                                   0
                        ------------------------sro 78,81,82 check end-----------------------------------------------
                        ELSE
                           CASE
                              WHEN si.doc_type_id = 5
                              THEN
                                 sale_value
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 10
                                    THEN
                                       -1 * sale_value
                                    ELSE
                                       sale_value
                                 END
                           END
                     END
               END
            
            END)
               gross_value,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.sale_type != 59
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.doc_type_id = 5 THEN sale_value
                              ELSE sale_value
                           END
                     END
               END)
               gross_value_palm,
/*            SUM (
               CASE
                  WHEN     si.doc_type_id = 4
                       AND si.rate_id IN (SELECT rate_id
                                            FROM SA_VAT_RATE_CODE
                                           WHERE     annexure_id = 3
                                                 AND rate_value < 17)
                  THEN
                     sale_value
                  ELSE
                     0
               END)
               gross_value_reduced,*/
               SUM (
               CASE
                  ------------------------sro 78,81,82 check---------------------------------------------------
                  WHEN  sro_id in (372,392) and SRO_ITEM_ID in (18145,18148,18149)
                                  THEN 
                                   0
                  ------------------------sro 78,81,82 check END---------------------------------------------------
                  -----ADD BELOW CODE AFTER LINE NO. 1083
---------------Implemented as per CRF-63------------------------------------------

WHEN  si.sale_type = 138 
THEN
0
                  WHEN     si.doc_type_id = 4
                       AND si.rate_id IN (SELECT rate_id
                                            FROM SA_VAT_RATE_CODE
                                           WHERE     annexure_id = 3
                                                 AND rate_value < 17)   --18
                  THEN
                     sale_value
                  ELSE
                     0
               END)
               gross_value_reduced,
/*            SUM (
               CASE
                  WHEN    si.sale_type = 19
                       OR si.sale_type = 87 --For seed it will be zero under SRO 188
                       OR si.sale_type = 57
                       OR si.rate_id = 28
                       ---OR si.sale_type = 62
                       OR si.sale_type = 81 --------------Exclude exampt value form Taxable value
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       sale_value
                                    ELSE
                                       CASE
                                          WHEN si.doc_type_id = 10
                                          THEN
                                             -1 * sale_value
                                          ELSE
                                             sale_value
                                       END
                                 END
                           END
                     END
               END)
               taxable_value,*/
               SUM (
               CASE
                  WHEN    si.sale_type = 19
                       OR si.sale_type = 87 --For seed it will be zero under SRO 188
                       OR si.sale_type = 57
                       OR si.rate_id = 28
                       ---OR si.sale_type = 62
                       OR si.sale_type = 81 --------------Exclude exampt value form Taxable value
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
 --22102022                             WHEN si.sale_type = 57
                                WHEN si.sale_type in  (57,62,138) THEN ---Remove Sale Type 62 Electricity supply to retailer 26-09-22 as per CRF-65

--22102022                              THEN
                                 0
                              ELSE
                             ------------------------sro 78,81,82 check---------------------------------------------------
                                 CASE
                              WHEN  sro_id in (372,392) and SRO_ITEM_ID in (18145,18148,18149)
                                  THEN 
                                   0
                              ------------------------sro 78,81,82 check END-----------------------------------------------
                               ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       sale_value
                                    ELSE
                                       CASE
                                          WHEN si.doc_type_id = 10
                                          THEN
                                             -1 * sale_value
                                          ELSE
                                             sale_value
                                       END
                                 END
                           END
                     END
               END
             END)
               taxable_value,
            SUM (
               CASE
                  WHEN si.rate_id <> 48
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5 THEN SALE_VALUE
                                    ELSE sale_value
                                 END
                           END
                     END
               END)
               taxable_value_25per,
            SUM (
               CASE
                  WHEN si.rate_id <> 93
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5 THEN sale_value
                                    ELSE sale_value
                                 END
                           END
                     END
               END)
               taxable_value_26per,
            SUM (
               CASE
                  WHEN si.buyer_type = 1
                  THEN
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       NVL (sale_value, 0)
                                    ELSE
                                       NVL (sale_value, 0)
                                 END
                           END
                     END
                  ELSE
                     0
               END)
               taxable_value_popup_reg_1,
            SUM (
               CASE
                  WHEN si.buyer_type = 2
                  THEN
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN    NVL (si.buyer_ntn, '') <> ''
                                   OR NVL (si.buyer_cnic, '') <> ''
                              THEN
                                 CASE
                                    WHEN si.sale_type = 57
                                    THEN
                                       0
                                    ELSE
                                       CASE
                                          WHEN si.doc_type_id = 5
                                          THEN
                                             NVL (sale_value, 0)
                                          ELSE
                                             NVL (sale_value, 0)
                                       END
                                 END
                              ELSE
                                 0
                           END
                     END
                  ELSE
                     0
               END)
               taxable_value_popup_unreg_2,
            SUM (
               CASE
                  WHEN si.buyer_type = 2
                  THEN
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN     NVL (si.buyer_ntn, '') = ''
                                   AND NVL (si.buyer_cnic, '') = ''
                              THEN
                                 CASE
                                    WHEN si.sale_type = 57
                                    THEN
                                       0
                                    ELSE
                                       CASE
                                          WHEN si.doc_type_id = 5
                                          THEN
                                             NVL (sale_value, 0)
                                          ELSE
                                             NVL (sale_value, 0)
                                       END
                                 END
                              ELSE
                                 0
                           END
                     END
                  ELSE
                     0
               END)
               taxable_value_popup_unreg_3,
/*            SUM (
               CASE
                  WHEN     si.doc_type_id = 4
                       AND si.rate_id IN (SELECT rate_id
                                            FROM SA_VAT_RATE_CODE
                                           WHERE     annexure_id = 3
                                                 AND rate_value < 17)
                  THEN
                     sale_value
                  ELSE
                     0
               END)
               taxable_value_reduced,*/
               SUM (
               CASE
                  ------------------------sro 78,81,82 check---------------------------------------------------
                  WHEN  sro_id in (372,392) and SRO_ITEM_ID in (18145,18148,18149)
                                  THEN 
                                   0
                  ------------------------sro 78,81,82 check END-----------------------------------------------
                  -----------------Implemented as per CRF-63----------------------------------------
                            WHEN  si.sale_type = 138 
                            THEN 
                             0
                  WHEN     si.doc_type_id = 4
                       AND si.rate_id IN (SELECT rate_id
                                            FROM SA_VAT_RATE_CODE
                                           WHERE     annexure_id = 3
                                                 AND rate_value < 17)  --18
                  THEN
                     sale_value
                  ELSE
                     0
               END)
               taxable_value_reduced,
            SUM (
               CASE
                  WHEN    si.rate_id = 147 AND si.sale_type = 62 --Calculate value for Electric supply to retailer
                       OR si.rate_id = 110 AND si.sale_type = 62 --Calculate value for Electric supply to retailer
                  THEN
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5 THEN sale_value
                                    ELSE sale_value
                                 END
                           END
                     END
                  ELSE
                     0
               END)
               taxable_value_elecretailer,
/*            SUM (
               CASE
                  WHEN    si.sale_type = 19
                       OR si.sale_type = 87 --For seed it will be zero under SRO 188
                       OR si.sale_type = 57
                       OR si.sale_type = 76
                       OR si.sale_type = 78
                       OR si.sale_type = 41
                       OR si.sale_type = 42
                       OR si.sale_type = 49
                       OR si.rate_id = 21
                       OR si.rate_id = 28
                       ---OR si.sale_type = 62
                       OR si.sale_type = 111           --------------- Marble,
                       OR si.sale_type = 113   ---------------- Reolable Scrap
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       ROUND (NVL (vat_amount, 0), 0)
                                    ELSE
                                       CASE
                                          WHEN si.doc_type_id = 10
                                          THEN
                                               -1
                                             * ROUND (NVL (vat_amount, 0), 0)
                                          ELSE
                                             ROUND (NVL (vat_amount, 0), 0)
                                       END
                                 END
                           END
                     END
               END)
               vat_involved, */
               SUM (
               CASE
                  WHEN    si.sale_type = 19
                       OR si.sale_type = 87 --For seed it will be zero under SRO 188
                       OR si.sale_type = 57
                       OR si.sale_type = 76
                       OR si.sale_type = 78
                       OR si.sale_type = 41
                       OR si.sale_type = 42
                       OR si.sale_type = 49
                       OR si.rate_id = 21
                       OR si.rate_id = 28
                       ---OR si.sale_type = 62
                       OR si.sale_type = 111           --------------- Marble,
                       OR si.sale_type = 113   ---------------- Reolable Scrap
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              --WHEN si.sale_type = 57
                              WHEN si.sale_type in  (57,62) ---Remove sale type 62 Electricity supply to retailer 16-12-22 and crf-80
                              THEN
                                 0
                              ELSE
                                ------------------------sro 78,81,82 check---------------------------------------------------
                                 CASE
                              WHEN  sro_id in (372,392) and SRO_ITEM_ID in (18145,18148,18149)
                                  THEN 
                                   0
                                 ------------------------sro 78,81,82 check END-----------------------------------------------
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       ROUND (NVL (vat_amount, 0), 0)
                                    ELSE
                                       CASE
                                          WHEN si.doc_type_id = 10
                                          THEN
                                               -1
                                             * ROUND (NVL (vat_amount, 0), 0)
                                          ELSE
                                             ROUND (NVL (vat_amount, 0), 0)
                                       END
                                 END
                           END
                     END
               END
          END)
          vat_involved,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.sale_type <> 62
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                     round(  NVL (si.vat_amount, 0),0)
                                    ELSE
                                     round(  NVL (si.vat_amount, 0),0)
                                 END
                           END
                     END
               END)
               vat_involved_elecretailer,
            SUM (
               CASE
                  WHEN si.sale_type <> 49 OR si.rate_id = 21 OR si.rate_id = 28
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       ROUND (NVL (vat_amount, 0), 0)
                                    ELSE
                                       ROUND (NVL (vat_amount, 0), 0)
                                 END
                           END
                     END
               END)
               vat_involved_adjustment,
            SUM (
               CASE
                  WHEN si.rate_id <> 48
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       ROUND (NVL (vat_amount, 0), 0)
                                    ELSE
                                       ROUND (NVL (vat_amount, 0), 0)
                                 END
                           END
                     END
               END)
               vat_involved_25per,
            SUM (
               CASE
                  WHEN si.rate_id <> 93
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       ROUND (NVL (vat_amount, 0), 0)
                                    ELSE
                                       ROUND (NVL (vat_amount, 0), 0)
                                 END
                           END
                     END
               END)
               vat_involved_26per,
            SUM (
               CASE
                  WHEN sale_type = 18
                  THEN
                     CASE
                        WHEN si.rate_id = 21 OR si.rate_id = 28
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.doc_type_id = 7
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.sale_type = 57
                                    THEN
                                       0
                                    ELSE
                                       CASE
                                          WHEN si.doc_type_id = 5
                                          THEN
                                             ROUND (NVL (vat_amount, 0), 0)
                                          ELSE
                                             ROUND (NVL (vat_amount, 0), 0)
                                       END
                                 END
                           END
                     END
                  ELSE
                     0
               END)
               vat_involved_services,
            SUM (
               CASE
                  WHEN sale_type = 25
                  THEN
                     CASE
                        WHEN    si.rate_id = 26
                             OR si.rate_id = 27
                             OR si.rate_id = 54
                        THEN
                           CASE
                              WHEN si.doc_type_id = 7
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.sale_type = 57
                                    THEN
                                       0
                                    ELSE
                                       CASE
                                          WHEN si.doc_type_id = 5
                                          THEN
                                             ROUND (NVL (vat_amount, 0), 0)
                                          ELSE
                                             ROUND (NVL (vat_amount, 0), 0)
                                       END
                                 END
                           END
                        ELSE
                           0
                     END
                  ELSE
                     0
               END)
               vat_involved_servicesreduced,
            SUM (
               CASE
                  WHEN sale_type = 21 OR sale_type = 22
                  THEN
                     CASE
                        WHEN si.rate_id = 21 OR si.rate_id = 28
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.doc_type_id = 7
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.sale_type = 57
                                    THEN
                                       0
                                    ELSE
                                       CASE
                                          WHEN si.doc_type_id = 5
                                          THEN
                                             ROUND (NVL (vat_amount, 0), 0)
                                          ELSE
                                             ROUND (NVL (vat_amount, 0), 0)
                                       END
                                 END
                           END
                     END
                  ELSE
                     0
               END)
               vat_involved_fed_in_st_mode,
            SUM (
               CASE
                  WHEN sale_type = 22
                  THEN
                     CASE
                        WHEN si.rate_id = 21 OR si.rate_id = 28
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.doc_type_id = 7
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.sale_type = 57
                                    THEN
                                       0
                                    ELSE
                                       CASE
                                          WHEN si.doc_type_id = 5
                                          THEN
                                             ROUND (NVL (vat_amount, 0), 0)
                                          ELSE
                                             ROUND (NVL (vat_amount, 0), 0)
                                       END
                                 END
                           END
                     END
                  ELSE
                     0
               END)
               vat_involved_fed_st_mode_srvs,
           /* SUM (
               CASE
                  WHEN     si.doc_type_id = 4
                       AND si.rate_id IN (SELECT rate_id
                                            FROM SA_VAT_RATE_CODE
                                           WHERE     annexure_id = 3
                                                 AND rate_value < 17)
                  THEN
                     ROUND (NVL (vat_amount, 0), 0)
                  ELSE
                     0
               END)
               vat_involved_reduced,*/
               SUM (
               CASE
                  ------------------------sro 78,81,82 check---------------------------------------------------
                  WHEN  sro_id in (372,392) and SRO_ITEM_ID in (18145,18148,18149)
                                  THEN 
                                   0
                  ------------------------sro 78,81,82 check END-----------------------------------------------
                  WHEN     si.doc_type_id = 4
                       AND si.rate_id IN (SELECT rate_id
                                            FROM SA_VAT_RATE_CODE
                                           WHERE     annexure_id = 3
                                                 AND rate_value < 17)   --18
                  THEN
                     ROUND (NVL (vat_amount, 0), 0)
                  ELSE
                     0
               END)
               vat_involved_reduced,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.sale_type = 57
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.doc_type_id = 4 THEN NVL (extra_tax, 0)
                              ELSE NVL (extra_tax, 0)
                           END
                     END
               END)
               extra_vat,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN (si.sale_type = 76 OR si.sale_type = 41)
                        THEN
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       NVL (si.quantity, 0)
                                    ELSE
                                       NVL (si.quantity, 0)
                                 END
                           END
                        ELSE
                           0
                     END
               END)
               electric_qty,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN (si.sale_type = 76 OR si.sale_type = 41)
                        THEN
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       NVL (si.vat_amount, 0)
                                    ELSE
                                       NVL (si.vat_amount, 0)
                                 END
                           END
                        ELSE
                           0
                     END
               END)
               electric_amount,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN (si.sale_type = 78 OR si.sale_type = 42)
                        THEN
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       NVL (si.quantity, 0)
                                    ELSE
                                       NVL (si.quantity, 0)
                                 END
                           END
                        ELSE
                           0
                     END
               END)
               reroll_qty,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN (si.sale_type = 78 OR si.sale_type = 42)
                        THEN
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       round(  NVL (si.vat_amount, 0),0)
                                    ELSE
                                       round(  NVL (si.vat_amount, 0),0)
                                 END
                           END
                        ELSE
                           0
                     END
               END)
               reroll_amount,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN (si.sale_type = 111) THEN NVL (si.quantity, 0)
                        ELSE 0
                     END
               END)
               electric_qtytomarbleind,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN (si.sale_type = 111) THEN round(  NVL (si.vat_amount, 0),0)
                        ELSE 0
                     END
               END)
               electric_amounttomarbleind,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN (si.sale_type = 113) THEN NVL (si.quantity, 0)
                        ELSE 0
                     END
               END)
               remeltablescrapqty,
            SUM (
               CASE
                  WHEN si.doc_type_id = 7
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN (si.sale_type = 113) THEN round(  NVL (si.vat_amount, 0),0)
                        ELSE 0
                     END
               END)
               remeltablescrapamount,
            SUM (
               CASE
                  WHEN si.sale_type = 57
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 5 THEN vat_withheld
                        WHEN si.doc_type_id = 10  THEN -1*vat_withheld
                        WHEN si.doc_type_id = 4 and si.sale_type not in (130,131) THEN 0
                        ELSE vat_withheld
                     END
               END)
               vat_withheld,
            SUM (
               CASE
                  WHEN wf.tax_period >= '201306' --and dbo.fn_isutilitycompany(wf.computer_no) = 0 then 0 need discussion
                                                AND 0 = 0
                  THEN
                     0
                  ELSE
                     CASE
                        WHEN si.doc_type_id = 7
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN si.sale_type = 57
                              THEN
                                 0
                              ELSE
                                 CASE
                                    WHEN si.doc_type_id = 5
                                    THEN
                                       NVL (extra_tax, 0)
                                    ELSE
                                       NVL (extra_tax, 0)
                                 END
                           END
                     END
               END)
               extratax_desco,
            SUM (
               ROUND (
                  (CASE
                      WHEN si.sale_type = 57
                      THEN
                         0
                      ELSE
                         CASE
                            WHEN si.doc_type_id = 5 THEN NVL (further_tax, 0)
                            ELSE NVL (further_tax, 0)
                         END
                   END),
                  0))
               further_tax,
            SUM (
               ROUND (
                  (CASE
                      WHEN si.sale_type = 57
                      THEN
                         0
                      ELSE
                         CASE
--                            WHEN (si.doc_type_id in (4,9) AND si.buyer_type = 2) --Add Debit Note as well
WHEN (si.doc_type_id in (4,9))  --its temporary change on 12-08-2022 01:05 PM
                            THEN
                               NVL (si.further_tax, 0)
                            ELSE
                               0
                         END
                   END),
                  0))
               FURTHER_TAX_UNREGISTERED,
            SUM (
               ROUND (
                  (CASE
                      WHEN si.sale_type = 57
                      THEN
                         0
                      ELSE
                         CASE
                            WHEN si.doc_type_id = 5
                            THEN
                               NVL (total_valueofsales, 0)
                            ELSE
                               NVL (total_valueofsales, 0)
                         END
                   END),
                  0))
               total_valueofsales,
            --Calculating vat_amount for SRO188(I)/2015
            SUM (
               ROUND (
                  (CASE
                      WHEN si.sale_type = 87 THEN --AND SI.SRO_ID = 94 --For seed it under SRO 188
                                                 NVL (si.vat_amount, 0)
                      ELSE 0
                   END),
                  0))
               sro188,
            SUM (
               CASE
                  WHEN si.sale_type = 77 AND si.doc_type_id = 4
                  THEN
                     round(NVL (si.vat_amount, 0),0)
                  ELSE
                     0
               END)
               ELECTRIC_TO_CNG_STATION_TAX,
            SUM (
               CASE
                  WHEN si.sale_type = 77 AND si.doc_type_id = 4
                  THEN
                     NVL (sale_value, 0)
                  ELSE
                     0
               END)
               ELECTRIC_TO_CNG_STATION_VAL
       FROM form_sale_invoices si
            INNER JOIN IRIS.WORKFLOW wf
               ON wf.transaction_id = si.form_id
       where si.form_id = p_form_id
       and nvl(SI.ORG_ID,1) = 1
   GROUP BY si.form_id, wf.tax_period) b On 1=1
    Where 
    Amount_Code in ('100201','100202','100204','100221','100222','100223','100207','100210','100217'/*,'100208','100209'*/,'100225')

    
    ) b on (a.Transaction_ID=b.Form_ID    and a.amount_code=b.amount_code) 
    When Matched Then Update 
---          set a.Col_A=B.Col_A, A.Col_b=B.COl_B, A.Col_C=B.Col_C
             set a.Col_A=round(B.Col_A), A.Col_b=round(B.COl_B), A.Col_C=round(B.Col_C)
    When Not Matched Then 
          Insert (A.Transaction_ID,A.Amount_Code,A.Col_A,A.Col_B,A.COl_C,SOURCE_REGISTRATION_NO_A, SOURCE_REGISTRATION_NO_B)
          Values (B.Form_ID,B.Amount_Code,B.Col_A,B.Col_B,B.COl_C,0,0);
      COMMIT;

  EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Form_Sales');
          ROLLBACK;  
       
  END Update_Form_Sales;
  PROCEDURE Update_Annex_I_Data  (p_form_id in Number) As
      
  BEGIN
     
 
  MERGE INTO IRIS.WF_DATA A
  USING (
  Select  B.FORM_ID Form_ID, a.Amount_Code, 
       Round ( Case When Amount_Code in ('100101') Then round(DIFF_VALUEEXSTAX_A,0)  --Changes done for annex - I
                  When Amount_Code in ('100102') Then round(DIFF_VALUEEXSTAX_A_UNREG,0) 
                When Amount_Code in ('100201') Then round(DIFF_VALUEEXSTAX_C,0) --Changes done for annex - I
                When Amount_Code in ('100202') Then round(DIFF_VALUEEXSTAX_C_REDUCE,0)
                When Amount_Code in ('100206') Then round(DIFF_VALUEEXSTAX_10A,0)
                  End)  Col_A,
            Round( Case When Amount_Code in ('100101') Then round(DIFF_VALUEEXSTAX_A,0)  --Changes done for annex - I
                  When Amount_Code in ('100102') Then round(DIFF_VALUEEXSTAX_A_UNREG,0) 
                  When Amount_Code in ('100201') Then round(DIFF_VALUEEXSTAX_C,0)  --Changes done for annex - I
                  When Amount_Code in ('100202') Then round(DIFF_VALUEEXSTAX_C_REDUCE,0)  --Changes done for annex - I
                   When Amount_Code in ('100206') Then round(DIFF_VALUEEXSTAX_10A,0)
                  End)  Col_B,
           Round ( Case When Amount_Code in ('100101') Then round(DIFF_STAXFED_ST_A,0)
                     When Amount_Code in ('100102') Then round(DIFF_STAXFED_ST_A_UNREG,0)
                      When Amount_Code in ('100201') Then round(DIFF_STAXFED_ST_C,0)  
                      When Amount_Code in ('100202') Then round(DIFF_STAXFED_ST_C_REDUCE,0)         
                        When Amount_Code in ('100210') Then round(DIFF_STWH_C,0)      
                        WHEN AMOUNT_CODE IN ('100222') THEN round( DIFF_EXTRA_TAX_C   ,0)    
                        When Amount_Code in ('100221') Then round(DIFF_FURTHER_TAX_C,0)
                          When Amount_Code in ('100206') Then round(DIFF_STAXFED_ST_10A,0)
                  End)  Col_C
    From IRIS.Sa_Amounts a  JOIN 
  (Select  FORM_ID,
    SUM(CASE WHEN ANNEXURE_ID=1 AND DOC_TYPE_ID=10  AND NVL(BUYER_TYPE_ID,0)=1 THEN ABS(DIFF_VALUEEXSTAX) ELSE 0 END) - SUM(CASE WHEN ANNEXURE_ID=1 AND DOC_TYPE_ID=9 AND NVL(BUYER_TYPE_ID,0)=1  THEN DIFF_VALUEEXSTAX ELSE 0 END) DIFF_VALUEEXSTAX_A,
    SUM(CASE WHEN ANNEXURE_ID=1 AND DOC_TYPE_ID=10 AND NVL(BUYER_TYPE_ID,0)<>1 THEN ABS(DIFF_VALUEEXSTAX) ELSE 0 END) - SUM(CASE WHEN ANNEXURE_ID=1 AND DOC_TYPE_ID=9 AND NVL(BUYER_TYPE_ID,0)<>1  THEN DIFF_VALUEEXSTAX ELSE 0 END) DIFF_VALUEEXSTAX_A_UNREG,
    SUM(CASE WHEN ANNEXURE_ID=1 AND DOC_TYPE_ID=10 AND NVL(BUYER_TYPE_ID,0)=1 THEN ABS(DIFF_STAXFED_ST) ELSE 0 END) - SUM(CASE WHEN ANNEXURE_ID=1 AND DOC_TYPE_ID=9 AND NVL(BUYER_TYPE_ID,0)=1 THEN DIFF_STAXFED_ST ELSE 0 END) DIFF_STAXFED_ST_A,
    SUM(CASE WHEN ANNEXURE_ID=1 AND DOC_TYPE_ID=10 AND NVL(BUYER_TYPE_ID,0)<>1  THEN ABS(DIFF_STAXFED_ST) ELSE 0 END) - SUM(CASE WHEN ANNEXURE_ID=1 AND DOC_TYPE_ID=9 AND NVL(BUYER_TYPE_ID,0)<>1  THEN DIFF_STAXFED_ST ELSE 0 END) DIFF_STAXFED_ST_A_UNREG,

--  SUM(ABS(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=9 THEN DIFF_VALUEEXSTAX ELSE 0 END)) - SUM(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=10 THEN DIFF_VALUEEXSTAX ELSE 0 END) DIFF_VALUEEXSTAX_C,
--  SUM(ABS(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=9 THEN DIFF_STAXFED_ST ELSE 0 END)) - SUM(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=10 THEN DIFF_STAXFED_ST ELSE 0 END) DIFF_STAXFED_ST_C,

    SUM(ABS(CASE WHEN sro_id in (372,392,440) and SRO_ITEM_ID in (18145,18148,18149,18155) THEN 0
    WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=9 THEN DIFF_VALUEEXSTAX ELSE 0 END)) - SUM(CASE WHEN sro_id in (372,392,440) and SRO_ITEM_ID in (18145,18148,18149,18155) THEN 0 WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=10 THEN DIFF_VALUEEXSTAX ELSE 0 END) DIFF_VALUEEXSTAX_C,
    SUM(ABS(CASE WHEN sro_id in (372,392,440) and SRO_ITEM_ID in (18145,18148,18149,18155) THEN 0
    WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=9 THEN DIFF_STAXFED_ST ELSE 0 END)) - SUM(CASE WHEN sro_id in (372,392,440) and SRO_ITEM_ID in (18145,18148,18149,18155) THEN 0 WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=10 THEN DIFF_STAXFED_ST ELSE 0 END) DIFF_STAXFED_ST_C,

  SUM(  CASE    WHEN  sro_id in (372,392) and SRO_ITEM_ID in (18145,18148,18149)
                                THEN 
                                 0
                               WHEN  SALE_PURCHASE_TYPE = 138
                                THEN
                                 0
                               WHEN 
                                    rate_id IN
                                    (SELECT rate_id
                                       FROM SA_VAT_RATE_CODE
                                      WHERE annexure_id = 3
                                        AND rate_value < 18) THEN
                               CASE WHEN DOC_TYPE_ID=10 and annexure_id = 3  THEN -1*  DIFF_VALUEEXSTAX
                                    WHEN DOC_TYPE_ID=9 and annexure_id = 3  THEN   abs(DIFF_VALUEEXSTAX)
                               ELSE 0 END
                               ELSE
                                0 END  )  DIFF_VALUEEXSTAX_C_REDUCE,
  SUM(  CASE    WHEN  sro_id in (372,392) and SRO_ITEM_ID in (18145,18148,18149)
                                THEN 
                                 0
                               WHEN  SALE_PURCHASE_TYPE = 138
                                THEN
                                 0
                               WHEN 
                                    rate_id IN
                                    (SELECT rate_id
                                       FROM SA_VAT_RATE_CODE
                                      WHERE annexure_id = 3
                                        AND rate_value < 18) THEN
                               CASE WHEN DOC_TYPE_ID=10 and annexure_id = 3 THEN -1*  DIFF_STAXFED_ST
                                    WHEN DOC_TYPE_ID=9 and annexure_id = 3  THEN   abs(DIFF_STAXFED_ST)
                               ELSE 0 END
                               ELSE
                                0 END  )  DIFF_STAXFED_ST_C_REDUCE,


   SUM(ABS(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=9 THEN DIFF_FURTHER_TAX ELSE 0 END)) -  SUM(ABS(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=10 THEN DIFF_FURTHER_TAX ELSE 0 END))  DIFF_FURTHER_TAX_C,

   SUM(ABS(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=9  AND SALE_PURCHASE_TYPE <>  57 THEN DIFF_STWH ELSE 0 END)) - SUM(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=10  AND SALE_PURCHASE_TYPE <>  57 THEN DIFF_STWH ELSE 0 END)  DIFF_STWH_C,


 SUM(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=9 AND sro_id in (372,392,440) AND   SRO_ITEM_ID in (18145,18148,18149,18155) THEN abs(DIFF_VALUEEXSTAX) ELSE 0 END) - SUM(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=10 AND sro_id in (372,392,440) AND   SRO_ITEM_ID in (18145,18148,18149,18155) THEN DIFF_VALUEEXSTAX ELSE 0 END) DIFF_VALUEEXSTAX_10A,
 SUM(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=9 AND sro_id in (372,392,440) AND   SRO_ITEM_ID in (18145,18148,18149,18155) THEN abs(DIFF_STAXFED_ST) ELSE 0 END) - SUM(CASE WHEN ANNEXURE_ID=3 AND DOC_TYPE_ID=10 AND sro_id in (372,392,440) AND   SRO_ITEM_ID in (18145,18148,18149,18155) THEN DIFF_STAXFED_ST ELSE 0 END) DIFF_STAXFED_ST_10A,


    SUM(
    CASE
                        WHEN SALE_PURCHASE_TYPE = 57
                        THEN
                           0
                        ELSE
                           CASE
                              WHEN  ANNEXURE_ID=3 AND doc_type_id = 9 THEN ABS(NVL(DIFF_EXTRA_TAX, 0))
                              WHEN  ANNEXURE_ID=3 AND doc_type_id = 10 THEN -1* NVL(DIFF_EXTRA_TAX, 0)
                              ELSE 0
                           END
                     END

   ) DIFF_EXTRA_TAX_C

    from form_dcn_details 
    where form_id=p_form_id
    and nvl(org_id,1) = 1
    GROUP BY FORM_ID
    )B ON 1=1
    Where Amount_Code in ('100101','100102','100201','100202','100206','100222','100217','100221')
  
   ) B  on (a.Transaction_ID=b.Form_ID    and a.amount_code=b.amount_code) 
    When Matched Then Update 
---          set a.Col_A=B.Col_A, A.Col_b=B.COl_B, A.Col_C=B.Col_C
        --     set a.Col_A=NVL(a.Col_A,0)+round(B.Col_A), A.Col_b=NVL(a.Col_B,0)+round(B.COl_B), A.Col_C=NVL(a.Col_C,0)+round(B.Col_C)
             set a.Col_A=NVL(a.Col_A,0)+round(nvl(B.Col_A,0)), A.Col_b=NVL(a.Col_B,0)+round(nvl(B.COl_B,0)), A.Col_C=NVL(a.Col_C,0)+round(nvl(B.Col_C,0))
    When Not Matched Then 
          Insert (A.Transaction_ID,A.Amount_Code,A.Col_A,A.Col_B,A.COl_C,SOURCE_REGISTRATION_NO_A, SOURCE_REGISTRATION_NO_B)
--          Values (B.Form_ID,B.Amount_Code,B.Col_A,B.Col_B,B.COl_C,0,0);
            Values (B.Form_ID,B.Amount_Code,nvl(B.Col_A,0),nvl(B.Col_B,0),nvl(B.COl_C,0),0,0);
  
  COMMIT;
  
  EXCEPTION
    WHEN OTHERS THEN
      IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || ' ERROR-' ||
                                   SQLERRM,
                                   'SYSTEM',
                                   'ST_RTN_CALCULATION.UPDATE_ANNEX_I_DATA');

  End UPDATE_ANNEX_I_DATA;
  
  PROCEDURE Update_Amount_code_100219 (p_form_id in Number) As
  l_row_count number(10) :=0;
  l_total_tax number(25,4) :=0;
  l_total_tax2 number(25,4) :=0;
  l_row_14b number(25,4) :=0;

  Begin
  
 
   Begin
    SELECT NVL(sum(col_c),0) INTO l_total_tax  FROM IRIS.WF_DATA WHERE amount_code = '100217' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_total_tax :=0;
    END;
    
    Begin
        SELECT NVL(sum(col_c),0) INTO l_total_tax2  FROM IRIS.WF_DATA WHERE amount_code = '100218' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_total_tax2 :=0;
    END;
    -- (14 - 14a)
    l_row_14b := nvl(l_total_tax,0) - nvl(l_total_tax2,0);
  
  SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100219' and transaction_id = p_form_id;
  
  IF ( l_row_count = 0 ) THEN
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100219',l_row_14b,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = l_row_14b WHERE amount_code = '100219' and transaction_id = p_form_id;
  END IF;

  Commit;
  EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100219');
          ROLLBACK; 

  End Update_Amount_code_100219;
  
  
  PROCEDURE Update_Amount_code_100205 (p_form_id in Number) As
  l_row_count number(10) :=0;
  
 
  l_row_15 number :=0;

  Begin
  
 
   Begin
   
     ---New Code 15. Output Tax = 9+14a+19 + 20
    ---Old Code 15. Output Tax = 9+14a

    SELECT NVL(round(sum(col_c)),0) INTO l_row_15
    FROM IRIS.WF_DATA
    WHERE amount_code in ('100201', '100209','100208','100218')
    and transaction_id = p_form_id;
    
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_row_15 :=0;
    END;
   
  
  SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100205' and transaction_id = p_form_id;
  
  IF ( l_row_count = 0 ) THEN
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100205',l_row_15,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = l_row_15 WHERE amount_code = '100205' and transaction_id = p_form_id;
  END IF;

 Commit;
 EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100205');
          ROLLBACK; 

  End Update_Amount_code_100205;
  
  
   PROCEDURE Update_Amount_code_100211 (p_form_id in Number) As
  l_row_count number(10) :=0;
  l_total_tax number(25,4) :=0;
  l_total_tax2 number(25,4) :=0;
  l_row_17 number(25,4) :=0;

  Begin
  
 
   Begin
    SELECT sum(col_c) INTO l_total_tax  FROM IRIS.WF_DATA WHERE amount_code = '100205' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_total_tax :=0;
    END;
    
    Begin
        SELECT sum(col_c) INTO l_total_tax2  FROM IRIS.WF_DATA WHERE amount_code = '100210' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_total_tax2 :=0;
    END;
   -- 17 - Accumulated Debit = (15 - 16)
    l_row_17 := nvl(l_total_tax,0) - nvl(l_total_tax2,0);
  
  SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100211' and transaction_id = p_form_id;
  
  IF ( l_row_count = 0 ) THEN
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100211',l_row_17,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = l_row_17 WHERE amount_code = '100211' and transaction_id = p_form_id;
  END IF;

  Commit;
  EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100211');
          ROLLBACK; 

  End Update_Amount_code_100211;
 
  PROCEDURE Update_Amount_code_100401 (p_form_id in Number) As
  l_row_count_100401 number :=0;
  l_row_count_100501 number :=0;
  l_total_tax number :=0;
  l_total_tax2 number :=0;
  l_total_tax3 number:=0;
  l_row_32 number :=0;
  
  l_row_B02366  number :=0;
  l_row_B02367  number :=0;
  l_row_B02341  number :=0;

  Begin
  
 
   Begin
    SELECT sum(col_c) INTO l_total_tax  FROM IRIS.WF_DATA WHERE amount_code = '100211' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_total_tax :=0;
    END;
    
    Begin
        SELECT sum(col_c) INTO l_total_tax2  FROM IRIS.WF_DATA WHERE amount_code = '100302' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_total_tax2 :=0;
    END;
    
    Begin
        --SELECT sum(col_c) INTO l_total_tax3  FROM IRIS.WF_DATA WHERE amount_code in ('100209','100208','100227','100219','100223','100228','100213','100214','100221','100222') and source_registration_no_b='0' and transaction_id = p_form_id;
   SELECT sum(col_c) INTO l_total_tax3  FROM IRIS.WF_DATA WHERE amount_code in ('100206','100227','100219','100223','100228','100213','100214','100221','100222') and source_registration_no_b='0' and transaction_id = p_form_id;


   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_total_tax3 :=0;
    END;
    
    -- l_row_B02366
    Begin
    SELECT sum(col_a) INTO l_row_B02366  FROM IRIS.WF_DATA WHERE amount_code = '100502' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_row_B02366 :=0;
    END;
    -- l_row_B02367
    Begin
    SELECT sum(col_a) INTO l_row_B02367  FROM IRIS.WF_DATA WHERE amount_code = '100503' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_row_B02367 :=0;
    END;
   -- 32 - Sales Tax Payable [if 17 > 25 then (17 - 25); otherwise zero] + [12+ 14b + 18+ 21 + 22 + 23+23a+23b]
   
    l_row_32:= case when (NVL(l_total_tax,0)>NVL(l_total_tax2,0)) THEN (NVL(l_total_tax,0)-NVL(l_total_tax2,0)) ELSE 0 END;
   
    l_row_32 :=ROUND(l_row_32 +NVL(l_total_tax3,0));
    l_row_B02341 := l_row_32; /* - (nvl(l_row_B02366,0)+nvl(l_row_B02367,0));*/
 
  SELECT count(*) INTO l_row_count_100401 FROM IRIS.WF_DATA WHERE amount_code = '100401' and transaction_id = p_form_id;
  
  SELECT count(*) INTO l_row_count_100501 FROM IRIS.WF_DATA WHERE amount_code = '100501' and transaction_id = p_form_id;
  
  IF ( l_row_count_100401 = 0 ) THEN
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100401',l_row_32,0,0);
    
        
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = l_row_32 WHERE amount_code = '100401' and transaction_id = p_form_id;
  END IF;
   
     
  IF ( l_row_count_100501 = 0 ) THEN    
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_A,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100501',l_row_B02341,0,0);
    
  ELSE    
    UPDATE IRIS.WF_DATA SET COL_A = l_row_B02341
     WHERE amount_code = '100501' and transaction_id = p_form_id;   
     
  END IF;

  Commit;
  EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100401');
          ROLLBACK; 

  End Update_Amount_code_100401;
  
  Procedure Update_Amount_Code_100107 (p_form_id in Number) As
  
   v_colC_pur number; 
   v_colC_imp number; 

  BEGIN
    
     

      select nvl(sum(Round(pi.CR_DISALLOWED)),0)                    
          into  v_colC_pur    
        from IRIS_STRV.Form_Purchase_Invoices pi  
     where 1=1
        and  pi.form_id=p_form_id
--        and nvl(org_id,1) in (1)
        and (nvl(org_id,1) in (1) Or Nvl(Claim_Org_id,0)=1)
        and Nvl(Pi.IS_INADMIS,0) >0;


        select nvl(sum(Round(g.NON_CREDIT_INPUT)),0) into v_colC_imp
         from IRIS_STRV.Form_Gdi_Details g
         where 1=1
            and g.form_id=p_form_id
         --  and nvl(org_id,1) in (1)
         and (nvl(org_id,1) in (1) Or Nvl(Claim_Org_id,0)=1)
           and nvl(g.IS_INADMISSIBLE,0) > 0;


  Merge Into IRIS.Wf_data a
    using (Select p_form_id Transaction_id,
                  '100107' Amount_Code,
                   (NVL(v_colC_imp,0) + NVL(v_colC_pur,0)) as Col_C
               From Dual
             ) b
    on (a.transaction_id = b.transaction_id and a.amount_code = b.amount_code)
    when matched then
      update set a.col_c = b.col_c
    when not matched then
      insert
        (a.transaction_id,
         a.amount_code,
         a.col_c,
         a.source_registration_no_a,
         a.source_registration_no_b)
      values
        (b.transaction_id, b.amount_code, b.col_c, 0, 0);
  
    COMMIT;

 EXCEPTION
    WHEN OTHERS THEN
    
      IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || ' ERROR-' ||
                                   SQLERRM,
                                   'SYSTEM',
                                   'Update_Amount_Code_100107');
    
  END Update_Amount_Code_100107; 
  
  PROCEDURE Update_Amount_code_100302 (p_form_id in Number) As
  
  v_row_8 number :=0;
  v_row_4 number :=0;
  v_row_15 number :=0;
  v_row_25 number :=0;
  v_row_25_cal_a number:=0;
  v_row_25_cal_b number:=0;
  v_row_25_cal_c number:=0;
  v_row_25_sum number := 0;
  v_row_17 number :=0;
  v_row_count number :=0;
  v_row_count_100302 number:=0;
  
  v_8b_value varchar2(5) :='no';
  V_percentage Number(10,2);
  
  Begin
  
      begin
        Select Case 
                    --When Rule_37=1 Then 40
                    When Rule_27=1 Then 95
                    Else 90
                End 
                        Into V_percentage
                        
        From    
            ( 
                select  --Max(Case when V.Ruleid=37 Then 1 Else 0 End) Rule_37,
                        Max(Case when V.Ruleid=27 Then 1 Else 0 End) Rule_27
         --count(*)        into v_row_count_100302
                from iris_strv.VAT_RULE_GRNTORREVACCESSTONTN v
               where --v.ruleid = 37
                     1=1
                 and v.isactive=1
                 and NVL(V.Registration_No,'N/A') in 
                 (Select W.Registration_No From iris.workflow w Where w.transaction_id = p_form_id)
            );
        Exception 
            When Others then
            V_percentage:=90;
        End;     
    
   Begin
    
    
    SELECT  lower(IDENTIFIERVALUE) into v_8b_value FROM IRIS.WF_DATA WHERE transaction_id = p_form_id AND amount_code = '100301' AND  
        SOURCE_REGISTRATION_NO_B =1 ;
    
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_8b_value :='no';
    END;
    
    Begin
    
        SELECT sum(col_c) INTO v_row_8  FROM IRIS.WF_DATA WHERE amount_code = '100108' and transaction_id = p_form_id;
    
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_8 :=0;
    END;
    
    Begin
        SELECT sum(col_c) INTO v_row_15  FROM IRIS.WF_DATA WHERE amount_code = '100205' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_15 :=0;
    END;
    
    Begin
        SELECT sum(col_c) INTO v_row_17  FROM IRIS.WF_DATA WHERE amount_code = '100211' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_17 :=0;
    END;
    
    
    
    Begin
        SELECT sum(col_c) INTO v_row_4  FROM IRIS.WF_DATA WHERE amount_code = '100104' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_4 :=0;
    END;
  
  IF v_8b_value = 'yes' THEN 
        --v_row_25 := ROUND(nvl(v_row_8,0));
        v_row_25 :=(Case When V_percentage=40 Then ROUND(nvl(v_row_8,0)*V_percentage/100,0) Else Round(nvl(v_row_8,0),0) End);
        
  else
       -- v_row_25_cal_a := least (ROUND(v_row_8-v_row_4),ROUND((nvl(v_row_15,0) * 0.9)),v_row_17) ;
        v_row_25_cal_a := least (ROUND(v_row_8-v_row_4),ROUND((nvl(v_row_15,0) * V_percentage/100)),v_row_17) ;
        v_row_25_cal_b := ROUND(v_row_8-v_row_4);
       -- v_row_25_cal_c := ROUND((nvl(v_row_15,0) * 0.9));
        v_row_25_cal_c := ROUND((nvl(v_row_15,0) * V_percentage/100));
        
        if  v_row_25_cal_b < v_row_25_cal_c then
           v_row_25_sum := round(v_row_4);
         else
            v_row_25_sum := 0;
        end if;
        
        v_row_25 := round(v_row_25_cal_a + v_row_25_sum);

/*
  --- count of  Tier Retailer    
      select count(*)
        into v_row_count_100302
        from VAT_RULE_GRNTORREVACCESSTONTN v
       where v.ruleid = 37
         and exists (select 1
                from iris.workflow w
               where w.transaction_id = p_form_id
               and v.registration_no=w.registration_no
               and v.isactive=1);
  */
  
      --Tier Retailer 40% 
--      v_row_25 := case
--                    when v_row_count_100302 <> 0 then
--                     v_row_25 / 100 * 40
--                  end;

--    if V_percentage>0 Then 
--          v_row_25 := v_row_25 /100* V_percentage;
--    End if;

  
        --ROUND(nvl(v_row_4,0) + (nvl(v_row_15,0) * 0.9));
  END IF;
  
  SELECT count(*) INTO v_row_count FROM IRIS.WF_DATA WHERE amount_code = '100302' and transaction_id = p_form_id;
  
  IF ( v_row_count = 0 ) THEN
  
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100302',v_row_25,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = v_row_25 WHERE amount_code = '100302' and transaction_id = p_form_id;
  END IF;

 Commit;
 EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100302');
          ROLLBACK; 

  End Update_Amount_code_100302;
  
  PROCEDURE Update_Amount_code_100303 (p_form_id in Number) As
  
  v_row_8 number :=0;
  v_row_17 number :=0;
  v_row_26 number :=0;
  v_row_25 number :=0;
  v_row_count number :=0;
  
  v_8b_value varchar2(5) :='no';
  v_Total_Sale_Count number;
  v_Electric_Veh_Count number;
  v_reason_id number;
  v_Electric_Veh_exists number;

  Begin
  
 
   Begin
    
    
--    SELECT  lower(IDENTIFIERVALUE) into v_8b_value FROM IRIS.WF_DATA WHERE transaction_id = p_form_id AND amount_code = '100301' AND  
--        SOURCE_REGISTRATION_NO_B =1 ;
--    
--   EXCEPTION WHEN NO_DATA_FOUND THEN
--            v_8b_value :='no';
--    END;
   select lower(identifiervalue),contentvalue
        into v_8b_value,v_reason_id
        from iris.wf_data
       where transaction_id = p_form_id
         and amount_code = '100301'
         and source_registration_no_b = 1;
    
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_8b_value := 'no';
        v_reason_id := -1;
    END;
    
    Begin
    
        SELECT sum(col_c) INTO v_row_8  FROM IRIS.WF_DATA WHERE amount_code = '100108' and transaction_id = p_form_id;
    
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_8 :=0;
    END;
    
    Begin
        SELECT sum(col_c) INTO v_row_25  FROM IRIS.WF_DATA WHERE amount_code = '100302' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_25 :=0;
    END;
    
    Begin
        SELECT sum(col_c) INTO v_row_17  FROM IRIS.WF_DATA WHERE amount_code = '100211' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_17 :=0;
    END;
  
  IF v_8b_value = 'yes' and nvl(v_row_25,0)>nvl(v_row_17,0)  THEN 
        v_row_26 := nvl(v_row_25,0) - nvl(v_row_17,0);
--  else
 --       v_row_26 := 0;
  END IF;
  
  IF v_8b_value = 'no' and nvl(v_row_8,0)>0 then
        v_row_26 := nvl(v_row_8,0) - nvl(v_row_25,0);
   -- else 
   -- v_row_26 :=0;
  end if;
  -------------------CRF-68--------------------------------
     if  v_8b_value = 'yes' and v_reason_id = 25 then

     ---IF 100% Sale having sale type electric vehicle then exclusion will be YES
      select count(*) INTO v_Total_Sale_Count 
         from   iris_strv.form_sale_invoices si 
       where si.form_id = p_form_id
        and nvl(si.org_id,1) = 1;
                        
        select count(*) INTO  v_Electric_Veh_count
        from   iris_strv.form_sale_invoices si 
        where si.form_id = p_form_id
        and sale_type =132
        and rate_id =625;
                    
          IF v_Total_Sale_Count > 0 THEN 
                        
               IF  v_Total_Sale_Count  =   v_Electric_Veh_count  THEN
               
                 v_Electric_Veh_exists :=1;
                 
               else
               
                 v_Electric_Veh_exists :=0;
               
               END IF;
          
          END IF;
          
     END IF;
-------------------CRF-68--------------------------------  
  
  SELECT count(*) INTO v_row_count FROM IRIS.WF_DATA WHERE amount_code = '100303' and transaction_id = p_form_id;
  
  IF ( v_row_count = 0 ) THEN
  
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    --VALUES (p_form_id,'100303',v_row_26,0,0);
    VALUES (p_form_id, '100303', case when v_Electric_Veh_exists = 1 then 0 else v_row_26 end, 0, 0);  ---CODE UPDATED AS PER CRF-68
  ELSE
--    UPDATE IRIS.WF_DATA SET COL_C = v_row_26 WHERE amount_code = '100303' and transaction_id = p_form_id;
       UPDATE IRIS.WF_DATA
    SET COL_C = case when v_Electric_Veh_exists = 1 then 0 else v_row_26 end ---CODE UPDATED AS PER CRF-68
  WHERE amount_code = '100303'
    and transaction_id = p_form_id;
  END IF;

Commit;
EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100303');
          ROLLBACK; 

  End Update_Amount_code_100303;
  
  PROCEDURE Update_Amount_code_100305 (p_form_id in Number) As
  
  v_row_28 number :=0;
  v_row_26 number :=0;
  v_row_27 number :=0;
  v_row_count number :=0;
  
 

  Begin
 
    
    Begin
    
        SELECT sum(col_c) INTO v_row_26  FROM IRIS.WF_DATA WHERE amount_code = '100303' and transaction_id = p_form_id;
    
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_26 :=0;
    END;
    
    Begin
        SELECT sum(col_c) INTO v_row_27  FROM IRIS.WF_DATA WHERE amount_code = '100304' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_27 :=0;
    END;
    
--    if v_row_26 >0 then
--        v_row_28 := nvl(v_row_26,0) - nvl(v_row_27,0);
--        else
--        v_row_28 :=0;
--    end if;
    
    
        if nvl(v_row_27,0) > Nvl(v_row_26,0)  then
            v_row_28 := nvl(v_row_26,0);
        elsif nvl(v_row_27,0) <= Nvl(v_row_26,0) Then
            v_row_28 := nvl(v_row_26,0) - nvl(v_row_27,0);
        else
            v_row_28 :=0;
        end if;
  
  SELECT count(*) INTO v_row_count FROM IRIS.WF_DATA WHERE amount_code = '100305' and transaction_id = p_form_id;
  
  IF ( v_row_count = 0 ) THEN
  
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100305',v_row_28,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = v_row_28 WHERE amount_code = '100305' and transaction_id = p_form_id;
  END IF;
  
Commit;
EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100305');
          ROLLBACK; 

  End Update_Amount_code_100305;
  
  PROCEDURE Update_Amount_code_100309 (p_form_id in Number) As
  
  v_row_28 number :=0;
  v_row_29 number :=0;
  v_row_27 number :=0;
  v_row_count number :=0;
  v_row_30 number :=0;
   v_row_26 number :=0;
  
  Begin
 
    Begin
    
        SELECT sum(col_c) INTO v_row_26  FROM IRIS.WF_DATA WHERE amount_code = '100303' and transaction_id = p_form_id;
    
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_26 :=0;
    END;
    
    
    Begin
    
        SELECT sum(col_c) INTO v_row_27  FROM IRIS.WF_DATA WHERE amount_code = '100304' and transaction_id = p_form_id;
    
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_27 :=0;
    END;
    
    Begin
        SELECT sum(col_c) INTO v_row_28  FROM IRIS.WF_DATA WHERE amount_code = '100305' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_28 :=0;
    END;
    
    Begin
        SELECT sum(col_c) INTO v_row_29  FROM IRIS.WF_DATA WHERE amount_code = '100306' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_29 :=0;
    END;
    
--    if Nvl(v_row_28,0) > Nvl(v_row_29,0) then
--        v_row_30 := (nvl(v_row_28,0) - nvl(v_row_29,0)) + nvl(v_row_27,0);
--    else
--        v_row_30 := nvl(v_row_27,0);
--    end if;
--    

     if nvl(v_row_26,0)>= Nvl(v_row_29,0) Then
        v_row_30:=Nvl(v_row_26,0)- Nvl(v_row_29,0);
     End if;
    
  
  SELECT count(*) INTO v_row_count FROM IRIS.WF_DATA WHERE amount_code = '100309' and transaction_id = p_form_id;
  
  IF ( v_row_count = 0 ) THEN
  
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100309',v_row_30,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = v_row_30 WHERE amount_code = '100309' and transaction_id = p_form_id;
  END IF;

Commit;
EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100309');
          ROLLBACK; 


  End Update_Amount_code_100309;
  
  PROCEDURE Update_Amount_code_100404 (p_form_id in Number) As
  
  v_row_34    number := 0;
    v_row_33    number := 0;
    v_row_32    number := 0;
    v_row_count number := 0;
    v_row_35    number := 0;
    v_row_34a    number := 0;
    v_row_34b    number := 0;
  
  Begin
  
    Begin
    
      SELECT sum(col_c)
        INTO v_row_32
        FROM Iris.WF_DATA
       WHERE amount_code = '100401'
         and transaction_id = p_form_id;
    
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_row_32 := 0;
    END;
  
    Begin
      SELECT sum(col_c)
        INTO v_row_33
        FROM Iris.WF_DATA
       WHERE amount_code = '100408'
         and transaction_id = p_form_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_row_33 := 0;
    END;
  
    Begin
      SELECT sum(col_c)
        INTO v_row_34
        FROM Iris.WF_DATA
       WHERE amount_code = '100403'
         and transaction_id = p_form_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_row_34 := 0;
    END;
    
    Begin
      SELECT sum(col_c)
        INTO v_row_34a
        FROM Iris.WF_DATA
       WHERE amount_code = '100417'
         and transaction_id = p_form_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_row_34a := 0;
    END;
    
    Begin
      SELECT sum(col_c)
        INTO v_row_34b
        FROM Iris.WF_DATA
       WHERE amount_code = '100418'
         and transaction_id = p_form_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_row_34b := 0;
    END;
  
    v_row_35 := nvl(v_row_32, 0) + nvl(v_row_33, 0) + nvl(v_row_34, 0) + nvl(v_row_34a, 0) + nvl(v_row_34b, 0);
        
    
  SELECT count(*) INTO v_row_count FROM IRIS.WF_DATA WHERE amount_code = '100404' and transaction_id = p_form_id;
  
  IF ( v_row_count = 0 ) THEN
  
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100404',v_row_35,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = v_row_35 WHERE amount_code = '100404' and transaction_id = p_form_id;
  END IF;
  
Commit;  
EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100404');
          ROLLBACK; 
  

  End Update_Amount_code_100404;
  PROCEDURE Update_Amount_code_100406 (p_form_id in Number) As
  
  v_row_36 number :=0;
  v_row_35 number :=0;
  
  v_row_count number :=0;
  v_row_37 number :=0;
  
  Begin
    
    Begin
    
        SELECT sum(col_c) INTO v_row_35  FROM IRIS.WF_DATA WHERE amount_code = '100404' and transaction_id = p_form_id;
    
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_35 :=0;
    END;
    
    Begin
        SELECT sum(col_c) INTO v_row_36  FROM IRIS.WF_DATA WHERE amount_code = '100405' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            v_row_36 :=0;
    END;
    
  
        v_row_37 := nvl(v_row_35,0) - nvl(v_row_36,0);
        
    
  SELECT count(*) INTO v_row_count FROM IRIS.WF_DATA WHERE amount_code = '100406' and transaction_id = p_form_id;
  
  IF ( v_row_count = 0 ) THEN
  
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100406',v_row_37,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = v_row_37 WHERE amount_code = '100406' and transaction_id = p_form_id;
  END IF;

    Commit;  
EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100406');
          ROLLBACK; 

  End Update_Amount_code_100406;
  --------------------------------------------------------
   Procedure Update_Form_Export (p_form_id in Number) AS
  BEGIN
       Merge Into IRIS.WF_DATA a
        Using
        ( Select  B.FORM_ID Form_ID, a.Amount_Code, 
   Round(Case When Amount_Code in ('100203') Then GROSS_VALUE 
                  End)  Col_A,
            Round(Case When Amount_Code in ('100203') Then TAXABLE_VALUE 
                  End)  Col_b,
            Round(Case When Amount_Code in ('100203') Then NULL
                  End)  Col_C
    From IRIS.Sa_Amounts a  Join
      (SELECT Form_ID,
            SUM (NVL (GD_Value, 0)) GROSS_VALUE,
            SUM (NVL (GD_Value, 0)) TAXABLE_VALUE
       FROM IRIS_STRV.form_export_details vgd
       left JOIN SA_Custom_Collectorates rcc
            ON vgd.Collectorate_ID = rcc.Collect_ID
      WHERE vgd.case_status_code = 1 
           and vgd.form_id =  p_form_id       --and isnull(rcc.isactive,0) = 1
     GROUP BY form_ID) b On 1=1
    Where Amount_Code in ('100203')
    
    ) b on (a.Transaction_ID=b.Form_ID  and a.amount_code=b.amount_code) 
    When Matched Then Update 
          set a.Col_A=round(B.Col_A), 
              A.Col_b=round(B.COl_B), 
              A.Col_C=round(B.Col_C)
    When Not Matched Then 
          Insert (A.Transaction_ID,A.Amount_Code,A.Col_A,A.Col_B,A.COl_C,SOURCE_REGISTRATION_NO_A, SOURCE_REGISTRATION_NO_B)
          Values (B.Form_ID,B.Amount_Code,B.Col_A,B.Col_B,B.COl_C,0,0);
          Commit;
   EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Form_Export');
          ROLLBACK; 

  End Update_Form_Export;
  
  
  --------------------------------------------------------
  
--   Procedure Update_Annex_P (p_form_id in Number) AS
--   v_total_st_charged_serv number;
--  BEGIN
--  
--      BEGIN
--      
--       Select NVL(sum(VAT_Amount),1) INTO v_total_st_charged_serv from form_sale_invoices where Sale_Type in (18,22,84) and form_id =p_form_id;
--       EXCEPTION WHEN NO_DATA_FOUND THEN
--            v_total_st_charged_serv :=1; 
--      END;
--  
--       Merge Into IRIS.WF_DATA a
--        Using 
--        (   select A.Form_ID, a.Amount_Code,a.Province_Name,ROUND(nvl(b.Sale_Value,0)) Col_A,nvl(b.sales_tax_charged,0) Col_B, 
--            case when NVL(sales_tax_charged,0) <> 0 then ROUND((sales_tax_charged/v_total_st_charged_serv)*100,2) else 0 end Col_C 
--            from 
--            (select p_form_id form_id,Decode(state_province_code,2,'100409',5,'100413',6,'100410',7,'100411',8,'100412',4,'100414',9,'100415') Amount_Code, 
--                            state_province_code as Province_ID, 
--                            state_province_desc as Province_Name From SA_STATES_PROVINCES where Country_Code = 92 and state_province_code not in (3,1,10)
--            Union ALL Select p_form_id, '100416' , null, null from dual) a
--            left join (select form_id, sum(Sale_Value) Sale_Value,sum(VAT_Amount) sales_tax_charged,buyer_Province_ID 
--            from form_sale_invoices where Sale_Type in (18,22,84) and form_id = p_form_id  and buyer_Province_ID <>0
--            group by form_id,buyer_Province_ID ) b on a.Province_ID= b.buyer_Province_ID 
--    
--        ) b on (a.Transaction_ID=b.Form_ID  and a.amount_code=b.amount_code) 
--    When Matched Then Update 
--          set a.Col_A=round(B.Col_A), 
--              A.Col_b=round(B.COl_B), 
--              A.Col_C=round(B.Col_C)
--    When Not Matched Then 
--          Insert (A.Transaction_ID,A.Amount_Code,A.Col_A,A.Col_B,A.COl_C,SOURCE_REGISTRATION_NO_A, SOURCE_REGISTRATION_NO_B)
--          Values (B.Form_ID,B.Amount_Code,B.Col_A,B.Col_B,B.COl_C,0,0);
--    Commit; 
--  
--  EXCEPTION WHEN OTHERS THEN
--  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Annex_P');
--          ROLLBACK; 
--
--
--  End Update_Annex_P; --19FEB2024
Procedure Update_Annex_P(p_form_id in Number) AS
    v_total_st_charged_serv number;
  BEGIN
  
    BEGIN
    
      Select NVL(sum(VAT_Amount), 1)
        INTO v_total_st_charged_serv
        from form_sale_invoices
       where Sale_Type in (18, 22, 84,144,143,157,158,166,167,174,175)
       and doc_type_id=4
 
         and form_id = p_form_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        v_total_st_charged_serv := 1;
    END;
  
  Merge Into IRIS.WF_DATA a
    Using (
    select A.Form_ID,
                  a.Amount_Code,
                  a.Province_ID,
                  a.Province_Name,      
                Col_A,
                  Col_B,
                Col_C
         FROM (
    select Form_ID,
                  Amount_Code,
                  Province_ID,
                  Province_Name,      
                  ROUND(SUM(nvl(Sale_Value, 0))) Col_A,
                  ROUND(SUM(nvl(sales_tax_charged, 0))) Col_B,
                  0 Col_C
             from (select  form_id,
                          Decode(ORG_ID,
                                 1,'100413',
                                 5,'100411',
                                 6,'100410',
                                 7,'100409',
                                 8,'100412'
                          ) Amount_Code,
                          org_id as Province_ID,
                          decode (org_id,1,'FBR','5','Punjab','6','Khyber Pakhtunkhwa','7','Balochistan','8','Sindh')  as Province_Name, 
                          sum(Sale_Value) Sale_Value,
                          sum(VAT_Amount) sales_tax_charged
      
                         from form_sale_invoices
                        where Sale_Type in (18, 22, 84,144,143,157,158,166,167,174,175)
                        and doc_type_id=4
                          and form_id = p_form_id
                        group by form_id, org_id
                        
                        UNION ALL
                        
                        select p_form_id, amount_code,
                               Decode(AMOUNT_CODE,'100413',1,
                                                  '100411',5,
                                                  '100410',6,
                                                  '100409',7,
                                                  '100412',8) PROVINCE_ID
                        ,decode (AMOUNT_CODE,'100413','FBR','100411','Punjab','100410','Khyber Pakhtunkhwa','100409','Balochistan','100412','Sindh')  as Province_Name
                        ,nvl(col_a,0) Sale_Value,nvl(col_b,0) sales_tax_charged
                        from iris.wf_data
                        where transaction_id = p_form_id
                        and amount_code in ('100409','100410','100411','100412','100414','100415')
                       Union ALL
                        Select p_form_id, '100416', 0, null,0,0
                     from dual

                     ) GROUP BY Form_ID,Amount_Code,
                  Province_ID,
                  Province_Name ) A 
                     ) b
    on (a.Transaction_ID = b.Form_ID and a.amount_code = b.amount_code)
    When Matched Then
      Update
         set a.Col_A = NVL(round(B.Col_A),0),
             A.Col_b = NVL(round(B.COl_B),0),
             A.Col_C = NVL(round(B.Col_C),0)
    When Not Matched Then
      Insert
        (A.Transaction_ID,
         A.Amount_Code,
         A.Col_A,
         A.Col_B,
         A.COl_C,
         SOURCE_REGISTRATION_NO_A,
         SOURCE_REGISTRATION_NO_B)
      Values
        (B.Form_ID, B.Amount_Code, NVL(B.Col_A,0), NVL(B.Col_B,0), NVL(B.COl_C,0), 0, 0);
    Commit;
    
      EXCEPTION
    WHEN OTHERS THEN
      IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || ', ERROR-' ||
                                   SQLERRM,
                                   'SYSTEM',
                                  'ST_RTN_CALCULATION.Update_Annex_P');
      ROLLBACK;
    
  End Update_Annex_P;

  
  ---------------------------------------------------------------
  
 PROCEDURE Update_Amount_code_100105 (p_form_id in Number) As
  l_row_count number(10) :=0;
  l_total_tax number(25,4) :=0;
  l_CrDisallowed_tax number(25,4) :=0;
  Begin
  SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100105' and transaction_id = p_form_id;
  SELECT sum(col_c) INTO l_total_tax  FROM IRIS.WF_DATA WHERE amount_code in ('100101','100103','100104') and transaction_id = p_form_id;
  /*
  Select Sum(cr_disallowed) Into l_CrDisallowed_tax From FORM_PURCHASE_INVOICES pi
    WHERE     pi.Form_ID = p_form_id AND NVL (PI.IS_INADMIS, 0) = 0 AND (Splr_Trust_Status =9);
   */                 
  IF ( l_row_count = 0 ) THEN
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100105',Nvl(l_total_tax,0) -Nvl(l_CrDisallowed_tax,0) ,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = Nvl(l_total_tax,0) -Nvl(l_CrDisallowed_tax,0) 
    WHERE amount_code = '100105' and transaction_id = p_form_id;
  END IF;
  
  COMMIT;
EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100105');
          ROLLBACK;

  End Update_Amount_code_100105;
  -----------------------------------------------------------------
/*PROCEDURE Update_Amount_code_100108 (p_form_id in Number) As
  l_row_count number(10) :=0;
  l_total_tax number(25,4) :=0;
  l_total_tax2 number(25,4) :=0;
  l_row_8 number :=0;

  Begin
  
 
   Begin
    SELECT sum(col_c) INTO l_total_tax  FROM IRIS.WF_DATA WHERE amount_code in ('100105','100106','100112') and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_total_tax :=0;
    END;
    
    Begin
        SELECT round(sum(col_c)) INTO l_total_tax2  FROM IRIS.WF_DATA WHERE amount_code in ('100109','100107','100111') and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
            l_total_tax2 :=0;
    END;
    --[5 + 6 +7b-(7+7a)] 
    l_row_8 := nvl(l_total_tax,0) - nvl(l_total_tax2,0);
  
  SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100108' and transaction_id = p_form_id;
  
  IF ( l_row_count = 0 ) THEN
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100108',l_row_8,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = l_row_8 WHERE amount_code = '100108' and transaction_id = p_form_id;
  END IF;
EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100108');
          ROLLBACK;  

  End Update_Amount_code_100108;
  */
  
   PROCEDURE Update_Amount_code_100108(p_form_id in Number) As
    l_row_count  number(10) := 0;
    l_total_tax  number(25, 4) := 0;
    l_total_tax2 number(25, 4) := 0;
    l_row_8      number := 0;
    l_6b         Number:=0;
    l_6c         Number:=0;
    v_37         Number:=0;
    v_Excl       Number:=0;
    v_Grnt       Number:=0;
    V_Tasks      Number:=0;
    v_6b_J       Number:=0; 
    l_row5       Number:=0;
    V_PERID_END  NUMBER;
    V_REG_NO     VARCHAR2(25);
  Begin
  
  Select Task_Code,REGISTRATION_NO,TO_CHAR(PERIOD_END_DATE,'YYYYMM') Into V_Tasks,V_REG_NO, V_PERID_END From IRIS.Workflow Where Transaction_id=p_form_id;
  
  
    SELECT Calc_total_tax,  Calc_total_tax2,  Calc_l_row5, V6b_J
        INTO   l_total_tax,   l_total_tax2,  l_row5, v_6b_J
     FROM 
        ( SELECT 
                sum(Case when Amount_Code in ('100105') Then col_c Else 0 End) Calc_l_row5,
                sum(Case when Amount_Code in ('100105', '100106','100112') Then col_c Else 0 End) Calc_total_tax,
                sum(Case when Amount_Code in ('100109', '100107','100111') Then col_c Else 0 End) Calc_total_tax2,
                sum(Case when Amount_Code in ('100114') Then col_J Else 0 End) V6b_J
        FROM IRIS.WF_DATA
        WHERE amount_code in ('100105', '100106', '100112',
                             '100109', '100107', '100111',
                             '100114')
         and transaction_id = p_form_id
         );

    --Old Code [5 + 6 +7b-(7+7a)] 
    --New Code  [5 + 6 + 7b + 6c- (6a + 6b + 7 + 7a)] 
    l_row_8 := nvl(l_total_tax, 0) - nvl(l_total_tax2, 0);
  
  
  
    begin
    
      Select SUM( CASE WHEN (V_PERID_END<=TO_CHAR(NVL(TO_DATE(ENDDATE,'DD-MON-YY'),SYSDATE),'YYYYMM') 
                    and  V_PERID_END>=TO_CHAR(NVL(TO_DATE(STARTDATE,'DD-MON-YY'),SYSDATE),'YYYYMM') 
                    AND  NVL(IS_EXCLUDED,0)=0) THEN 1 ELSE 0 END), max(is_excluded),max(is_granted) Into v_37, v_Excl, v_Grnt
            from iris_strv.VAT_RULE_GRNTORREVACCESSTONTN v
            where v.ruleid = 37
            and ( (V_PERID_END<=TO_CHAR(NVL(TO_DATE(ENDDATE,'DD-MON-YY'),SYSDATE),'YYYYMM') 
              and  V_PERID_END>=TO_CHAR(NVL(TO_DATE(STARTDATE,'DD-MON-YY'),SYSDATE),'YYYYMM') 
            AND NVL(IS_EXCLUDED,0)=0)  or ( IS_EXCLUDED=1 and IS_GRANTED=0) )
            AND V.REGISTRATION_NO=V_REG_NO;
            
            
--        Select SUM( CASE WHEN (V_PERID_END<=TO_CHAR(NVL(TO_DATE(ENDDATE,'DD-MON-YY'),SYSDATE),'YYYYMM') AND NVL(IS_EXCLUDED,0)=0) THEN 1 ELSE 0 END), max(is_excluded),max(is_granted) Into v_37, v_Excl, v_Grnt
--            from iris_strv.VAT_RULE_GRNTORREVACCESSTONTN v
--            where v.ruleid = 37
--            and ( (V_PERID_END<=TO_CHAR(NVL(TO_DATE(ENDDATE,'DD-MON-YY'),SYSDATE),'YYYYMM') AND NVL(IS_EXCLUDED,0)=0)  or ( IS_EXCLUDED=1 and IS_GRANTED=0) )
--            AND V.REGISTRATION_NO=V_REG_NO
----            and NVL(V.Registration_No,'N/A') in 
----            (Select W.Registration_No From IRIS.workflow w Where w.transaction_id = p_form_id)
--            ;
        Exception 
            When Others then
            v_37:=0;
        End;     

--if V_Tasks=2171 or nvl(v_37,0)>0 Then
if V_Tasks in (2171,2175,2172,2174,2192,2193,2194) or nvl(v_37,0)>0 Then   

   if nvl(v_37,0)> 0 Then
  
   l_6b:=Round(nvl(l_row5,0) * 60/100,0);
  -- l_row_8:=l_row_8-l_6b;
    l_6b:=GREATEST(nvl(v_6b_J,0),Nvl(l_6b,0));
    
   elsif 
            nvl(v_Excl,0)=1 and v_Grnt=0 then
   
   Select sum(Col_C) into l_6c
   from IRIS.Wf_data
   where amount_Code='100114'
   and transaction_id in (
                           SELECT transaction_id 
                           FROM (Select W.transaction_id , ROW_NUMBER() OVER (PARTITION BY W.REGISTRATION_NO,W.PERIOD_START_DATE,W.PERIOD_END_DATE ORDER BY TRANSACTION_DATE DESC) SR
                                    from IRIS.workflow  W
                                    where Task_Code IN (2171,2175,2172,2174,2192,2193,2194) and Case_Stage_Code=2 and Case_Status_Code in (2,4) 
                        --    and (registration_No
                        --              in  (Select W.Registration_No
                        --                    From IRIS.workflow w Where w.transaction_id = p_form_id));
                                    AND REGISTRATION_NO=V_REG_NO
                                )
                           WHERE SR=1
                         );
    
    Select nvl(sum(COL_6B) ,0)+ nvl(l_6c,0) into l_6c
    From IRIS_STRV.GRANTED_6B_FOR_STRV
    Where REGISTRATION_NO=V_REG_NO;
    
  --  l_row_8:=l_row_8+l_6c;
    
   End if;
Elsif   V_Tasks=2175 Then
    
    Select Get_L_6b, Get_L_6c Into l_6b, l_6c
    from 
      (SELECT max(decode(amount_Code,'100114',col_c)) Get_L_6b,
             max(decode(amount_Code,'100115',col_c)) Get_L_6c
        
        FROM IRIS.WF_DATA
       WHERE amount_code in ('100114', '100115')
         and transaction_id = p_form_id
         );
         
End if; 

l_row_8:=l_row_8-nvl(l_6b,0)+nvl(l_6c,0);
   
   Merge Into IRIS.Wf_data a
   using 
   (Select p_form_id Transaction_id, '100108' Amount_Code, l_row_8 Col_C From Dual
   Union All
   Select p_form_id Transaction_id, '100114' Amount_Code, l_6b Col_C From Dual
   Union All
   Select p_form_id Transaction_id, '100115' Amount_Code, l_6c Col_C From Dual
   ) b on (a.transaction_id=b.transaction_id and a.amount_code=b.amount_code)
   when matched then update set a.col_c=b.col_c
   when not matched then insert (a.transaction_id,a.amount_code,a.col_c,a.source_registration_no_a,a.source_registration_no_b)
   values (b.transaction_id,b.amount_code,b.col_c,0,0);
  
    COMMIT;

  EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100108');
          ROLLBACK;  
  End Update_Amount_code_100108;
  
  --------------------------------------------------------
  
  PROCEDURE Update_Amount_code_100226 (p_form_id in Number) As
  l_row_count number(10) :=0;
  l_total_tax number(25,4) :=0;
  Begin
  SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100226' and transaction_id = p_form_id;
  SELECT sum(nvl(col_a,0)) INTO l_total_tax  FROM IRIS.WF_DATA WHERE amount_code = '100226' and transaction_id = p_form_id;
  
  IF ( l_row_count = 0 ) THEN
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100226',l_total_tax*0.02,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = NVL(l_total_tax*0.02,0) WHERE amount_code = '100226' and transaction_id = p_form_id;
  END IF;
 Commit;

 EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100226');
          ROLLBACK; 

  End Update_Amount_code_100226;
  -------- Credit Brought Forward from Previous Tax Period --------------
---UPDATE FOLOWING PROCEDURE IN ST_RTN_CALCULATION-----------------------------------------------------------
  -------- Credit Brought Forward from Previous Tax Period --------------
/*
PROCEDURE Update_CBF_FROM_PREV_TAXPERIOD (p_form_id in Number) As
  l_row_count number(10) :=0;
  l_total_tax number(25,4) :=0;
  l_sr_no number(25,4) :=0;
  v_period_start_date varchar2(6);
  v_registration_no varchar2(13);
 Begin
    
    BEGIN     
     
     SELECT TO_CHAR (period_start_date,'YYYYMM'),registration_no into v_period_start_date,v_registration_no from IRIS.workflow where transaction_id = p_form_id;
    
     if to_number(IRIS. app_options.get_option ('START_ST_TAX'))= to_number(v_period_start_date)   then
        
        select value  into l_total_tax from carry_forward_for_strv where registration_no = v_registration_no;
   
     else --if IRIS. app_options.get_option ('START_ST_TAX')= TO_CHAR (v_period_start_date,'YYYYMM') then
     
        SELECT SR_NO,Tax_Amount INTO l_sr_no,l_total_tax FROM 
        (SELECT  ROWNUM AS SR_NO,Tax_Amount
                FROM   (SELECT Return_ID,Tax_Amount,New_Return_ID FROM
        (SELECT b.Transaction_ID AS Return_ID,
                     NVL (b.CF, 0) AS Tax_Amount,
                     a.Transaction_ID AS New_Return_ID
       FROM (SELECT Transaction_ID, registration_no, TO_CHAR (period_start_date,'YYYYMM') AS ST_Tax_Period
               FROM IRIS.WORKFLOW
              WHERE (CASE_STATUS_CODE = 2)  -- AND (ST_Tax_Period >= '201107')
                                          --AND Return_Type <> 7
            ) a
            INNER JOIN
            (SELECT vm.Transaction_ID,
                    vm.registration_no,
                    dtt.col_C AS CF,
                    TO_CHAR (vm.period_start_date,'YYYYMM') AS ST_Tax_Period
               FROM IRIS.WORKFLOW vm
                    INNER JOIN IRIS.WF_DATA dtt
                       ON     dtt.Transaction_ID = vm.Transaction_ID
                          AND dtt.amount_Code = '100309'
              WHERE (vm.CASE_STAGE_CODE = 2)  ---Submitted Changed:19-Jun-2020
                                             -- AND (vm.ST_Tax_Period >= '201107')
                                             -- AND (vm.Return_Status = 3)
                  --  AND NVL (vm.Return_Type, 0) = 0 
                  --vm.Return_Type <> 2 ---Changed:19-Jun-2020
                                                   -- AND vm.Return_Type <> 7 included the type 2 = Null. If previoud return is null then donot get carried forward
            ) b
               ON     a.registration_no = b.registration_no
                  WHERE  a.Transaction_ID = p_form_id
                  AND a.ST_Tax_Period =
                         (CASE
                             WHEN SUBSTR (b.ST_Tax_Period, 5, 2) = '12'
                             THEN
                                CONCAT (
                                   TO_CHAR (
                                        TO_NUMBER (
                                           SUBSTR (b.ST_Tax_Period, 0, 4))
                                      + 1),
                                   '01')
                             ELSE
                                TO_CHAR (
                                     TO_CHAR (
                                        TO_DATE (b.ST_Tax_Period, 'YYYYMM'),
                                        'YYYYMM')
                                   + 1)
                          END)
                ORDER BY b.Transaction_ID DESC)) 
                ORDER BY Return_ID DESC ) WHERE SR_NO = 1;
       End if;
        
      EXCEPTION WHEN NO_DATA_FOUND THEN
            l_sr_no :=0;
            l_total_tax :=0;
      
      WHEN OTHERS THEN
      IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_CBF_FROM_PREV_TAXPERIOD');
    END;

  Begin 
      SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100106' and transaction_id = p_form_id;
    EXCEPTION WHEN NO_DATA_FOUND THEN
       l_row_count:=0;
    END;
    
  IF ( l_row_count = 0 ) THEN
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100106',l_total_tax,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = NVL(l_total_tax,0) WHERE amount_code = '100106' and transaction_id = p_form_id;
  END IF;

  End Update_CBF_FROM_PREV_TAXPERIOD;
*/

PROCEDURE Update_CBF_FROM_PREV_TAXPERIOD (p_form_id in Number) As

  l_total_tax number(25,4) :=0;
  v_period_start_date varchar2(6);
  v_Period_End_Date Date;
  v_registration_no varchar2(13);
 Begin
    
    
    BEGIN     
     
     SELECT TO_CHAR (period_start_date,'YYYYMM'),period_End_date, registration_no into v_period_start_date,v_Period_End_Date, v_registration_no 
     from IRIS.workflow where transaction_id = p_form_id;
    
     if to_number(IRIS.app_options.get_option ('START_ST_TAX'))= to_number(v_period_start_date)   then
            select value  into l_total_tax from IRIS_STRV.carry_forward_for_strv where registration_no = v_registration_no;
     else 
     
             SELECT dtt.col_C INTO l_total_tax
             FROM 
                (   
                    SELECT TRANSACTION_ID,ROW_NUMBER() OVER (PARTITION BY REGISTRATION_NO ORDER BY TRANSACTION_ID DESC) SR_NO
                    FROM IRIS.WORKFLOW
                    WHERE REGISTRATION_NO=v_registration_no
                    AND TASK_CODE IN (2171,2173,2175,2172,2174,2192,2193,2194)
                    AND CASE_STAGE_CODE=2
                    AND CASE_STATUS_CODE IN (2,4)  
                 --   AND PERIOD_START_DATE BETWEEN ADD_MONTHS(to_date(v_period_start_date,'YYYYMM'),-3) AND v_period_END_date
                    AND PERIOD_START_DATE BETWEEN Add_Months( to_date(v_period_start_date,'YYYYMM'),(case when v_Period_End_Date-to_date(v_period_start_date,'YYYYMM')+1=to_char(last_Day(v_Period_End_Date),'DD') Then -1 Else -3 End)) 
                    AND Add_Months( v_Period_End_Date,(case when v_Period_End_Date-to_date(v_period_start_date,'YYYYMM')+1=to_char(last_Day(v_Period_End_Date),'DD') Then -1 Else -3 End))
        
        
                ) A INNER JOIN IRIS.WF_DATA dtt 
                        ON A.Transaction_ID = dtt.Transaction_ID AND dtt.amount_Code = '100309'
                  AND A.SR_NO=1;
              
       End if;
        
      EXCEPTION WHEN NO_DATA_FOUND THEN
            l_total_tax :=0;
      
      WHEN OTHERS THEN
      IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_CBF_FROM_PREV_TAXPERIOD');
    END;

    MERGE INTO IRIS.WF_DATA A 
    USING ( SELECT p_form_id TRANSACTION_ID,Round ( l_total_tax ) COL_C FROM DUAL ) B
    ON (A.TRANSACTION_ID=B.TRANSACTION_ID AND A.AMOUNT_CODE='100106')
    WHEN MATCHED THEN UPDATE SET A.COL_C=B.COL_C
    WHEN NOT MATCHED THEN 
    INSERT (A.TRANSACTION_ID,A.AMOUNT_CODE, A.COL_C ,A.SOURCE_REGISTRATION_NO_A,A.SOURCE_REGISTRATION_NO_B)
    VALUES (B.TRANSACTION_ID,'100106',B.COL_C,'0','0');
    
  EXCEPTION 
      WHEN OTHERS THEN
      IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_CBF_FROM_PREV_TAXPERIOD');
  
  End Update_CBF_FROM_PREV_TAXPERIOD;
  
  -------------------end Credit Brought Forward from Previous Tax Period -------------------------
  -------------Calculating Debit/Credite Note against Sale Invoices-----------------------------
 /*Procedure Update_DCN_SI(p_form_id in Number) AS
    BEGIN
    ----------------------------START DEBIT NOTE CALCULATIONS-------------------------------
        Merge Into IRIS.WF_DATA a
        Using
        ( Select  B.Form_id Form_ID, a.Amount_Code,
            Case  When Amount_Code in ('100202') Then GROSS_VALUE_REDUCED
                  When Amount_Code in ('100201') Then GROSS_VALUE_REDUCED
                  When Amount_Code in ('100222') Then Null
                  When Amount_Code in ('100225') Then Null
                  When Amount_Code in ('100207') Then Null
                  When Amount_Code in ('100217') Then Null
                  When Amount_Code in ('100210') Then Null
                  When Amount_Code in ('100213') Then NULL
                  When Amount_Code in ('100209') Then NULL
                  When Amount_Code in ('100208') Then NULL
                  When Amount_Code in ('100220') Then NULL
                  When Amount_Code in ('100221') Then NULL
                  
              End  Col_A,

            Case When Amount_Code in ('100202') Then TAXABLE_VALUE_REDUCED
                 When Amount_Code in ('100201') Then TAXABLE_VALUE_REDUCED
                 When Amount_Code in ('100222') Then NULL
                 When Amount_Code in ('100225') Then NULL
                 When Amount_Code in ('100207') Then TAXABLE_VALUE
                 When Amount_Code in ('100217') Then TAXABLE_VALUE
                 When Amount_Code in ('100210') Then Null
                 When Amount_Code in ('100213') Then Null
                 When Amount_Code in ('100209') Then Null
                 When Amount_Code in ('100208') Then null
                 When Amount_Code in ('100220') Then NULL
                 When Amount_Code in ('100221') Then NULL
            End  Col_b,

            Case When Amount_Code in ('100202') Then TAX_AMOUNT_REDUCED
                 When Amount_Code in ('100201') Then TAX_AMOUNT_REDUCED
                 When Amount_Code in ('100222') Then TAX_AMOUNT
                 When Amount_Code in ('100225') Then TAX_AMOUNT_ELECTRIC
                 When Amount_Code in ('100207') Then TAX_AMOUNT_STEEL
                 When Amount_Code in ('100217') Then TAX_AMOUNT
                 When Amount_Code in ('100210') Then TAX_AMOUNT
                 When Amount_Code in ('100213') Then TAX_AMOUNT
                 When Amount_Code in ('100209') Then TAX_AMOUNT
                 When Amount_Code in ('100208') Then TAX_AMOUNT
                 When Amount_Code in ('100220') Then TAX_AMOUNT
                 When Amount_Code in ('100221') Then FURTHER_TAX_REG_UNREG
             End  Col_C
    From IRIS.Sa_Amounts a  JOin (SELECT tab2.Form_ID Form_ID,
          tab2.Qty_Electric,
          tab2.Qty_ReRoll,
          tab2.Gross_Value,
          tab2.Gross_Value_Reduced,
          tab2.doc_type_ID,
          (  tab2.Taxable_Value
           - (                                                ------------done
              SELECT NVL (SUM (vdd.Diff_ValueExSTax), 0)
                FROM Form_DCN_Details vdd
                     INNER JOIN Form_Sale_Invoices vdd2
                        ON     vdd2.Doc_Date = vdd.OInv_Date
                           AND vdd2.Doc_No = vdd.OInv_No
                           AND vdd2.case_status_Code = 1
                     INNER JOIN IRIS.WORKFLOW vrm2
                        ON     vrm2.Transaction_ID = vdd2.form_ID
                           AND vrm2.Registration_no = tab2.Registration_no
                           --AND vrm2.Return_Status = 3
                           AND vrm2.case_status_Code = 1
                           AND vrm2.ST_Tax_Period <=
                                  (SELECT vrm3.ST_Tax_Period
                                     FROM IRIS.WORKFLOW vrm3
                                    WHERE     vrm3.TRANSACTION_ID =
                                                 tab2.FORM_ID
                                          AND vrm3.case_status_code = 1)
               WHERE     vdd.Form_ID = tab2.FORM_ID
                     AND vdd.OInv_Type = 3
                     AND (    (    vdd.OInv_Trans_Type <> 19
                               AND vdd.OInv_Trans_Type <> 81)
                          AND (VDD2.Rate_ID = 133 OR VDD2.Rate_ID = 28)) --Rate ID 28 (Exampt) rate is replaced with New Exampt Rate 133 shahid (Later On 24-11-2014 RateID 28 also included )
                     AND vdd.case_status_code = 1         ----------------done
                                                 )
           - (tab2.Diff_ValueExSTax_25Per + tab2.Diff_ValueExSTax_26Per))
             Taxable_Value,
          tab2.Taxable_Value_Reduced,
            tab2.Diff_STaxFED_ST
          - (tab2.Diff_STaxFED_ST_25Per + tab2.Diff_STaxFED_ST_26Per)
             Tax_Amount,
          tab2.Diff_STaxFED_ST_Reduced Tax_Amount_Reduced,
          tab2.Diff_ValueExSTax_25Per,
          tab2.Diff_STaxFED_ST_25Per,
          tab2.Diff_ValueExSTax_26Per,
          tab2.Diff_STaxFED_ST_26Per,
          tab2.Diff_STaxFED_ST_Electric Tax_Amount_Electric,
          tab2.Diff_STaxFED_ST_ReRollable,
          tab2.Diff_STWH,
          tab2.Tax_Amount_Steel,
          tab2.Further_Tax_Reg_UnReg,
          tab2.Diff_Extra_Tax_Reg_UnReg
     --tab2.doc_type_ID
     FROM (SELECT tab1.*,
                  (SELECT NVL (SUM (vdd.Diff_ValueExSTax), 0)
                     FROM FORM_DCN_Details vdd
                          INNER JOIN FORM_SALE_INVOICES vdd2
                             ON     vdd2.Doc_Date = vdd.OInv_Date
                                AND vdd2.Doc_No = vdd.OInv_No
                                AND vdd2.CASE_STATUS_CODE = 1
                          INNER JOIN IRIS.WORKFLOW vrm2
                             ON     vrm2.transaction_ID = vdd2.FORM_ID
                                AND vrm2.Registration_no =
                                       tab1.Registration_no
                                -- AND vrm2.Return_Status = 3
                                AND vrm2.CASE_STATUS_CODE = 1
                                AND vrm2.ST_Tax_Period <=
                                       (SELECT vrm3.ST_Tax_Period
                                          FROM IRIS.WORKFLOW vrm3
                                         WHERE     vrm3.TRANSACTION_ID =
                                                      tab1.FORM_ID
                                               AND vrm3.CASE_STATUS_CODE = 1)
                    WHERE     VDD.FORM_ID = tab1.FORM_ID
                          AND vdd.OInv_Type = 3
                          AND (VDD2.Rate_ID = 48)
                          AND vdd.CASE_STATUS_CODE = 1)
                     Diff_ValueExSTax_25Per,
                  (SELECT NVL (SUM (vdd.Diff_ValueExSTax), 0)
                     FROM FORM_DCN_DETAILS vdd
                          INNER JOIN FORM_SALE_INVOICES vdd2
                             ON     vdd2.Doc_Date = vdd.OInv_Date
                                AND vdd2.Doc_No = vdd.OInv_No
                                AND vdd2.CASE_STATUS_cODE = 1
                          INNER JOIN IRIS.WORKFLOW vrm2
                             ON     vrm2.TRANSACTION_ID = vdd2.FORM_ID
                                AND vrm2.Registration_no =
                                       tab1.Registration_no
                                --AND vrm2.Return_Status = 3
                                AND vrm2.CASE_STATUS_cODE = 1
                                AND vrm2.ST_Tax_Period <=
                                       (SELECT vrm3.ST_Tax_Period
                                          FROM IRIS.WORKFLOW vrm3
                                         WHERE     vrm3.TRANSACTION_ID =
                                                      tab1.FORM_ID
                                               AND vrm3.CASE_STATUS_cODE = 1)
                    WHERE     vdd.FORM_ID = tab1.FORM_ID
                          AND vdd.OInv_Type = 3
                          AND (VDD2.Rate_ID = 93)
                          AND vdd.CASE_STATUS_cODE = 1)
                     Diff_ValueExSTax_26Per,
                  (SELECT NVL (SUM (vdd.Diff_STaxFED_ST), 0)
                     FROM FORM_DCN_DETAILS vdd
                          INNER JOIN FORM_SALE_INVOICES vdd2
                             ON     vdd2.Doc_Date = vdd.OInv_Date
                                AND vdd2.Doc_No = vdd.OInv_No
                                AND vdd2.CASE_STATUS_cODE = 1
                          INNER JOIN IRIS.WORKFLOW vrm2
                             ON     vrm2.TRANSACTION_ID = vdd2.FORM_ID
                                AND vrm2.Registration_no =
                                       tab1.Registration_no
                                -- AND vrm2.Return_Status = 3
                                AND vrm2.CASE_STATUS_cODE = 1
                    WHERE     vdd.FORM_ID = tab1.FORM_ID
                          AND vdd.OInv_Type = 3
                          AND (VDD2.Rate_ID = 48)
                          AND vdd.CASE_STATUS_cODE = 1
                          AND vrm2.ST_Tax_Period <=
                                 (SELECT vrm3.ST_Tax_Period
                                    FROM IRIS.WORKFLOW vrm3
                                   WHERE     vrm3.TRANSACTION_ID =
                                                tab1.FORM_ID
                                         AND vrm3.CASE_STATUS_cODE = 1))
                     Diff_STaxFED_ST_25Per,
                  (SELECT NVL (SUM (vdd.Diff_STaxFED_ST), 0)
                     FROM FORM_DCN_DETAILS vdd
                          INNER JOIN FORM_SALE_INVOICES vdd2
                             ON     vdd2.Doc_Date = vdd.OInv_Date
                                AND vdd2.Doc_No = vdd.OInv_No
                                AND vdd2.CASE_STATUS_cODE = 1
                          INNER JOIN IRIS.WORKFLOW vrm2
                             ON     vrm2.TRANSACTION_ID = vdd2.FORM_ID
                                AND vrm2.Registration_no =
                                       tab1.Registration_no
                                -- AND vrm2.Return_Status = 3
                                AND vrm2.CASE_STATUS_cODE = 1
                    WHERE     VDD.FORM_ID = tab1.FORM_ID
                          AND vdd.OInv_Type = 3
                          AND (VDD2.Rate_ID = 93)
                          AND vdd.CASE_STATUS_cODE = 1
                          AND vrm2.ST_Tax_Period <=
                                 (SELECT vrm3.ST_Tax_Period
                                    FROM IRIS.WORKFLOW vrm3
                                   WHERE     vrm3.TRANSACTION_ID =
                                                tab1.FORM_ID
                                         AND vrm3.CASE_STATUS_cODE = 1))
                     Diff_STaxFED_ST_26Per
             FROM (  SELECT VDD.FORM_ID,
                            vrm.Registration_no,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN vdd.OInv_Trans_Type = 41
                                           THEN
                                              vdd.Diff_Qty
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Qty_Electric,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN vdd.OInv_Trans_Type = 42
                                           THEN
                                              vdd.Diff_Qty
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Qty_ReRoll,
                            NVL (SUM (vdd.Diff_ValueExSTax), 0) Gross_Value,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN    vdd.OInv_Trans_Type = 24
                                                OR vdd.OInv_Trans_Type = 25
                                           THEN
                                              vdd.Diff_ValueExSTax
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Gross_Value_Reduced,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN    vdd.OInv_Trans_Type = 19
                                                OR vdd.OInv_Trans_Type = 81
                                           THEN -- Excluded 81 Exampt from taxable value because dont adding while adding invoice in annexc dated 15/02/2017 Old task 12793
                                              0
                                           ELSE
                                              vdd.Diff_ValueExSTax
                                        END
                                  END),
                               0)
                               Taxable_Value,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN    vdd.OInv_Trans_Type = 24
                                                OR vdd.OInv_Trans_Type = 25
                                           THEN
                                              vdd.Diff_ValueExSTax
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Taxable_Value_Reduced,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN    vdd.OInv_Trans_Type = 19
                                                OR vdd.OInv_Trans_Type = 41
                                                OR vdd.OInv_Trans_Type = 42
                                           THEN
                                              0
                                           ELSE
                                              vdd.Diff_STaxFED_ST
                                        END
                                  END),
                               0)
                               Diff_STaxFED_ST,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN    vdd.OInv_Trans_Type = 24
                                                OR vdd.OInv_Trans_Type = 25
                                           THEN
                                              vdd.Diff_STaxFED_ST
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Diff_STaxFED_ST_Reduced,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN vdd.OInv_Trans_Type = 41
                                           THEN
                                              vdd.Diff_STaxFED_ST
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Diff_STaxFED_ST_Electric,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN vdd.OInv_Trans_Type = 42
                                           THEN
                                              vdd.Diff_STaxFED_ST
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Diff_STaxFED_ST_ReRollable,
                            NVL (SUM (vdd.Diff_STWH), 0) Diff_STWH,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id = 7
                                     THEN
                                        vdd.Diff_STaxFED_ST
                                     ELSE
                                        0
                                  END),
                               0)
                               Tax_Amount_Steel,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN     vdd.OInv_Type = 3
                                                AND vdd.doc_type_ID = 10
                                           THEN
                                              NVL (vdd.Diff_Further_Tax, 0)
                                           ELSE
                                              NVL (vdd.Diff_Further_Tax, 0)
                                        END
                                  END),
                               0)
                               Further_Tax_Reg_UnReg,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN     vdd.OInv_Type = 3
                                                AND vdd.doc_type_ID = 10
                                           THEN
                                              NVL (vdd.Diff_Extra_Tax, 0)
                                           ELSE
                                              NVL (vdd.Diff_Extra_Tax, 0)
                                        END
                                  END),
                               0)
                               Diff_Extra_Tax_Reg_UnReg,
                            vdd.doc_type_ID,
                            vrm.ST_Tax_Period
                       FROM FORM_DCN_DETAILS vdd
                            INNER JOIN IRIS.WORKFLOW vrm
                               ON     vdd.FORM_ID = vrm.Transaction_ID
                                  AND vrm.CASE_STATUS_cODE = 1
                      WHERE     vdd.OInv_Type = 3
                            AND vdd.CASE_STATUS_cODE = 1
                            AND vdd.doc_type_ID NOT IN (11, 12)
                            AND vdd.form_id = p_form_id
                   GROUP BY vdd.FORM_ID,
                            vrm.Registration_no,
                            vrm.ST_Tax_Period,
                            doc_type_ID) tab1) tab2) b On 1=1 --and  b.Form_id=p_form_id
    Where Amount_Type_Code=2902 AND B.doc_type_id=9
    AND  Amount_Code in ('100220','100222','100202','100210','100213','100217','100207','100201',/*'100209','100208','100225')

    ) b on (a.Transaction_ID=b.Form_ID    and a.amount_code=b.amount_code)
    When Matched Then Update
          set a.Col_A=NVL((A.Col_A+B.Col_A),0), A.Col_b=NVL((A.Col_b+B.COl_B),0), A.Col_C=NVL((A.Col_C+B.Col_C),0);
          COMMIT;
    ----------------------------END DEBIT NOTE CALCULATIONS-------------------------------
    ----------------------------START CREDIT NOTE CALCULATIONS-------------------------------
    Merge Into IRIS.WF_DATA a
        Using
        ( Select  B.Form_id Form_ID, a.Amount_Code,
            Case  When Amount_Code in ('100202') Then GROSS_VALUE_REDUCED
                  When Amount_Code in ('100201') Then GROSS_VALUE_REDUCED
                  When Amount_Code in ('100222') Then Null
                  When Amount_Code in ('100225') Then Null
                  When Amount_Code in ('100207') Then Null
                  When Amount_Code in ('100217') Then Null
                  When Amount_Code in ('100210') Then Null
                  When Amount_Code in ('100213') Then NULL
                  When Amount_Code in ('100209') Then NULL
                  When Amount_Code in ('100208') Then NULL
                  When Amount_Code in ('100220') Then NULL
                  When Amount_Code in ('100221') Then NULL
                  
              End  Col_A,

            Case When Amount_Code in ('100202') Then TAXABLE_VALUE_REDUCED
                 When Amount_Code in ('100201') Then TAXABLE_VALUE_REDUCED
                 When Amount_Code in ('100222') Then NULL
                 When Amount_Code in ('100225') Then NULL
                 When Amount_Code in ('100207') Then TAXABLE_VALUE
                 When Amount_Code in ('100217') Then TAXABLE_VALUE
                 When Amount_Code in ('100210') Then Null
                 When Amount_Code in ('100213') Then Null
                 When Amount_Code in ('100209') Then Null
                 When Amount_Code in ('100208') Then null
                 When Amount_Code in ('100220') Then NULL
                 When Amount_Code in ('100221') Then NULL
            End  Col_b,

            Case When Amount_Code in ('100202') Then TAX_AMOUNT_REDUCED
                 When Amount_Code in ('100201') Then TAX_AMOUNT_REDUCED
                 When Amount_Code in ('100222') Then TAX_AMOUNT
                 When Amount_Code in ('100225') Then TAX_AMOUNT_ELECTRIC
                 When Amount_Code in ('100207') Then TAX_AMOUNT_STEEL
                 When Amount_Code in ('100217') Then TAX_AMOUNT
                 When Amount_Code in ('100210') Then TAX_AMOUNT
                 When Amount_Code in ('100213') Then TAX_AMOUNT
                 When Amount_Code in ('100209') Then TAX_AMOUNT
                 When Amount_Code in ('100208') Then TAX_AMOUNT
                 When Amount_Code in ('100220') Then TAX_AMOUNT
                 When Amount_Code in ('100221') Then FURTHER_TAX_REG_UNREG
             End  Col_C
    From IRIS.Sa_Amounts a  JOin (SELECT tab2.Form_ID Form_ID,
          tab2.Qty_Electric,
          tab2.Qty_ReRoll,
          tab2.Gross_Value,
          tab2.Gross_Value_Reduced,
          tab2.doc_type_ID,
          (  tab2.Taxable_Value
           - (                                                ------------done
              SELECT NVL (SUM (vdd.Diff_ValueExSTax), 0)
                FROM Form_DCN_Details vdd
                     INNER JOIN Form_Sale_Invoices vdd2
                        ON     vdd2.Doc_Date = vdd.OInv_Date
                           AND vdd2.Doc_No = vdd.OInv_No
                           AND vdd2.case_status_Code = 1
                     INNER JOIN IRIS.WORKFLOW vrm2
                        ON     vrm2.Transaction_ID = vdd2.form_ID
                           AND vrm2.Registration_no = tab2.Registration_no
                           --AND vrm2.Return_Status = 3
                           AND vrm2.case_status_Code = 1
                           AND vrm2.ST_Tax_Period <=
                                  (SELECT vrm3.ST_Tax_Period
                                     FROM IRIS.WORKFLOW vrm3
                                    WHERE     vrm3.TRANSACTION_ID =
                                                 tab2.FORM_ID
                                          AND vrm3.case_status_code = 1)
               WHERE     vdd.Form_ID = tab2.FORM_ID
                     AND vdd.OInv_Type = 3
                     AND (    (    vdd.OInv_Trans_Type <> 19
                               AND vdd.OInv_Trans_Type <> 81)
                          AND (VDD2.Rate_ID = 133 OR VDD2.Rate_ID = 28)) --Rate ID 28 (Exampt) rate is replaced with New Exampt Rate 133 shahid (Later On 24-11-2014 RateID 28 also included )
                     AND vdd.case_status_code = 1         ----------------done
                                                 )
           - (tab2.Diff_ValueExSTax_25Per + tab2.Diff_ValueExSTax_26Per))
             Taxable_Value,
          tab2.Taxable_Value_Reduced,
            tab2.Diff_STaxFED_ST
          - (tab2.Diff_STaxFED_ST_25Per + tab2.Diff_STaxFED_ST_26Per)
             Tax_Amount,
          tab2.Diff_STaxFED_ST_Reduced Tax_Amount_Reduced,
          tab2.Diff_ValueExSTax_25Per,
          tab2.Diff_STaxFED_ST_25Per,
          tab2.Diff_ValueExSTax_26Per,
          tab2.Diff_STaxFED_ST_26Per,
          tab2.Diff_STaxFED_ST_Electric Tax_Amount_Electric,
          tab2.Diff_STaxFED_ST_ReRollable,
          tab2.Diff_STWH,
          tab2.Tax_Amount_Steel,
          tab2.Further_Tax_Reg_UnReg,
          tab2.Diff_Extra_Tax_Reg_UnReg
     --tab2.doc_type_ID
     FROM (SELECT tab1.*,
                  (SELECT NVL (SUM (vdd.Diff_ValueExSTax), 0)
                     FROM FORM_DCN_Details vdd
                          INNER JOIN FORM_SALE_INVOICES vdd2
                             ON     vdd2.Doc_Date = vdd.OInv_Date
                                AND vdd2.Doc_No = vdd.OInv_No
                                AND vdd2.CASE_STATUS_CODE = 1
                          INNER JOIN IRIS.WORKFLOW vrm2
                             ON     vrm2.transaction_ID = vdd2.FORM_ID
                                AND vrm2.Registration_no =
                                       tab1.Registration_no
                                -- AND vrm2.Return_Status = 3
                                AND vrm2.CASE_STATUS_CODE = 1
                                AND vrm2.ST_Tax_Period <=
                                       (SELECT vrm3.ST_Tax_Period
                                          FROM IRIS.WORKFLOW vrm3
                                         WHERE     vrm3.TRANSACTION_ID =
                                                      tab1.FORM_ID
                                               AND vrm3.CASE_STATUS_CODE = 1)
                    WHERE     VDD.FORM_ID = tab1.FORM_ID
                          AND vdd.OInv_Type = 3
                          AND (VDD2.Rate_ID = 48)
                          AND vdd.CASE_STATUS_CODE = 1)
                     Diff_ValueExSTax_25Per,
                  (SELECT NVL (SUM (vdd.Diff_ValueExSTax), 0)
                     FROM FORM_DCN_DETAILS vdd
                          INNER JOIN FORM_SALE_INVOICES vdd2
                             ON     vdd2.Doc_Date = vdd.OInv_Date
                                AND vdd2.Doc_No = vdd.OInv_No
                                AND vdd2.CASE_STATUS_cODE = 1
                          INNER JOIN IRIS.WORKFLOW vrm2
                             ON     vrm2.TRANSACTION_ID = vdd2.FORM_ID
                                AND vrm2.Registration_no =
                                       tab1.Registration_no
                                --AND vrm2.Return_Status = 3
                                AND vrm2.CASE_STATUS_cODE = 1
                                AND vrm2.ST_Tax_Period <=
                                       (SELECT vrm3.ST_Tax_Period
                                          FROM IRIS.WORKFLOW vrm3
                                         WHERE     vrm3.TRANSACTION_ID =
                                                      tab1.FORM_ID
                                               AND vrm3.CASE_STATUS_cODE = 1)
                    WHERE     vdd.FORM_ID = tab1.FORM_ID
                          AND vdd.OInv_Type = 3
                          AND (VDD2.Rate_ID = 93)
                          AND vdd.CASE_STATUS_cODE = 1)
                     Diff_ValueExSTax_26Per,
                  (SELECT NVL (SUM (vdd.Diff_STaxFED_ST), 0)
                     FROM FORM_DCN_DETAILS vdd
                          INNER JOIN FORM_SALE_INVOICES vdd2
                             ON     vdd2.Doc_Date = vdd.OInv_Date
                                AND vdd2.Doc_No = vdd.OInv_No
                                AND vdd2.CASE_STATUS_cODE = 1
                          INNER JOIN IRIS.WORKFLOW vrm2
                             ON     vrm2.TRANSACTION_ID = vdd2.FORM_ID
                                AND vrm2.Registration_no =
                                       tab1.Registration_no
                                -- AND vrm2.Return_Status = 3
                                AND vrm2.CASE_STATUS_cODE = 1
                    WHERE     vdd.FORM_ID = tab1.FORM_ID
                          AND vdd.OInv_Type = 3
                          AND (VDD2.Rate_ID = 48)
                          AND vdd.CASE_STATUS_cODE = 1
                          AND vrm2.ST_Tax_Period <=
                                 (SELECT vrm3.ST_Tax_Period
                                    FROM IRIS.WORKFLOW vrm3
                                   WHERE     vrm3.TRANSACTION_ID =
                                                tab1.FORM_ID
                                         AND vrm3.CASE_STATUS_cODE = 1))
                     Diff_STaxFED_ST_25Per,
                  (SELECT NVL (SUM (vdd.Diff_STaxFED_ST), 0)
                     FROM FORM_DCN_DETAILS vdd
                          INNER JOIN FORM_SALE_INVOICES vdd2
                             ON     vdd2.Doc_Date = vdd.OInv_Date
                                AND vdd2.Doc_No = vdd.OInv_No
                                AND vdd2.CASE_STATUS_cODE = 1
                          INNER JOIN IRIS.WORKFLOW vrm2
                             ON     vrm2.TRANSACTION_ID = vdd2.FORM_ID
                                AND vrm2.Registration_no =
                                       tab1.Registration_no
                                -- AND vrm2.Return_Status = 3
                                AND vrm2.CASE_STATUS_cODE = 1
                    WHERE     VDD.FORM_ID = tab1.FORM_ID
                          AND vdd.OInv_Type = 3
                          AND (VDD2.Rate_ID = 93)
                          AND vdd.CASE_STATUS_cODE = 1
                          AND vrm2.ST_Tax_Period <=
                                 (SELECT vrm3.ST_Tax_Period
                                    FROM IRIS.WORKFLOW vrm3
                                   WHERE     vrm3.TRANSACTION_ID =
                                                tab1.FORM_ID
                                         AND vrm3.CASE_STATUS_cODE = 1))
                     Diff_STaxFED_ST_26Per
             FROM (  SELECT VDD.FORM_ID,
                            vrm.Registration_no,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN vdd.OInv_Trans_Type = 41
                                           THEN
                                              vdd.Diff_Qty
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Qty_Electric,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN vdd.OInv_Trans_Type = 42
                                           THEN
                                              vdd.Diff_Qty
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Qty_ReRoll,
                            NVL (SUM (vdd.Diff_ValueExSTax), 0) Gross_Value,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN    vdd.OInv_Trans_Type = 24
                                                OR vdd.OInv_Trans_Type = 25
                                           THEN
                                              vdd.Diff_ValueExSTax
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Gross_Value_Reduced,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN    vdd.OInv_Trans_Type = 19
                                                OR vdd.OInv_Trans_Type = 81
                                           THEN -- Excluded 81 Exampt from taxable value because dont adding while adding invoice in annexc dated 15/02/2017 Old task 12793
                                              0
                                           ELSE
                                              vdd.Diff_ValueExSTax
                                        END
                                  END),
                               0)
                               Taxable_Value,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN    vdd.OInv_Trans_Type = 24
                                                OR vdd.OInv_Trans_Type = 25
                                           THEN
                                              vdd.Diff_ValueExSTax
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Taxable_Value_Reduced,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN    vdd.OInv_Trans_Type = 19
                                                OR vdd.OInv_Trans_Type = 41
                                                OR vdd.OInv_Trans_Type = 42
                                           THEN
                                              0
                                           ELSE
                                              vdd.Diff_STaxFED_ST
                                        END
                                  END),
                               0)
                               Diff_STaxFED_ST,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN    vdd.OInv_Trans_Type = 24
                                                OR vdd.OInv_Trans_Type = 25
                                           THEN
                                              vdd.Diff_STaxFED_ST
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Diff_STaxFED_ST_Reduced,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN vdd.OInv_Trans_Type = 41
                                           THEN
                                              vdd.Diff_STaxFED_ST
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Diff_STaxFED_ST_Electric,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN vdd.OInv_Trans_Type = 42
                                           THEN
                                              vdd.Diff_STaxFED_ST
                                           ELSE
                                              0
                                        END
                                  END),
                               0)
                               Diff_STaxFED_ST_ReRollable,
                            NVL (SUM (vdd.Diff_STWH), 0) Diff_STWH,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id = 7
                                     THEN
                                        vdd.Diff_STaxFED_ST
                                     ELSE
                                        0
                                  END),
                               0)
                               Tax_Amount_Steel,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN     vdd.OInv_Type = 3
                                                AND vdd.doc_type_ID = 10
                                           THEN
                                              NVL (vdd.Diff_Further_Tax, 0)
                                           ELSE
                                              NVL (vdd.Diff_Further_Tax, 0)
                                        END
                                  END),
                               0)
                               Further_Tax_Reg_UnReg,
                            NVL (
                               SUM (
                                  CASE
                                     WHEN vdd.Reason_id != 7
                                     THEN
                                        CASE
                                           WHEN     vdd.OInv_Type = 3
                                                AND vdd.doc_type_ID = 10
                                           THEN
                                              NVL (vdd.Diff_Extra_Tax, 0)
                                           ELSE
                                              NVL (vdd.Diff_Extra_Tax, 0)
                                        END
                                  END),
                               0)
                               Diff_Extra_Tax_Reg_UnReg,
                            vdd.doc_type_ID,
                            vrm.ST_Tax_Period
                       FROM FORM_DCN_DETAILS vdd
                            INNER JOIN IRIS.WORKFLOW vrm
                               ON     vdd.FORM_ID = vrm.Transaction_ID
                                  AND vrm.CASE_STATUS_cODE = 1
                      WHERE     vdd.OInv_Type = 3
                            AND vdd.CASE_STATUS_cODE = 1
                            AND vdd.doc_type_ID NOT IN (11, 12)
                            AND vdd.form_id = p_form_id
                   GROUP BY vdd.FORM_ID,
                            vrm.Registration_no,
                            vrm.ST_Tax_Period,
                            doc_type_ID) tab1) tab2) b On 1=1 --and  b.Form_id=p_form_id
    Where Amount_Type_Code=2902 AND B.doc_type_id=10
    AND Amount_Code in ('100220','100222','100202','100210','100213','100217','100207','100201',/*'100209','100208','100225')


    ) b on (a.Transaction_ID=b.Form_ID    and a.amount_code=b.amount_code)
    When Matched Then Update
          set a.Col_A=NVL((a.Col_A-B.Col_A),0), A.Col_b=NVL((A.Col_b-B.COl_B),0), A.Col_C=NVL((A.Col_C-B.Col_C),0);
          COMMIT;
    ----------------------------END DEBIT NOTE CALCULATIONS-------------------------------
  END Update_DCN_SI;
  -------------------------Calculating Debit/Credit Note Against Purchase Invoices--------
  Procedure Update_DCN_PI(p_form_id in Number) AS
  BEGIN
                            ---START DEBIT NOTE CALCULATIONS---
        Merge Into IRIS.WF_DATA a
        Using
        ( Select  B.Form_id Form_ID, a.Amount_Code,
            Case  When Amount_Code in ('100101') Then GROSS_VALUE_FIXED
                 When Amount_Code in ('100102') Then GROSS_VALUE_UNREGISTERED
                 When Amount_Code in ('100104') Then GROSS_VALUE         
              End  Col_A,

            Case When Amount_Code in ('100101') Then TAXABLE_VALUE_FIXED
                 When Amount_Code in ('100102') Then NULL
                 When Amount_Code in ('100104') Then TAXABLE_VALUE
            End  Col_b,

            Case When Amount_Code in ('100101') Then TAXABLE_VALUE_FIXED
                When Amount_Code in ('100102') Then NULL
                When Amount_Code in ('100104') Then TAX_AMOUNT
             End  Col_C
    From IRIS.Sa_Amounts a  Join (SELECT tab1.FORM_ID FORM_ID,
          tab1.Gross_Value,
          tab1.Gross_Value_UnRegistered,
          tab1.Gross_Value_Fixed,
          tab1.doc_type_id,
          (  tab1.Taxable_Value
           - (SELECT NVL (SUM (vdd.Diff_ValueExSTax), 0)
                FROM FORM_DCN_DETAILS vdd
                     INNER JOIN FORM_PURCHASE_INVOICES vdd2
                        ON     vdd2.Doc_Date = vdd.Doc_Date
                           AND vdd2.Doc_NO = vdd.OInv_No
                           AND (vdd2.Rate_ID = 10 OR vdd2.Rate_ID = 123) --------Excludes the exampts goods from taxable value. 3/02/2017 Shahid
                           AND vdd2.CASE_STATUS_CODE = 1
                           AND vdd2.FORM_ID IN (SELECT vrm.TRANSACTION_ID
                                                  FROM IRIS.WORKFLOW vrm
                                                 WHERE     vrm.Registration_no =
                                                              tab1.Registration_no
                                                       AND vrm.ST_Tax_Period <>
                                                              tab1.ST_Tax_Period
                                                       -- AND vrm.Return_Status = 3
                                                       AND vrm.CASE_STATUS_CODE =
                                                              1)
               WHERE     vdd.FORM_ID = tab1.FORM_ID
                     AND vdd.type_1 = 1
                     AND vdd.OInv_Type = 1
                     AND vdd.OInv_Trans_Type <> 11
                     AND vdd.CASE_STATUS_CODE = 1))
             Taxable_Value,
          (  tab1.Taxable_Value_Fixed
           - (SELECT NVL (SUM (vdd.Diff_ValueExSTax), 0)
                FROM FORM_DCN_DETAILS vdd
                     INNER JOIN form_purchase_invoices vdd2
                        ON     vdd2.Doc_Date = vdd.Doc_Date
                           AND vdd2.Doc_No = vdd.OInv_No
                           AND vdd2.Rate_ID = 10
                           AND vdd2.CASE_STATUS_CODE = 1
                           AND vdd2.FORM_ID IN (SELECT vrm.TRANSACTION_ID
                                                  FROM IRIS.WORKFLOW vrm
                                                 WHERE     vrm.Registration_no =
                                                              tab1.Registration_no
                                                       AND vrm.ST_Tax_Period <>
                                                              tab1.ST_Tax_Period
                                                       --AND vrm.Return_Status = 3
                                                       AND vrm.CASE_STATUS_CODE =
                                                              1)
               WHERE     vdd.FORM_ID = tab1.FORM_ID
                     AND vdd.Type_1 = 1
                     AND vdd.OInv_Type = 1
                     AND vdd.OInv_Trans_Type = 11
                     AND vdd.CASE_STATUS_CODE = 1))
             Taxable_Value_Fixed,
          tab1.Tax_Amount,
          tab1.Tax_Amount_Fixed,
          tab1.STWH
     FROM (  SELECT vdd.FORM_ID,
                    vrm.Registration_no,
                    vrm.ST_Tax_Period,
                    NVL (
                       SUM (
                          CASE
                             WHEN VDD.TYPE_1 = 1 AND vdd.OInv_Trans_Type <> 11
                             THEN
                                vdd.Diff_ValueExSTax
                             ELSE
                                0
                          END),
                       0)
                       Gross_Value,
                    NVL (
                       SUM (
                          CASE
                             WHEN vdd.TYPE_1 <> 1 THEN vdd.Diff_ValueExSTax
                             ELSE 0
                          END),
                       0)
                       Gross_Value_UnRegistered,
                    NVL (
                       SUM (
                          CASE
                             WHEN vdd.TYPE_1 = 1 AND vdd.OInv_Trans_Type = 11
                             THEN
                                vdd.Diff_ValueExSTax
                             ELSE
                                0
                          END),
                       0)
                       Gross_Value_Fixed,
                    NVL (
                       SUM (
                          CASE
                             WHEN (       vdd.TYPE_1 = 1
                                      AND (   vdd.OInv_Trans_Type = 6
                                           OR vdd.OInv_Trans_Type = 11
                                           OR vdd.OInv_Trans_Type = 40
                                           OR vdd.OInv_Trans_Type = 72 --------Excludes the exampts goods from taxable value.
                                                                      )
                                   OR vdd.TYPE_1 <> 1)
                             THEN
                                0
                             ELSE
                                vdd.Diff_ValueExSTax
                          END),
                       0)
                       Taxable_Value,
                    NVL (
                       SUM (
                          CASE
                             WHEN vdd.TYPE_1 = 1 AND vdd.OInv_Trans_Type = 11
                             THEN
                                vdd.Diff_ValueExSTax
                             ELSE
                                0
                          END),
                       0)
                       Taxable_Value_Fixed,
                    NVL (
                       SUM (
                          CASE
                             WHEN (       vdd.TYPE_1 = 1
                                      AND (   vdd.OInv_Trans_Type = 6
                                           OR vdd.OInv_Trans_Type = 11
                                           OR vdd.OInv_Trans_Type = 40)
                                   OR vdd.TYPE_1 <> 1)
                             THEN
                                0
                             ELSE
                                vdd.Diff_STaxFED_ST
                          END),
                       0)
                       Tax_Amount,
                    NVL (
                       SUM (
                          CASE
                             WHEN vdd.TYPE_1 = 1 AND vdd.OInv_Trans_Type = 11
                             THEN
                                vdd.Diff_STaxFED_ST
                             ELSE
                                0
                          END),
                       0)
                       Tax_Amount_Fixed,
                    NVL (SUM (vdd.Diff_STWH), 0) STWH,
                    vdd.doc_type_id
               FROM FORM_DCN_DETAILS vdd
                    INNER JOIN IRIS.WORKFLOW vrm
                       ON     vrm.TRANSACTION_ID = vdd.FORM_ID
                          AND vrm.CASE_STATUS_CODE = 1
              WHERE     vdd.OInv_Type = 1
                    AND vdd.case_status_code = 1
                    AND vdd.Doc_Type_ID NOT IN (11, 12)
                    AND vdd.Form_id=p_form_id
           GROUP BY vdd.FORM_ID,
                    vrm.Registration_no,
                    vrm.ST_Tax_Period,
                    vdd.doc_type_id) tab1) b On 1=1 --and  b.Form_id=p_form_id
    Where Amount_Type_Code=2901 AND B.doc_type_id=9
    AND Amount_Code in ('100101','100102','100104')

    ) b on (a.Transaction_ID=b.Form_ID    and a.amount_code=b.amount_code)
    When Matched Then Update
          set a.Col_A=NVL((a.Col_A+B.Col_A),0), A.Col_b=NVL((A.Col_b+B.COl_B),0), A.Col_C=NVL((A.Col_C+B.Col_C),0);
          COMMIT;
                        ----END DEBIT NOTE CALCULATIONS-----
                        ----START CREDIT NOTE CALCULATIONS--
     Merge Into IRIS.WF_DATA a
        Using
        ( Select  B.Form_id Form_ID, a.Amount_Code,
            Case  When Amount_Code in ('100101') Then GROSS_VALUE_FIXED
                 When Amount_Code in ('100102') Then GROSS_VALUE_UNREGISTERED
                 When Amount_Code in ('100104') Then GROSS_VALUE         
              End  Col_A,

            Case When Amount_Code in ('100101') Then TAXABLE_VALUE_FIXED
                 When Amount_Code in ('100102') Then NULL
                 When Amount_Code in ('100104') Then TAXABLE_VALUE
            End  Col_b,

            Case When Amount_Code in ('100101') Then TAXABLE_VALUE_FIXED
                When Amount_Code in ('100102') Then NULL
                When Amount_Code in ('100104') Then TAX_AMOUNT
             End  Col_C
    From IRIS.Sa_Amounts a  JOin (SELECT tab1.FORM_ID FORM_ID,
          tab1.Gross_Value,
          tab1.Gross_Value_UnRegistered,
          tab1.Gross_Value_Fixed,
          tab1.doc_type_id,
          (  tab1.Taxable_Value
           - (SELECT NVL (SUM (vdd.Diff_ValueExSTax), 0)
                FROM FORM_DCN_DETAILS vdd
                     INNER JOIN FORM_PURCHASE_INVOICES vdd2
                        ON     vdd2.Doc_Date = vdd.Doc_Date
                           AND vdd2.Doc_NO = vdd.OInv_No
                           AND (vdd2.Rate_ID = 10 OR vdd2.Rate_ID = 123) --------Excludes the exampts goods from taxable value. 3/02/2017 Shahid
                           AND vdd2.CASE_STATUS_CODE = 1
                           AND vdd2.FORM_ID IN (SELECT vrm.TRANSACTION_ID
                                                  FROM IRIS.WORKFLOW vrm
                                                 WHERE     vrm.Registration_no =
                                                              tab1.Registration_no
                                                       AND vrm.ST_Tax_Period <>
                                                              tab1.ST_Tax_Period
                                                       -- AND vrm.Return_Status = 3
                                                       AND vrm.CASE_STATUS_CODE =
                                                              1)
               WHERE     vdd.FORM_ID = tab1.FORM_ID
                     AND vdd.type_1 = 1
                     AND vdd.OInv_Type = 1
                     AND vdd.OInv_Trans_Type <> 11
                     AND vdd.CASE_STATUS_CODE = 1))
             Taxable_Value,
          (  tab1.Taxable_Value_Fixed
           - (SELECT NVL (SUM (vdd.Diff_ValueExSTax), 0)
                FROM FORM_DCN_DETAILS vdd
                     INNER JOIN form_purchase_invoices vdd2
                        ON     vdd2.Doc_Date = vdd.Doc_Date
                           AND vdd2.Doc_No = vdd.OInv_No
                           AND vdd2.Rate_ID = 10
                           AND vdd2.CASE_STATUS_CODE = 1
                           AND vdd2.FORM_ID IN (SELECT vrm.TRANSACTION_ID
                                                  FROM IRIS.WORKFLOW vrm
                                                 WHERE     vrm.Registration_no =
                                                              tab1.Registration_no
                                                       AND vrm.ST_Tax_Period <>
                                                              tab1.ST_Tax_Period
                                                       --AND vrm.Return_Status = 3
                                                       AND vrm.CASE_STATUS_CODE =
                                                              1)
               WHERE     vdd.FORM_ID = tab1.FORM_ID
                     AND vdd.Type_1 = 1
                     AND vdd.OInv_Type = 1
                     AND vdd.OInv_Trans_Type = 11
                     AND vdd.CASE_STATUS_CODE = 1))
             Taxable_Value_Fixed,
          tab1.Tax_Amount,
          tab1.Tax_Amount_Fixed,
          tab1.STWH
     FROM (  SELECT vdd.FORM_ID,
                    vrm.Registration_no,
                    vrm.ST_Tax_Period,
                    NVL (
                       SUM (
                          CASE
                             WHEN VDD.TYPE_1 = 1 AND vdd.OInv_Trans_Type <> 11
                             THEN
                                vdd.Diff_ValueExSTax
                             ELSE
                                0
                          END),
                       0)
                       Gross_Value,
                    NVL (
                       SUM (
                          CASE
                             WHEN vdd.TYPE_1 <> 1 THEN vdd.Diff_ValueExSTax
                             ELSE 0
                          END),
                       0)
                       Gross_Value_UnRegistered,
                    NVL (
                       SUM (
                          CASE
                             WHEN vdd.TYPE_1 = 1 AND vdd.OInv_Trans_Type = 11
                             THEN
                                vdd.Diff_ValueExSTax
                             ELSE
                                0
                          END),
                       0)
                       Gross_Value_Fixed,
                    NVL (
                       SUM (
                          CASE
                             WHEN (       vdd.TYPE_1 = 1
                                      AND (   vdd.OInv_Trans_Type = 6
                                           OR vdd.OInv_Trans_Type = 11
                                           OR vdd.OInv_Trans_Type = 40
                                           OR vdd.OInv_Trans_Type = 72 --------Excludes the exampts goods from taxable value.
                                                                      )
                                   OR vdd.TYPE_1 <> 1)
                             THEN
                                0
                             ELSE
                                vdd.Diff_ValueExSTax
                          END),
                       0)
                       Taxable_Value,
                    NVL (
                       SUM (
                          CASE
                             WHEN vdd.TYPE_1 = 1 AND vdd.OInv_Trans_Type = 11
                             THEN
                                vdd.Diff_ValueExSTax
                             ELSE
                                0
                          END),
                       0)
                       Taxable_Value_Fixed,
                    NVL (
                       SUM (
                          CASE
                             WHEN (       vdd.TYPE_1 = 1
                                      AND (   vdd.OInv_Trans_Type = 6
                                           OR vdd.OInv_Trans_Type = 11
                                           OR vdd.OInv_Trans_Type = 40)
                                   OR vdd.TYPE_1 <> 1)
                             THEN
                                0
                             ELSE
                                vdd.Diff_STaxFED_ST
                          END),
                       0)
                       Tax_Amount,
                    NVL (
                       SUM (
                          CASE
                             WHEN vdd.TYPE_1 = 1 AND vdd.OInv_Trans_Type = 11
                             THEN
                                vdd.Diff_STaxFED_ST
                             ELSE
                                0
                          END),
                       0)
                       Tax_Amount_Fixed,
                    NVL (SUM (vdd.Diff_STWH), 0) STWH,
                    vdd.doc_type_id
               FROM FORM_DCN_DETAILS vdd
                    INNER JOIN IRIS.WORKFLOW vrm
                       ON     vrm.TRANSACTION_ID = vdd.FORM_ID
                          AND vrm.CASE_STATUS_CODE = 1
              WHERE     vdd.OInv_Type = 1
                    AND vdd.case_status_code = 1
                    AND vdd.Doc_Type_ID NOT IN (11, 12)
                    AND vdd.Form_id = p_form_id
           GROUP BY vdd.FORM_ID,
                    vrm.Registration_no,
                    vrm.ST_Tax_Period,
                    vdd.doc_type_id) tab1) b On 1=1 --and  b.Form_id=p_form_id
    Where Amount_Type_Code=2901 AND B.doc_type_id=10
    AND Amount_Code in ('100101','100102','100104')
    ) b on (a.Transaction_ID=b.Form_ID    and a.amount_code=b.amount_code)
    When Matched Then Update
          set a.Col_A=NVL((a.Col_A-B.Col_A),0), A.Col_b=NVL((A.Col_b-B.COl_B),0), A.Col_C=NVL((A.Col_C-B.Col_C),0);
          COMMIT;
                        --END DEBIT NOTE CALCULATIONS--
  END Update_DCN_PI;*/
  -----------------------------------------------------
  --------------- Calculate 7a, 7b and 7c
  Procedure Calculate_7ABC (p_form_id in Number) As
  l_row_count number(10) :=0;
  V_vat_amount      NUMBER:=0;
  V_case_stage_code  NUMBER :=0;
  V_diff_staxfed_st NUMBER:=0;
  V_7A              NUMBER:=0;
  V_7B              NUMBER:=0;
  V_7C              NUMBER:=0;
  V_Return_id         NUMBER:=0;
  v_vat_amount_inadmis NUMBER:=0;
  v_reg_number Varchar(20);
  v_tax_period varchar(10);
  v_start_tax_period date;
  v_end_tax_period date;
  v_prev_return_id number :=0;
  v_prev_tax_month varchar(10);
  v_2_prev_return_id number:=0;
  v_2_prev_tax_month varchar(10);
  v_draft_vat_amount number;
  v_2_draft_vat_amount number;
  v_submitted_vat_amount number;
  v_sent_date date;
  v_task_code number;
  
  

  Begin
   ---------------------Get Return_ID---------------
   
    ---Select registration_no,st_tax_period,task_code into v_reg_number,v_tax_period,v_task_code from IRIS.WORKFLOW where transaction_id=p_form_id;
    Select registration_no,to_char(period_start_date,'YYYYMM') AS  st_tax_period,task_code into v_reg_number,v_tax_period,v_task_code from IRIS.WORKFLOW where transaction_id=p_form_id;
   
   begin
    Select transaction_id,to_char(period_start_date,'YYYYMM') st_tax_period,sent_date into v_prev_return_id,  v_prev_tax_month,  v_sent_date from IRIS.WORKFLOW where registration_no=v_reg_number 
    and to_char(period_start_date,'YYYYMM')=to_char(add_months(to_Date(to_char(v_tax_period),'YYYYMM'),-1),'YYYYMM')
     and task_code=v_task_code and case_stage_code=2 and case_status_code=2;
    
    EXCEPTION WHEN NO_DATA_FOUND THEN
                v_return_id :=0;
                v_tax_period:=NULL;
    END;
    
    begin
    Select transaction_id,to_char(period_start_date,'YYYYMM') st_tax_period into v_2_prev_return_id,  v_2_prev_tax_month from IRIS.WORKFLOW where registration_no=v_reg_number and to_char(period_start_date,'YYYYMM')=to_char(add_months(to_Date(to_char(v_tax_period),'YYYYMM'),-2),'YYYYMM') and task_code=v_task_code and case_stage_code=2 and case_status_code=2;
    
    EXCEPTION WHEN NO_DATA_FOUND THEN
                v_return_id :=0;
                v_tax_period:=NULL;
    END;
        
     begin
        SELECT 
             Sum(NVL(SI.VAT_AMOUNT,0)) INTO v_draft_vat_amount
          FROM 
              FORM_SALE_INVOICES SI,IRIS.WORKFLOW wf
          WHERE WF.transaction_id=SI.form_id
              AND wf.case_stage_code=1 and wf.case_Status_code=2
              AND SI.DOC_TYPE_ID=4 
              AND SI.DDOC_ID IN
                         (SELECT
                               PI.DDOC_ID
                          FROM
                              FORM_PURCHASE_INVOICES PI
                           WHERE 
                              PI.FORM_ID=v_prev_return_id and Splr_Trust_Status=1 and splr_type = 1 and NVL(IS_INADMIS,0)=0);
        
      EXCEPTION WHEN NO_DATA_FOUND THEN
                v_draft_vat_amount :=0;
     END;
                
    BEGIN
    SELECT 
             Sum(NVL(SI.VAT_AMOUNT,0)) INTO v_submitted_vat_amount
          FROM 
              FORM_SALE_INVOICES SI,IRIS.WORKFLOW wf
          WHERE WF.transaction_id=SI.form_id
              AND wf.case_stage_code=2
              and wf.case_Status_code=2
              and wf.sent_date>v_sent_date
              AND SI.DOC_TYPE_ID=4 
              AND SI.DDOC_ID IN
                         (SELECT
                               PI.DDOC_ID
                          FROM
                              FORM_PURCHASE_INVOICES PI
                           WHERE 
                              PI.FORM_ID in (v_prev_return_id,v_2_prev_return_id) 
                              and Splr_Trust_Status=1 and splr_type = 1  and NVL(IS_INADMIS,0)=0);
               
        
      EXCEPTION WHEN NO_DATA_FOUND THEN
                v_submitted_vat_amount :=0;
                
     END;
     
     
     
     BEGIN
    SELECT 
             Sum(NVL(SI.VAT_AMOUNT,0)) INTO v_2_draft_vat_amount
          FROM 
              FORM_SALE_INVOICES SI,IRIS.WORKFLOW wf
          WHERE WF.transaction_id=SI.form_id
              AND wf.case_stage_code=1
              and wf.case_Status_code=2
              AND SI.DOC_TYPE_ID=4 
              AND SI.DDOC_ID IN
                         (SELECT
                               PI.DDOC_ID
                          FROM
                              FORM_PURCHASE_INVOICES PI
                           WHERE 
                              PI.FORM_ID=v_2_prev_return_id and Splr_Trust_Status=1 and splr_type = 1  and NVL(IS_INADMIS,0)=0);
               
               
      EXCEPTION WHEN NO_DATA_FOUND THEN
                v_2_draft_vat_amount :=0;
             
     END;     
         
    
    V_7A:=v_draft_vat_amount /*-v_vat_amount_inadmis*/;
    V_7B:=v_submitted_vat_amount;
    V_7C:=v_2_draft_vat_amount;
    
    /*
   
    begin
   select sum(nvl(vat_amount,0)) into v_vat_amount_inadmis from form_purchase_invoices where form_id = p_form_id and is_inadmis = 1;

    EXCEPTION WHEN NO_DATA_FOUND THEN
                v_vat_amount_inadmis :=0;
        END;
      begin   
         SELECT
               FORM_ID into V_Return_id
          FROM 
              FORM_SALE_INVOICES SI
          WHERE SI.DOC_TYPE_ID=4 AND 
              SI.DDOC_ID =
                         (SELECT
                               PI.DDOC_ID
                          FROM
                              FORM_PURCHASE_INVOICES PI
                           WHERE 
                              PI.FORM_ID=p_form_id and rownum=1 and Splr_Trust_Status=1 and splr_type = 1);
        EXCEPTION WHEN NO_DATA_FOUND THEN
                V_Return_id :=0;
        END;
-----------------Get Calculated Tax_Amount----------------------------               
    begin
        SELECT CASE_STAGE_CODE INTO V_case_stage_code  FROM IRIS.WORKFLOW WHERE TRANSACTION_ID = V_Return_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
                V_case_stage_code :=0;
    END;
       IF (V_case_stage_code = 1) THEN -- CHECK IF ITS IN DRAFT MODE
        begin   
          SELECT
               Sum(SI.VAT_AMOUNT) into V_vat_amount
          FROM FORM_SALE_INVOICES SI
          WHERE SI.DOC_TYPE_ID=4 
                 AND FORM_ID =V_Return_id;
        EXCEPTION WHEN NO_DATA_FOUND THEN
                V_vat_amount :=0;
        END;
        
        begin
               SELECT 
                     sum(Diff_STaxFED_ST) INTO V_diff_staxfed_st 
               from 
                  form_dcn_details
               where 
               DOC_TYPE_ID=10 
               and OINV_TYPE=3 
               AND FORM_ID=V_Return_id;
        EXCEPTION WHEN NO_DATA_FOUND THEN
                V_diff_staxfed_st :=0;
        END;
              --------------------------
            V_7A:=(NVL(V_vat_amount,0)+nvl(V_diff_staxfed_st,0)) - v_vat_amount_inadmis;
            
       ELSIF V_case_stage_code = 2 THEN -- RETURN IN SUBMITTED TO CALCULATE 7B
       
    begin 
       SELECT
               Sum(SI.VAT_AMOUNT) into V_vat_amount
          FROM FORM_SALE_INVOICES SI
          WHERE SI.DOC_TYPE_ID=4 
                 AND FORM_ID =V_Return_id;
        EXCEPTION WHEN NO_DATA_FOUND THEN
                V_vat_amount :=0;
        END;

        Begin
               SELECT 
                     sum(Diff_STaxFED_ST) INTO V_diff_staxfed_st 
               from 
                  form_dcn_details
               where 
               DOC_TYPE_ID=10 
               and OINV_TYPE=3 
               AND FORM_ID=V_Return_id;
           EXCEPTION WHEN NO_DATA_FOUND THEN
                V_diff_staxfed_st :=0;
        END;
       
          V_7B:=V_Return_id;--NVL(V_vat_amount,0)+nvl(V_diff_staxfed_st,0);
        
      END IF;
    ---- Update/Insert Amount Code in WF DATA --------------------
    --- 7A----------
  Begin  
    SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100111' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
                l_row_count :=0;
        END;
        */
    Begin  
    SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100111' and transaction_id = p_form_id;
   EXCEPTION WHEN NO_DATA_FOUND THEN
                l_row_count :=0;
        END;
    
    IF ( l_row_count = 0 ) THEN
          INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
          VALUES (p_form_id,'100111',V_7A,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = V_7A WHERE amount_code = '100111' and transaction_id = p_form_id;
  END IF;
  
   --- 7B ----------------
   Begin
    SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100112' and transaction_id = p_form_id;
  EXCEPTION WHEN NO_DATA_FOUND THEN
                l_row_count :=0;
    END;
    IF ( l_row_count = 0 ) THEN
          INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
          VALUES (p_form_id,'100112',V_7B,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = V_7B WHERE amount_code = '100112' and transaction_id = p_form_id;
  END IF;
  
  
  Begin
    SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100113' and transaction_id = p_form_id;
  EXCEPTION WHEN NO_DATA_FOUND THEN
                l_row_count :=0;
    END;
    IF ( l_row_count = 0 ) THEN
          INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
          VALUES (p_form_id,'100113',V_7C,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_C = V_7C WHERE amount_code = '100113' and transaction_id = p_form_id;
  END IF;
  
 Commit;
 
 

  
  END Calculate_7ABC;
  
/* PROCEDURE Update_Amount_code_200101 (p_form_id in Number) As
  l_row_count number(10) :=0;
  
   v_tax_period       VARCHAR2(8);
   v_transaction_id       NUMBER :=0; 
   v_registration_no      VARCHAR2(13);
   
    l_domestic_purchase  NUMBER :=0;
    l_import  NUMBER :=0;
    l_total  NUMBER :=0;
  
  BEGIN
    --------------Get ST_TAX_PERIOD 1-----------------------------
    Select to_char(period_start_date,'YYYYMM') st_tax_period,registration_no into v_tax_period,v_registration_no
      from IRIS.WORKFLOW 
     where transaction_id = p_form_id;
     
        BEGIN

            Select  transaction_id into v_transaction_id
            from  IRIS.WORKFLOW 
            where registration_no = v_registration_no and case_stage_code=2 and to_char(period_start_date,'YYYYMM') = to_char(add_months(to_Date(to_char(v_tax_period),'YYYYMM'),-1),'YYYYMM');
             
            IF v_transaction_id is not null THEN
                select nvl(COL_A,0),nvl(COL_B,0),nvl(COL_C,0) into l_domestic_purchase,l_import,l_total  From IRIS.WF_DATA where transaction_id = v_transaction_id and amount_code = '200104';
            else
                 l_domestic_purchase :=0;
                 l_import :=0;
                 l_total :=0;
            end if;
                
            Begin 
                SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '200101' and transaction_id = p_form_id;
                IF ( l_row_count = 0 ) THEN
                    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_A,COL_B,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
                    VALUES (p_form_id,'200101',l_domestic_purchase,l_import,l_total,0,0);
                  ELSE
                    UPDATE IRIS.WF_DATA SET COL_A = NVL(l_domestic_purchase,0),COL_B = NVL(l_import,0),COL_C = NVL(l_total,0) WHERE amount_code = '200101' and transaction_id = p_form_id;
                  END IF;
            END;

        End;
   EXCEPTION
    WHEN OTHERS THEN
            l_domestic_purchase :=0;

  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_200101');
          ROLLBACK;  


  End Update_Amount_code_200101;*/
  
  PROCEDURE Update_Amount_code_200101(p_form_id in Number) As
    l_row_count number(10) := 0;
  
    v_tax_period      VARCHAR2(8);
    v_transaction_id  NUMBER := 0;
    v_registration_no VARCHAR2(13);
  
    l_domestic_purchase NUMBER := 0;
    l_import            NUMBER := 0;
    l_total             NUMBER := 0;
  
  BEGIN
    --------------Get ST_TAX_PERIOD 1-----------------------------
    Select to_char(period_start_date, 'YYYYMM') st_tax_period,
           registration_no
      into v_tax_period, v_registration_no
      from IRIS.WORKFLOW
     where transaction_id = p_form_id;    
        
if (to_number(IRIS.app_options.get_option ('START_ST_TAX'))= to_number(v_tax_period) OR to_number(IRIS.app_options.get_option ('START_ST_QUARTER')) = to_number(v_tax_period)) then
  
MERGE INTO IRIS.WF_DATA A
USING (
SELECT
W.TRANSACTION_ID,AMOUNT_CODE,V.CLOSING_VALUE COL_A,V.IMP_CLOSING_VALUE COL_B
FROM IRIS_STRV.FORM_CF_DETAILS_FOR_STRV V
JOIN IRIS.WORKFLOW W ON V.REGISTRATION_NO = W.REGISTRATION_NO
JOIN (SELECT AMOUNT_CODE FROM IRIS.SA_AMOUNTS A WHERE A.AMOUNT_CODE = '200101') AMT ON 1=1
WHERE W.TASK_CODE in ( 2171,2175,2172,2174,2192,2193,2194) AND W.CASE_STAGE_CODE = 1 AND W.CASE_STATUS_CODE IN (2)
AND W.TRANSACTION_ID=p_form_id
) B ON (A.TRANSACTION_ID=B.TRANSACTION_ID AND A.AMOUNT_CODE=B.AMOUNT_CODE)
WHEN MATCHED THEN UPDATE SET A.COL_A=B.COL_A, A.COL_B=B.COL_B
WHEN NOT MATCHED THEN INSERT (A.TRANSACTION_ID, A.AMOUNT_CODE,A.COL_A,A.COL_B,A.SOURCE_REGISTRATION_NO_A,A.SOURCE_REGISTRATION_NO_B)
VALUES(B.TRANSACTION_ID, B.AMOUNT_CODE,B.COL_A,B.COL_B,0,0);

ELSE --if (to_number(IRIS.app_options.get_option ('START_ST_TAX'))= to_number(v_tax_period) OR to_number(IRIS.app_options.get_option ('START_ST_QUARTER')) = to_number(v_tax_period)) then
  
    BEGIN
    
       Select max(transaction_id)
        into v_transaction_id
        from IRIS.WORKFLOW
       where registration_no = v_registration_no
         and case_stage_code = 2
         and case_Status_Code in (2,4)
         AND TASK_CODE in ( 2171,2175,2172,2174,2192,2193,2194)
         and to_char(period_start_date, 'YYYYMM') =
             to_char(add_months(to_Date(to_char(v_tax_period), 'YYYYMM'),
                                -1),
                     'YYYYMM');
    
      IF v_transaction_id is not null THEN
        select nvl(COL_A, 0), nvl(COL_B, 0), nvl(COL_C, 0)
          into l_domestic_purchase, l_import, l_total
          From IRIS.WF_DATA
         where transaction_id = v_transaction_id
           and amount_code = '200104';
      else
        l_domestic_purchase := 0;
        l_import            := 0;
        l_total             := 0;
      end if;
    
      Begin
        SELECT count(*)
          INTO l_row_count
          FROM IRIS.WF_DATA
         WHERE amount_code = '200101'
           and transaction_id = p_form_id;
        IF (l_row_count = 0) THEN
          INSERT INTO IRIS.WF_DATA
            (TRANSACTION_ID,
             AMOUNT_CODE,
             COL_A,
             COL_B,
             COL_C,
             SOURCE_REGISTRATION_NO_A,
             SOURCE_REGISTRATION_NO_B)
          VALUES
            (p_form_id,
             '200101',
             l_domestic_purchase,
             l_import,
             l_total,
             0,
             0);
        ELSE
          UPDATE IRIS.WF_DATA
             SET COL_A = NVL(l_domestic_purchase, 0),
                 COL_B = NVL(l_import, 0),
                 COL_C = NVL(l_total, 0)
           WHERE amount_code = '200101'
             and transaction_id = p_form_id;
        END IF;
      END;
    
    End;
  END IF; -- if (to_number(IRIS.app_options.get_option ('START_ST_TAX'))= to_number(v_tax_period) OR to_number(IRIS.app_options.get_option ('START_ST_QUARTER')) = to_number(v_tax_period)) then
  EXCEPTION
    WHEN OTHERS THEN
      l_domestic_purchase := 0;
      l_import  := 0;
      l_total  := 0;
    
  End Update_Amount_code_200101;
  
 /* 
    PROCEDURE Update_Amount_code_200201 (p_form_id in Number) As
  l_row_count number(10) :=0;
  
   v_tax_period       VARCHAR2(8);
   v_transaction_id       NUMBER :=0; 
   v_registration_no      VARCHAR2(13);
   
    l_domestic_purchase  NUMBER :=0;
    l_import  NUMBER :=0;
    l_total  NUMBER :=0;
  
  BEGIN
    --------------Get ST_TAX_PERIOD 0-----------------------------
    Select to_char(period_start_date,'YYYYMM') st_tax_period,registration_no into v_tax_period,v_registration_no
      from IRIS.WORKFLOW 
     where transaction_id = p_form_id;
     
        BEGIN

            Select  transaction_id into v_transaction_id
            from  IRIS.WORKFLOW 
            where registration_no = v_registration_no and case_stage_code=2 and to_char(period_start_date,'YYYYMM') = to_char(add_months(to_Date(to_char(v_tax_period),'YYYYMM'),-1),'YYYYMM');
             
            IF v_transaction_id is not null THEN
                select nvl(COL_A,0),nvl(COL_B,0),nvl(COL_C,0) into l_domestic_purchase,l_import,l_total  From IRIS.WF_DATA where transaction_id = v_transaction_id and amount_code = '200204';
            else
                 l_domestic_purchase :=0;
                 l_import :=0;
                 l_total :=0;
            end if;
                
            Begin 
                SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '200201' and transaction_id = p_form_id;
                IF ( l_row_count = 0 ) THEN
                    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_A,COL_B,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
                    VALUES (p_form_id,'200201',l_domestic_purchase,l_import,l_total,0,0);
                  ELSE
                    UPDATE IRIS.WF_DATA SET COL_A = NVL(l_domestic_purchase,0),COL_B = NVL(l_import,0),COL_C = NVL(l_total,0) WHERE amount_code = '200201' and transaction_id = p_form_id;
                  END IF;
            END;

        End;
      EXCEPTION
    WHEN OTHERS THEN
            l_domestic_purchase :=0;

      IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_200201');
          ROLLBACK; 

  End Update_Amount_code_200201;
  */
  
  PROCEDURE Update_Amount_code_200201(p_form_id in Number) As
    l_row_count number(10) := 0;
  
    v_tax_period      VARCHAR2(8);
    v_transaction_id  NUMBER := 0;
    v_registration_no VARCHAR2(13);
  
    l_domestic_purchase NUMBER := 0;
    l_import            NUMBER := 0;
    l_total             NUMBER := 0;
  
  BEGIN
    --------------Get ST_TAX_PERIOD 0-----------------------------
    Select to_char(period_start_date, 'YYYYMM') st_tax_period,
           registration_no
      into v_tax_period, v_registration_no
      from IRIS.WORKFLOW
     where transaction_id = p_form_id;
     
    if (to_number(IRIS.app_options.get_option ('START_ST_TAX'))= to_number(v_tax_period) OR to_number(IRIS.app_options.get_option ('START_ST_QUARTER')) = to_number(v_tax_period)) then
  
    MERGE INTO IRIS.WF_DATA A
    USING (
    SELECT
    W.TRANSACTION_ID,AMOUNT_CODE,CLOSING_ST COL_A,IMP_CLOSING_ST COL_B
    FROM
    IRIS_STRV.FORM_CF_DETAILS_FOR_STRV V
    JOIN IRIS.WORKFLOW W ON V.REGISTRATION_NO = W.REGISTRATION_NO
    JOIN (SELECT AMOUNT_CODE FROM IRIS.SA_AMOUNTS A WHERE A.AMOUNT_CODE ='200201') AMT ON 1=1
    WHERE W.TASK_CODE in ( 2171,2175,2172,2174,2192,2193,2194) AND W.CASE_STAGE_CODE = 1 AND W.CASE_STATUS_CODE IN (2)
    AND W.TRANSACTION_ID=p_form_id
    ) B ON (A.TRANSACTION_ID=B.TRANSACTION_ID AND A.AMOUNT_CODE=B.AMOUNT_CODE)
    WHEN MATCHED THEN UPDATE SET A.COL_A=B.COL_A, A.COL_B=B.COL_B
    WHEN NOT MATCHED THEN INSERT (A.TRANSACTION_ID, A.AMOUNT_CODE,A.COL_A,A.COL_B,A.SOURCE_REGISTRATION_NO_A,A.SOURCE_REGISTRATION_NO_B)
    VALUES(B.TRANSACTION_ID, B.AMOUNT_CODE,B.COL_A,B.COL_B,0,0);

   ELSE --if (to_number(IRIS.app_options.get_option ('START_ST_TAX'))= to_number(v_tax_period) OR to_number(IRIS.app_options.get_option ('START_ST_QUARTER')) = to_number(v_tax_period)) then
  
  
    BEGIN
    
      Select max(transaction_id)
        into v_transaction_id
        from IRIS.WORKFLOW
       where registration_no = v_registration_no
         and case_stage_code = 2
         and case_Status_Code in (2,4)
         AND TASK_CODE in ( 2171,2175,2172,2174,2192,2193,2194)
         and to_char(period_start_date, 'YYYYMM') =
             to_char(add_months(to_Date(to_char(v_tax_period), 'YYYYMM'),
                                -1),
                     'YYYYMM');
    
      IF v_transaction_id is not null THEN
        select nvl(COL_A, 0), nvl(COL_B, 0), nvl(COL_C, 0)
          into l_domestic_purchase, l_import, l_total
          From IRIS.WF_DATA
         where transaction_id = v_transaction_id
           and amount_code = '200204';
      else
        l_domestic_purchase := 0;
        l_import            := 0;
        l_total             := 0;
      end if;
    
      Begin
        SELECT count(*)
          INTO l_row_count
          FROM IRIS.WF_DATA
         WHERE amount_code = '200201'
           and transaction_id = p_form_id;
        IF (l_row_count = 0) THEN
          INSERT INTO IRIS.WF_DATA
            (TRANSACTION_ID,
             AMOUNT_CODE,
             COL_A,
             COL_B,
             COL_C,
             SOURCE_REGISTRATION_NO_A,
             SOURCE_REGISTRATION_NO_B)
          VALUES
            (p_form_id,
             '200201',
             l_domestic_purchase,
             l_import,
             l_total,
             0,
             0);
        ELSE
          UPDATE IRIS.WF_DATA
             SET COL_A = NVL(l_domestic_purchase, 0),
                 COL_B = NVL(l_import, 0),
                 COL_C = NVL(l_total, 0)
           WHERE amount_code = '200201'
             and transaction_id = p_form_id;
        END IF;
      END;
    
    End;
    End IF;  --if (to_number(IRIS.app_options.get_option ('START_ST_TAX'))= to_number(v_tax_period) OR to_number(IRIS.app_options.get_option ('START_ST_QUARTER')) = to_number(v_tax_period)) then
  EXCEPTION
    WHEN OTHERS THEN
      l_domestic_purchase := 0;
      l_import            := 0;
      l_total             := 0;
  End Update_Amount_code_200201;
  /*
    PROCEDURE Update_Amount_code_200301 (p_form_id in Number) As
  l_row_count number(10) :=0;
  
   v_tax_period       VARCHAR2(8);
   v_transaction_id       NUMBER :=0; 
   v_registration_no      VARCHAR2(13);
   
    l_domestic_purchase  NUMBER :=0;
    l_import  NUMBER :=0;
    l_total  NUMBER :=0;
  
  BEGIN
    --------------Get ST_TAX_PERIOD 0-----------------------------
    Select to_char(period_start_date,'YYYYMM') st_tax_period,registration_no into v_tax_period,v_registration_no
      from IRIS.WORKFLOW 
     where transaction_id = p_form_id;
     
        BEGIN

            Select  transaction_id into v_transaction_id
            from  IRIS.WORKFLOW 
            where registration_no = v_registration_no and case_stage_code=2 and to_char(period_start_date,'YYYYMM') = to_char(add_months(to_Date(to_char(v_tax_period),'YYYYMM'),-1),'YYYYMM');
             
            IF v_transaction_id is not null THEN
                select nvl(COL_A,0),nvl(COL_B,0),nvl(COL_C,0) into l_domestic_purchase,l_import,l_total  From IRIS.WF_DATA where transaction_id = v_transaction_id and amount_code = '200304';
            else
                 l_domestic_purchase :=0;
                 l_import :=0;
                 l_total :=0;
            end if;
                
            Begin 
                SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '200301' and transaction_id = p_form_id;
                IF ( l_row_count = 0 ) THEN
                    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_A,COL_B,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
                    VALUES (p_form_id,'200301',l_domestic_purchase,l_import,l_total,0,0);
                  ELSE
                    UPDATE IRIS.WF_DATA SET COL_A = NVL(l_domestic_purchase,0),COL_B = NVL(l_import,0),COL_C = NVL(l_total,0) WHERE amount_code = '200301' and transaction_id = p_form_id;
                  END IF;
            END;

        End;
    EXCEPTION
    WHEN OTHERS THEN

         l_domestic_purchase :=0;
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_200301');
          ROLLBACK; 
           

  End Update_Amount_code_200301;
  */
  
  PROCEDURE Update_Amount_code_200301(p_form_id in Number) As
    l_row_count number(10) := 0;
  
    v_tax_period      VARCHAR2(8);
    v_transaction_id  NUMBER := 0;
    v_registration_no VARCHAR2(13);
  
    l_domestic_purchase NUMBER := 0;
    l_import            NUMBER := 0;
    l_total             NUMBER := 0;
  
  BEGIN
    --------------Get ST_TAX_PERIOD 0-----------------------------
    Select to_char(period_start_date, 'YYYYMM') st_tax_period,
           registration_no
      into v_tax_period, v_registration_no
      from IRIS.WORKFLOW
     where transaction_id = p_form_id;
     
    if (to_number(IRIS.app_options.get_option ('START_ST_TAX'))= to_number(v_tax_period) OR to_number(IRIS.app_options.get_option ('START_ST_QUARTER')) = to_number(v_tax_period)) then

    MERGE INTO IRIS.WF_DATA A
    USING (
    SELECT
    W.TRANSACTION_ID,AMOUNT_CODE,CLOSING_VAT COL_A,IMP_CLOSING_VAT COL_B
    FROM IRIS_STRV.FORM_CF_DETAILS_FOR_STRV V
    JOIN IRIS.WORKFLOW W ON V.REGISTRATION_NO = W.REGISTRATION_NO
    JOIN (SELECT AMOUNT_CODE FROM IRIS.SA_AMOUNTS A WHERE A.AMOUNT_CODE = '200301') AMT ON 1=1
    WHERE W.TASK_CODE in ( 2171,2175,2172,2174,2192,2193,2194) AND W.CASE_STAGE_CODE = 1 AND W.CASE_STATUS_CODE IN (2)
    AND W.TRANSACTION_ID=p_form_id
    ) B ON (A.TRANSACTION_ID=B.TRANSACTION_ID AND A.AMOUNT_CODE=B.AMOUNT_CODE)
    WHEN MATCHED THEN UPDATE SET A.COL_A=B.COL_A, A.COL_B=B.COL_B
    WHEN NOT MATCHED THEN INSERT (A.TRANSACTION_ID, A.AMOUNT_CODE,A.COL_A,A.COL_B,A.SOURCE_REGISTRATION_NO_A,A.SOURCE_REGISTRATION_NO_B)
    VALUES(B.TRANSACTION_ID, B.AMOUNT_CODE,B.COL_A,B.COL_B,0,0);
   
    ELSE -- if (to_number(IRIS.app_options.get_option ('START_ST_TAX'))= to_number(v_tax_period) OR to_number(IRIS.app_options.get_option ('START_ST_QUARTER')) = to_number(v_tax_period)) then
    
    BEGIN
    
       Select max(transaction_id)
        into v_transaction_id
        from IRIS.WORKFLOW
       where registration_no = v_registration_no
         and case_stage_code = 2
         and case_Status_Code in (2,4)
           AND TASK_CODE in ( 2171,2175,2172,2174,2192,2193,2194)
         and to_char(period_start_date, 'YYYYMM') =
             to_char(add_months(to_Date(to_char(v_tax_period), 'YYYYMM'),
                                -1),
                     'YYYYMM');
    
      IF v_transaction_id is not null THEN
        select nvl(COL_A, 0), nvl(COL_B, 0), nvl(COL_C, 0)
          into l_domestic_purchase, l_import, l_total
          From IRIS.WF_DATA
         where transaction_id = v_transaction_id
           and amount_code = '200304';
      else
        l_domestic_purchase := 0;
        l_import            := 0;
        l_total             := 0;
      end if;
    
      Begin
        SELECT count(*)
          INTO l_row_count
          FROM IRIS.WF_DATA
         WHERE amount_code = '200301'
           and transaction_id = p_form_id;
        IF (l_row_count = 0) THEN
          INSERT INTO IRIS.WF_DATA
            (TRANSACTION_ID,
             AMOUNT_CODE,
             COL_A,
             COL_B,
             COL_C,
             SOURCE_REGISTRATION_NO_A,
             SOURCE_REGISTRATION_NO_B)
          VALUES
            (p_form_id,
             '200301',
             l_domestic_purchase,
             l_import,
             l_total,
             0,
             0);
        ELSE
          UPDATE IRIS.WF_DATA
             SET COL_A = NVL(l_domestic_purchase, 0),
                 COL_B = NVL(l_import, 0),
                 COL_C = NVL(l_total, 0)
           WHERE amount_code = '200301'
             and transaction_id = p_form_id;
        END IF;
      END;
    
    End;
    
    End IF; -- if (to_number(IRIS.app_options.get_option ('START_ST_TAX'))= to_number(v_tax_period) OR to_number(IRIS.app_options.get_option ('START_ST_QUARTER')) = to_number(v_tax_period)) then
  EXCEPTION
    WHEN OTHERS THEN
      l_domestic_purchase := 0;
      l_import := 0;
      l_total := 0;
    
  End Update_Amount_code_200301;
  
   PROCEDURE Update_Amount_code_200302 (p_form_id in Number) As
 
  v_row_count number :=0;
  vat_commercial number :=0;
  
  Begin
    
    Begin
    
--        select sum(nvl(vat_commercial_imp,0)) into vat_commercial  From form_gdi_details where form_id = p_form_id
        select Nvl(sum(vat_commercial_imp),0) into vat_commercial  From form_gdi_details where form_id = p_form_id  
      and nvl(org_id,1) = 1
        and nvl(IS_FIXED_ASSET,0)=0;
    
   EXCEPTION WHEN NO_DATA_FOUND THEN
            vat_commercial :=0;
   END;
    
  
    
  SELECT count(*) INTO v_row_count FROM IRIS.WF_DATA WHERE amount_code = '200302'  and transaction_id = p_form_id;
  
  IF ( v_row_count = 0 ) THEN
  
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_B,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'200302',vat_commercial,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_B= vat_commercial WHERE amount_code = '200302' and transaction_id = p_form_id;
  END IF;
  
EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_200302');
          ROLLBACK; 
  

  End Update_Amount_code_200302;
  
--  PROCEDURE Update_Amount_code_100104 (p_form_id in Number) As
--   
--   l_row_count number :=0;
--    V_IMP_COL_A number :=0;
--    V_IMP_COL_B number :=0;
--    V_IMP_COL_C number :=0;
--    V_DPI_COL_A number :=0;
--    V_DPI_COL_B number :=0;
--    V_DPI_COL_C number :=0;
--    l_SUM_COL_A number :=0;
--    l_SUM_COL_B number :=0;
--    l_SUM_COL_C number :=0;
--    
--  Begin
--  SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100104' and transaction_id = p_form_id;
--  
--  BEGIN
--      SELECT a.GROSS_VALUE_Fixed,a.TAXABLE_VALUE_Fixed,a.VAT_INVOLVED_Fixed INTO V_IMP_COL_A,V_IMP_COL_B,V_IMP_COL_C  
--      FROM (SELECT fgd.FORM_ID AS TRANSACTION_ID,
--            /*SUM (
--               CASE
--                  WHEN    Imp_Type = 13
--                       OR Imp_Type = 50
--                       OR Imp_Type = 51
--                       OR Imp_Type = 52
--                       OR NVL (fgd.IS_FIXED_ASSET, 0) = 1
--                  --OR Imp_Type = 58
--
--                  THEN
--                     0
--                  ELSE
--                     Imp_Value
--               END)
--               Gross_VALUE,
--            SUM (
--               CASE
--                  WHEN    Imp_Type = 13
--                       OR Imp_Type = 14
--                       OR Rate_ID = 17
--                       OR GD_Type = 19
--                       OR GD_Type = 20
--                       OR Imp_Type = 50
--                       OR Imp_Type = 51
--                       OR Imp_Type = 52
--                       --OR Imp_Type = 58
--                       OR Imp_Type = 60
--                       OR GD_Type = 25
--                       OR NVL (fgd.IS_FIXED_ASSET, 0) = 1
--                  THEN
--                     0
--                  ELSE
--                     Imp_Value
--               END)
--               TAXABLE_VALUE,
--            SUM (
--               CASE
--                  WHEN    Imp_Type = 13
--                       OR Imp_Type = 14
--                       OR Rate_ID = 17
--                       --OR Rate_ID = 13
--                       OR Imp_Type = 50
--                       OR Imp_Type = 51
--                       OR Imp_Type = 52
--                       OR Imp_Type = 58
--                       OR NVL (fgd.IS_FIXED_ASSET, 0) = 1
--                  THEN
--                     0
--                  ELSE
--                       NVL (Imp_TAX, 0)
--                     + NVL (Spec_TAX, 0)
--                     +                                                  --CASE
--                       --WHEN
--                       --df.Tax_Period <= '201310'
--                       --THEN
--                       --   0
--                       --ELSE
--                       CASE
--                          WHEN (Imp_Type = 60 OR Imp_Type = 61) THEN Imp_FED --61 = Non Manufactures allowed by FBR
--                          ELSE 0
--                       END
--               --END
--               END)
--               VAT_INVOLVED,
--            SUM (
--               CASE
--                  WHEN    Imp_Type = 50
--                       OR Imp_Type = 51
--                       OR Imp_Type = 52
--                       OR Imp_Type = 58
--                       OR Imp_Type = 60
--                  THEN
--                     0
--                  ELSE
--                     NVL (Spec_TAX, 0)
--               END)
--               Spec_VAT,*/
--            SUM (
--               CASE
--                  WHEN NVL (fgd.IS_FIXED_ASSET, 0) = 1 THEN Imp_Value
--                  ELSE 0
--               END)
--               Gross_VALUE_Fixed,
--            SUM (
--               CASE
----09052022                  WHEN NVL (fgd.IS_FIXED_ASSET, 0) = 1 THEN Imp_Value
----WHEN NVL (fgd.IS_FIXED_ASSET, 0) = 1  and NVL (fgd.IS_INADMISSIBLE, 0) = 0 THEN Imp_Value
--WHEN NVL(fgd.IS_FIXED_ASSET, 0) = 1 and
--                                NVL(fgd.IS_INADMISSIBLE, 0) = 1 and Nvl(fgd.REASON_NON_CREDIT_INPUT,0)>0 THEN
--                            Imp_Value
--                  ELSE 0
--               END)
--               TAXABLE_VALUE_Fixed,
--            SUM (
--               CASE
----09052022                  WHEN NVL (fgd.IS_FIXED_ASSET, 0) = 1 and NVL (fgd.IS_INADMISSIBLE, 0) = 0
--
----WHEN NVL (fgd.IS_FIXED_ASSET, 0) = 1 and NVL (fgd.IS_INADMISSIBLE, 0) = 0
--WHEN NVL(fgd.IS_FIXED_ASSET, 0) = 1 and
--                                NVL(fgd.IS_INADMISSIBLE, 0) = 1 and Nvl(fgd.REASON_NON_CREDIT_INPUT,0)>0 THEN
--                 -- THEN
--                  --   NVL (IMP_FED, 0) + NVL (IMP_FED_RE, 0) + NVL (IMP_TAX, 0)
--                  NVL (IMP_FED, 0) + NVL (IMP_FED_RE, 0) + NVL (IMP_TAX, 0) + NVL (VAT_COMMERCIAL_IMP, 0)
--                  ELSE
--                     0
--               END)
--               VAT_INVOLVED_Fixed
--               /*,
--            SUM (
--               CASE
--                  WHEN Imp_Type = 58 THEN NVL (Imp_TAX, 0) + NVL (Spec_TAX, 0)
--                  ELSE 0
--               END)
--               TotalSalesTax_Palm,
--            SUM (CASE WHEN Imp_Type = 58 THEN NVL (Imp_TAX, 0) ELSE 0 END)
--               TotalImportTax_Palm,
--            SUM (CASE WHEN Imp_Type = 58 THEN NVL (Imp_FED, 0) ELSE 0 END)
--               TotalImportFED_Palm*/
--       FROM Form_GDI_DETAILS fgd                   
--      WHERE 1 = 1  
--        AND fgd.form_id = p_form_id      
--        AND fgd.CASE_STATUS_CODE = 1 
--      AND (nvl(FGD.IMP_TAX,0) > 0 or NVL(FGD.CLAIM_ORG_ID,0)=1)
--        --AND NVL (fgd.IS_INADMISSIBLE, 0) = 0
--
--   GROUP BY fgd.FORM_ID) a;
--   --where a.transaction_id=p_form_id;
--    EXCEPTION WHEN NO_DATA_FOUND THEN
--            V_IMP_COL_A:=0;
--            V_IMP_COL_B:=0;
--            V_IMP_COL_C:=0;
--  END;
--  
--  BEGIN
--      SELECT b.GROSS_VALUE_Fixed,b.TAXABLE_VALUE_Fixed,b.VAT_INVOLVED_Fixed INTO V_DPI_COL_A,V_DPI_COL_B,V_DPI_COL_C
--      FROM
--      (SELECT pi.form_ID as transaction_id,
--                   /* SUM (
--                       CASE
--                          WHEN pi.Purchased_Type IN (130, 131)
--                          THEN
--                             NVL (pi.Purchase_Value, 0)
--                          ELSE
--                             0
--                       END)
--                       TAXABLE_VALUE_COTTON_GINNERS,
--                    SUM (
--                       CASE
--                          WHEN pi.Purchased_Type IN (130, 131)
--                          THEN
--                             NVL (PI.VAT_Withheld, 0)
--                          ELSE
--                             0
--                       END)
--                       VAT_WITHHELD_COTTON_GINNERS,*/
--                  /*  SUM (
--                       CASE
--                          WHEN    Splr_Type = 2
--                               OR Splr_Type = 3
--                               OR NVL (pi.fixed_asset, 0) = 1
--                          THEN
--                             0
--                          ELSE
--                             CASE
--                                WHEN pi.Purchased_Type = 11
--                                THEN
--                                   0
--                                ELSE
--                                   CASE
--                                      WHEN pi.Doc_Type_ID = 7
--                                      THEN
--                                         0
--                                      ELSE
--                                         CASE
--                                            WHEN     1 = 1 --wf.Tax_Period >= '201307'
--                                                 AND ( --pi.Purchased_Type = 2
--                                                      --OR
--                                                      pi.Purchased_Type = 7 -- OR pi.Purchased_Type = 10
--                                                                           )
--                                                 AND (   pi.SELLER_Province_ID =
--                                                            1
--                                                      OR pi.SELLER_Province_ID =
--                                                            3
--                                                      OR pi.SELLER_Province_ID =
--                                                            4)
--                                            THEN
--                                               0
--                    
--                                            WHEN
--                                                1     = 1
--                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
--                                                      OR pi.Purchased_Type = 10)
--                                                 AND (   pi.SELLER_Province_ID =
--                                                            1
--                                                      OR pi.SELLER_Province_ID =
--                                                            5 --OR pi.Seller_Province_ID = 3
--                                                             --OR pi.Seller_Province_ID = 4
--                                                     )
--                                            THEN
--                                               0
--                                            ---------------------------------------------------------
--
--                                            ELSE
--                                               CASE
--                                                  WHEN pi.Doc_Type_ID = 3
--                                                  THEN
--                                                     NVL (pi.Purchase_Value, 0)
--                                                  ELSE
--                                                     CASE
--                                                        WHEN pi.doc_type_id = 9
--                                                        THEN
--                                                             -1
--                                                           * NVL (
--                                                                pi.Purchase_Value,
--                                                                0)
--                                                        ELSE
--                                                           NVL (
--                                                              pi.Purchase_Value,
--                                                              0)
--                                                     END
--                                               END
--                                         END
--                                   END
--                             END
--                       END)
--                       AS GROSS_VALUE,*/
--                    ------
--
--                    SUM (
--                       CASE
--                          WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7
--                          THEN
--                           --  pi.Purchase_Value
--                           case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
--                          ELSE
--                             0
--                       END)
--                       AS GROSS_VALUE_Fixed,
--                   /* SUM (
--                       CASE
--                          WHEN Splr_Type = 1
--                          THEN
--                             0
--                          ELSE
--                             CASE
--                                WHEN    pi.Doc_Type_id = 7
--                                     OR NVL (pi.fixed_asset, 0) = 1
--                                THEN
--                                   0
--                                ELSE
--                                   CASE
--                                      WHEN     1 = 1
--                                           AND (      -- pi.Purchased_Type = 2
--                                                --OR
--                                                pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
--                                                                     )
--                                           AND (   pi.Seller_Province_ID = 1
--                                                OR pi.Seller_Province_ID = 3
--                                                OR pi.Seller_Province_ID = 4)
--                                      THEN
--                                         0
--                                      ---------------------------------------------------------
--                                      WHEN     1 = 1
--                                           AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
--                                                OR pi.Purchased_Type = 10)
--                                           AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
--                                                                         --OR pi.Seller_Province_ID = 4
--                                               )
--                                      THEN
--                                         0
--                                      ---------------------------------------------------------
--
--                                      ELSE
--                                         CASE
--                                            WHEN pi.Doc_Type_id = 3
--                                            THEN
--                                               NVL (pi.Purchase_Value, 0)
--                                            ELSE
--                                               NVL (pi.Purchase_Value, 0)
--                                         END
--                                   END
--                             END
--                       END)
--                       AS GROSS_VALUE_UnRegistered,
--                    SUM (
--                       CASE
--                          WHEN    Splr_Type = 2
--                               OR Splr_Type = 3
--                               OR NVL (pi.fixed_asset, 0) = 1
--                          THEN
--                             0
--                          ELSE
--                             CASE
--                                WHEN    pi.Rate_ID = 10
--                                     OR pi.Purchased_Type = 4
--                                     OR pi.Purchased_Type = 40
--                                     OR pi.Purchased_Type = 6
--                                     OR pi.Purchased_Type = 11
--                                     OR pi.Purchased_Type = 72 --Excludes the exampt new value from taxable value
--                                     OR pi.Cr_Disallowed > 0
--                                THEN
--                                   0
--                                ELSE
--                                   CASE
--                                      WHEN pi.Doc_Type_id = 7
--                                      THEN
--                                         0
--                                      ELSE
--                                         CASE
--                                            WHEN     1 = 1 
--                                                 AND ( --pi.Purchased_Type = 2
--                                                      --OR
--                                                      pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
--                                                                           )
--                                                 AND (   pi.Seller_Province_ID =
--                                                            1
--                                                      OR pi.Seller_Province_ID =
--                                                            3
--                                                      OR pi.Seller_Province_ID =
--                                                            4)
--                                            THEN
--                                               0
--                                            ---------------------------------------------------------
--                                            WHEN
--                                                1     = 1
--                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
--                                                      OR pi.Purchased_Type = 10)
--                                                 AND (   pi.Seller_Province_ID =
--                                                            1
--                                                      OR pi.Seller_Province_ID =
--                                                            5 --OR pi.Seller_Province_ID = 3
--                                                             --OR pi.Seller_Province_ID = 4
--                                                     )
--                                            THEN
--                                               0
--                                            ---------------------------------------------------------
--
--
--                                            ELSE
--                                               CASE
--                                                  WHEN pi.Doc_Type_id = 3
--                                                  THEN
--                                                     NVL (pi.Purchase_Value, 0)
--                                                  ELSE
--                                                     CASE
--                                                        WHEN pi.doc_type_id = 9
--                                                        THEN
--                                                             -1
--                                                           * NVL (
--                                                                pi.Purchase_Value,
--                                                                0)
--                                                        ELSE
--                                                           CASE
--                                                              WHEN pi.PURCHASED_TYPE IN (72,
--                                                                                         81)
--                                                              THEN
--                                                                 0 --exempted goods
--                                                              ELSE
--                                                                 NVL (
--                                                                    pi.Purchase_Value,
--                                                                    0)
--                                                           END
--                                                     END
--                                               END
--                                         END
--                                   END
--                             END
--                       END)
--                       AS TAXABLE_VALUE_DP,*/
--                    SUM (
--                       CASE
----09052022                          WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7
--
--WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7 and NVL (pi.IS_INADMIS, 0) = 0 and pi.rate_id not in (28,10,123,133)
--and NVL (pi.SPLR_TRUST_STATUS,9) = 1
--
--                          THEN
--                            -- pi.Purchase_Value
--                            case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
--                          ELSE
--                             0
--                       END)
--                       AS TAXABLE_VALUE_Fixed,
--                    /*SUM (
--                       CASE
--                          WHEN Splr_Type = 1 OR NVL (pi.fixed_asset, 0) = 1
--                          THEN
--                             0
--                          ELSE
--                             CASE
--                                WHEN    pi.Rate_ID = 10
--                                     OR pi.Purchased_Type = 4
--                                     OR pi.Purchased_Type = 40
--                                     OR pi.Purchased_Type = 6
--                                     OR pi.Purchased_Type = 11
--                                     OR pi.Cr_Disallowed > 0
--                                THEN
--                                   0
--                                ELSE
--                                   CASE
--                                      WHEN pi.Doc_Type_id = 7
--                                      THEN
--                                         0
--                                      ELSE
--                                         CASE
--                                            WHEN     1 = 1
--                                                 AND ( -- pi.Purchased_Type = 2
--                                                      --OR
--                                                      pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
--                                                                           )
--                                                 AND (   pi.Seller_Province_ID =
--                                                            1
--                                                      OR pi.Seller_Province_ID =
--                                                            3
--                                                      OR pi.Seller_Province_ID =
--                                                            4)
--                                            THEN
--                                               0
--                                            ---------------------------------------------------------
--                                            WHEN
--                                                1     = 1
--                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
--                                                      OR pi.Purchased_Type = 10)
--                                                 AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
--                                                                               --OR pi.Seller_Province_ID = 4
--                                                     )
--                                            THEN
--                                               0
--                                            ---------------------------------------------------------
--
--
--                                            ELSE
--                                               CASE
--                                                  WHEN pi.Doc_Type_id = 3
--                                                  THEN
--                                                     -NVL (pi.Purchase_Value,
--                                                           0)
--                                                  ELSE
--                                                     NVL (pi.Purchase_Value, 0)
--                                               END
--                                         END
--                                   END
--                             END
--                       END)
--                       AS TAXABLE_VALUE_UnRegistered,
--                    SUM (
--                       CASE
--                          WHEN    Splr_Type = 2
--                               OR Splr_Type = 3
--                               OR NVL (pi.fixed_asset, 0) = 1
--                          THEN
--                             0
--                          ELSE
--                             CASE
--                                WHEN    pi.Rate_ID = 10
--                                     OR pi.Rate_ID = 5
--                                     OR pi.Purchased_Type = 4
--                                     OR pi.Purchased_Type = 40
--                                     OR pi.Purchased_Type = 6
--                                     OR pi.Purchased_Type = 11
--                                     OR pi.Cr_Disallowed > 0
--                                THEN
--                                   0
--                                ELSE
--                                   CASE
--                                      WHEN pi.Doc_Type_id = 7
--                                      THEN
--                                         0
--                                      ELSE
--                                         CASE
--                                            WHEN     1 = 1 
--                                                 AND ( --pi.Purchased_Type = 2
--                                                      --OR
--                                                      pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
--                                                                           )
--                                                 AND (   pi.Seller_Province_ID =
--                                                            1
--                                                      OR pi.Seller_Province_ID =
--                                                            3
--                                                      OR pi.Seller_Province_ID =
--                                                            4)
--                                            THEN
--                                               0
--                                            ---------------------------------------------------------
--                                            --Nauman sb commented it...on 20-02-2017 enabled with this new less than '201606' also included 5 for blochistan
--                                            WHEN
--                                                1     = 1
--                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
--                                                      OR pi.Purchased_Type = 10)
--                                                 AND (   pi.Seller_Province_ID =
--                                                            1
--                                                      OR pi.Seller_Province_ID =
--                                                            5 --OR pi.Seller_Province_ID = 3
--                                                             --OR pi.Seller_Province_ID = 4
--                                                     )
--                                            THEN
--                                               0
--                                            ---------------------------------------------------------
--
--                                            ELSE
--                                               CASE
--                                                  WHEN pi.Doc_Type_id = 3
--                                                  THEN
--                                                     -ROUND (
--                                                         NVL (pi.VAT_Amount, 0),
--                                                         0)
--                                                  ELSE
--                                                     CASE
--                                                        WHEN pi.doc_type_id = 9
--                                                        THEN
--                                                             -1
--                                                           * ROUND (
--                                                                NVL (
--                                                                   pi.VAT_Amount,
--                                                                   0))
--                                                        ELSE
--                                                           ROUND (
--                                                              NVL (
--                                                                 pi.VAT_Amount,
--                                                                 0))
--                                                     END
--                                               END
--                                         END
--                                   END
--                             END
--                       END)
--                       AS VAT_INVOLVED_DP,*/
--                    SUM (
--                       CASE
----09052022                          WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7 THEN pi.VAT_Amount
--
----WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7  and NVL (pi.IS_INADMIS, 0) = 0 and pi.rate_id not in (28,10,123,133) THEN pi.VAT_Amount
--  WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7 and NVL (pi.IS_INADMIS, 0) = 0 and pi.rate_id not in (28,10,123,133) and NVL (pi.SPLR_TRUST_STATUS,9) = 1 THEN pi.VAT_Amount                        ELSE 0
--                       END)
--                       AS VAT_INVOLVED_Fixed
--                       /*,
--                    SUM (
--                       CASE
--                          WHEN Splr_Type = 1 OR NVL (pi.fixed_asset, 0) = 1
--                          THEN
--                             0
--                          ELSE
--                             CASE
--                                WHEN    pi.Rate_ID = 10
--                                     OR pi.Rate_ID = 5
--                                     OR pi.Purchased_Type = 4
--                                     OR pi.Purchased_Type = 40
--                                     OR pi.Purchased_Type = 6
--                                     OR pi.Purchased_Type = 11
--                                     OR pi.Cr_Disallowed > 0
--                                THEN
--                                   0
--                                ELSE
--                                   CASE
--                                      WHEN pi.Doc_Type_id = 7
--                                      THEN
--                                         0
--                                      ELSE
--                                         CASE
--                                            WHEN     1 = 1 
--                                                 AND ( --pi.Purchased_Type = 2
--                                                      --OR
--                                                      pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
--                                                                           )
--                                                 AND (   pi.Seller_Province_ID =
--                                                            1
--                                                      OR pi.Seller_Province_ID =
--                                                            3
--                                                      OR pi.Seller_Province_ID =
--                                                            4)
--                                            THEN
--                                               0
--                                            ---------------------------------------------------------
--                                            WHEN     1 = 1 
--                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
--                                                      OR pi.Purchased_Type = 10)
--                                                 AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
--                                                                               --OR pi.Seller_Province_ID = 4
--                                                     )
--                                            THEN
--                                               0
--                                            ---------------------------------------------------------
--
--
--                                            ELSE
--                                               CASE
--                                                  WHEN pi.Doc_Type_id = 3
--                                                  THEN
--                                                     -ROUND (
--                                                         NVL (pi.VAT_Amount, 0),
--                                                         0)
--                                                  ELSE
--                                                     ROUND (
--                                                        NVL (pi.VAT_Amount, 0),
--                                                        0)
--                                               END
--                                         END
--                                   END
--                             END
--                       END)
--                       AS VAT_INVOLVED_UnRegistered,
--                    SUM (
--                       CASE
--                          WHEN Purchased_Type = 55 AND pi.Rate_ID = 90
--                          THEN
--                             CASE
--                                WHEN pi.Doc_Type_id = 7
--                                THEN
--                                   0
--                                ELSE
--                                   CASE
--                                      WHEN     1 = 1
--                                           AND (       --pi.Purchased_Type = 2
--                                                --OR
--                                                pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
--                                                                     )
--                                           AND (   pi.Seller_Province_ID = 1
--                                                OR pi.Seller_Province_ID = 3
--                                                OR pi.Seller_Province_ID = 4)
--                                      THEN
--                                         0
--                                      ---------------------------------------------------------
--                                      WHEN     1 = 1
--                                           AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
--                                                OR pi.Purchased_Type = 10)
--                                           AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
--                                                                         --OR pi.Seller_Province_ID = 4
--                                               )
--                                      THEN
--                                         0
--                                      ---------------------------------------------------------
--
--                                      ELSE
--                                         CASE
--                                            WHEN pi.Doc_Type_id = 3
--                                            THEN
--                                               -NVL (pi.FED_Charged, 0)
--                                            ELSE
--                                               NVL (pi.FED_Charged, 0)
--                                         END
--                                   END
--                             END
--                          ELSE
--                             0
--                       END)
--                       Total_FED_Charged,
--                    SUM (
--                       CASE
--                          WHEN PI.Doc_Type_ID = 3 THEN NVL (PI.VAT_WITHHELD, 0)
--                          ELSE NVL (PI.VAT_WITHHELD, 0)
--                       END)
--                       VAT_WITHHELD_DP
--               ----
--
--               /** WORKFLOW TABLE JOIN HAS BEEN COMMENTED BY WAJAHAT ABBASI because system
--                will be launched in 20210 and calcuation cannot be performed on criteria provided for workflow.**/
--               FROM Form_Purchase_Invoices pi               --,DEV.WORKFLOW wF
--              WHERE  pi.Form_ID = p_form_id
--              AND nvl(pi.vat_amount,0) > 0 
--              AND NVL(PI.ORG_ID,1) = 1
----09052022                AND NVL (PI.IS_INADMIS, 0) = 0 --AND WF.TRANSACTION_ID=:p_form_id
--           --AND (Splr_Trust_Status NOT IN (9, 4, 5))
--              GROUP BY pi.Form_ID) B;
--              --b where b.transaction_id=p_form_id;
--      EXCEPTION WHEN NO_DATA_FOUND THEN
--            V_DPI_COL_A:=0;
--            V_DPI_COL_B:=0;
--            V_DPI_COL_C:=0;
--       WHEN OTHERS THEN
--    IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100104');
--          ROLLBACK; 
--
--  END;
--    
--  l_SUM_COL_A:=NVL(V_IMP_COL_A,0)+NVL(V_DPI_COL_A,0);
--  l_SUM_COL_B:=NVL(V_IMP_COL_B,0)+NVL(V_DPI_COL_B,0);
--  l_SUM_COL_C:=NVL(V_IMP_COL_C,0)+NVL(V_DPI_COL_C,0);
--  
--      
--  IF ( l_row_count = 0 ) THEN
--    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_A,COL_B,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
--    VALUES (p_form_id,'100104',l_SUM_COL_A,l_SUM_COL_B,l_SUM_COL_C,0,0);
--  ELSE
--    UPDATE IRIS.WF_DATA SET COL_A = l_SUM_COL_A,COL_B = l_SUM_COL_B,COL_C = l_SUM_COL_C WHERE amount_code = '100104' and transaction_id = p_form_id;
--  END IF;
--  
--  COMMIT;
--
--  End Update_Amount_code_100104;

PROCEDURE Update_Amount_code_100104 (p_form_id in Number) As
   
   l_row_count number :=0;
    V_IMP_COL_A number :=0;
    V_IMP_COL_B number :=0;
    V_IMP_COL_C number :=0;
    V_DPI_COL_A number :=0;
    V_DPI_COL_B number :=0;
    V_DPI_COL_C number :=0;
    l_SUM_COL_A number :=0;
    l_SUM_COL_B number :=0;
    l_SUM_COL_C number :=0;
    
  Begin
  SELECT count(*) INTO l_row_count FROM IRIS.WF_DATA WHERE amount_code = '100104' and transaction_id = p_form_id;
  
  BEGIN
      SELECT a.GROSS_VALUE_Fixed,a.TAXABLE_VALUE_Fixed,a.VAT_INVOLVED_Fixed INTO V_IMP_COL_A,V_IMP_COL_B,V_IMP_COL_C  
      FROM (SELECT fgd.FORM_ID AS TRANSACTION_ID,
            /*SUM (
               CASE
                  WHEN    Imp_Type = 13
                       OR Imp_Type = 50
                       OR Imp_Type = 51
                       OR Imp_Type = 52
                       OR NVL (fgd.IS_FIXED_ASSET, 0) = 1
                  --OR Imp_Type = 58

                  THEN
                     0
                  ELSE
                     Imp_Value
               END)
               Gross_VALUE,
            SUM (
               CASE
                  WHEN    Imp_Type = 13
                       OR Imp_Type = 14
                       OR Rate_ID = 17
                       OR GD_Type = 19
                       OR GD_Type = 20
                       OR Imp_Type = 50
                       OR Imp_Type = 51
                       OR Imp_Type = 52
                       --OR Imp_Type = 58
                       OR Imp_Type = 60
                       OR GD_Type = 25
                       OR NVL (fgd.IS_FIXED_ASSET, 0) = 1
                  THEN
                     0
                  ELSE
                     Imp_Value
               END)
               TAXABLE_VALUE,
            SUM (
               CASE
                  WHEN    Imp_Type = 13
                       OR Imp_Type = 14
                       OR Rate_ID = 17
                       --OR Rate_ID = 13
                       OR Imp_Type = 50
                       OR Imp_Type = 51
                       OR Imp_Type = 52
                       OR Imp_Type = 58
                       OR NVL (fgd.IS_FIXED_ASSET, 0) = 1
                  THEN
                     0
                  ELSE
                       NVL (Imp_TAX, 0)
                     + NVL (Spec_TAX, 0)
                     +                                                  --CASE
                       --WHEN
                       --df.Tax_Period <= '201310'
                       --THEN
                       --   0
                       --ELSE
                       CASE
                          WHEN (Imp_Type = 60 OR Imp_Type = 61) THEN Imp_FED --61 = Non Manufactures allowed by FBR
                          ELSE 0
                       END
               --END
               END)
               VAT_INVOLVED,
            SUM (
               CASE
                  WHEN    Imp_Type = 50
                       OR Imp_Type = 51
                       OR Imp_Type = 52
                       OR Imp_Type = 58
                       OR Imp_Type = 60
                  THEN
                     0
                  ELSE
                     NVL (Spec_TAX, 0)
               END)
               Spec_VAT,*/
            SUM (
               CASE
                  WHEN NVL (fgd.IS_FIXED_ASSET, 0) = 1 THEN Imp_Value
                  ELSE 0
               END)
               Gross_VALUE_Fixed,
            SUM (
               CASE

WHEN NVL(fgd.IS_FIXED_ASSET, 0) = 1 THEN
                                --and
                                --NVL(fgd.IS_INADMISSIBLE, 0) = 1 and Nvl(fgd.REASON_NON_CREDIT_INPUT,0)>0 THEN
                            Imp_Value
                  ELSE 0
               END)
               TAXABLE_VALUE_Fixed,
            SUM (
               CASE

WHEN NVL(fgd.IS_FIXED_ASSET, 0) = 1 
                                --and
                                --NVL(fgd.IS_INADMISSIBLE, 0) = 1 and Nvl(fgd.REASON_NON_CREDIT_INPUT,0)>0 THEN
                  THEN
                  
                  NVL (IMP_FED, 0) + NVL (IMP_FED_RE, 0) + NVL (IMP_TAX, 0) + NVL (VAT_COMMERCIAL_IMP, 0)
                  ELSE
                     0
               END)
               VAT_INVOLVED_Fixed
               /*,
            SUM (
               CASE
                  WHEN Imp_Type = 58 THEN NVL (Imp_TAX, 0) + NVL (Spec_TAX, 0)
                  ELSE 0
               END)
               TotalSalesTax_Palm,
            SUM (CASE WHEN Imp_Type = 58 THEN NVL (Imp_TAX, 0) ELSE 0 END)
               TotalImportTax_Palm,
            SUM (CASE WHEN Imp_Type = 58 THEN NVL (Imp_FED, 0) ELSE 0 END)
               TotalImportFED_Palm*/
       FROM Form_GDI_DETAILS fgd                   
      WHERE 1 = 1  
        AND fgd.form_id = p_form_id      
        AND fgd.CASE_STATUS_CODE = 1 
      AND (nvl(FGD.IMP_TAX,0) > 0 or NVL(FGD.CLAIM_ORG_ID,0)=1)
        --AND NVL (fgd.IS_INADMISSIBLE, 0) = 0

   GROUP BY fgd.FORM_ID) a;
   --where a.transaction_id=p_form_id;
    EXCEPTION WHEN NO_DATA_FOUND THEN
            V_IMP_COL_A:=0;
            V_IMP_COL_B:=0;
            V_IMP_COL_C:=0;
  END;
  
  BEGIN
      SELECT b.GROSS_VALUE_Fixed,b.TAXABLE_VALUE_Fixed,b.VAT_INVOLVED_Fixed INTO V_DPI_COL_A,V_DPI_COL_B,V_DPI_COL_C
      FROM
      (SELECT pi.form_ID as transaction_id,
                   /* SUM (
                       CASE
                          WHEN pi.Purchased_Type IN (130, 131)
                          THEN
                             NVL (pi.Purchase_Value, 0)
                          ELSE
                             0
                       END)
                       TAXABLE_VALUE_COTTON_GINNERS,
                    SUM (
                       CASE
                          WHEN pi.Purchased_Type IN (130, 131)
                          THEN
                             NVL (PI.VAT_Withheld, 0)
                          ELSE
                             0
                       END)
                       VAT_WITHHELD_COTTON_GINNERS,*/
                  /*  SUM (
                       CASE
                          WHEN    Splr_Type = 2
                               OR Splr_Type = 3
                               OR NVL (pi.fixed_asset, 0) = 1
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN pi.Purchased_Type = 11
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN pi.Doc_Type_ID = 7
                                      THEN
                                         0
                                      ELSE
                                         CASE
                                            WHEN     1 = 1 --wf.Tax_Period >= '201307'
                                                 AND ( --pi.Purchased_Type = 2
                                                      --OR
                                                      pi.Purchased_Type = 7 -- OR pi.Purchased_Type = 10
                                                                           )
                                                 AND (   pi.SELLER_Province_ID =
                                                            1
                                                      OR pi.SELLER_Province_ID =
                                                            3
                                                      OR pi.SELLER_Province_ID =
                                                            4)
                                            THEN
                                               0
                    
                                            WHEN
                                                1     = 1
                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                      OR pi.Purchased_Type = 10)
                                                 AND (   pi.SELLER_Province_ID =
                                                            1
                                                      OR pi.SELLER_Province_ID =
                                                            5 --OR pi.Seller_Province_ID = 3
                                                             --OR pi.Seller_Province_ID = 4
                                                     )
                                            THEN
                                               0
                                            ---------------------------------------------------------

                                            ELSE
                                               CASE
                                                  WHEN pi.Doc_Type_ID = 3
                                                  THEN
                                                     NVL (pi.Purchase_Value, 0)
                                                  ELSE
                                                     CASE
                                                        WHEN pi.doc_type_id = 9
                                                        THEN
                                                             -1
                                                           * NVL (
                                                                pi.Purchase_Value,
                                                                0)
                                                        ELSE
                                                           NVL (
                                                              pi.Purchase_Value,
                                                              0)
                                                     END
                                               END
                                         END
                                   END
                             END
                       END)
                       AS GROSS_VALUE,*/
                    ------

                    SUM (
                       CASE
                          WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7
                          THEN
                           --  pi.Purchase_Value
                           case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                          ELSE
                             0
                       END)
                       AS GROSS_VALUE_Fixed,
                   /* SUM (
                       CASE
                          WHEN Splr_Type = 1
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN    pi.Doc_Type_id = 7
                                     OR NVL (pi.fixed_asset, 0) = 1
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN     1 = 1
                                           AND (      -- pi.Purchased_Type = 2
                                                --OR
                                                pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
                                                                     )
                                           AND (   pi.Seller_Province_ID = 1
                                                OR pi.Seller_Province_ID = 3
                                                OR pi.Seller_Province_ID = 4)
                                      THEN
                                         0
                                      ---------------------------------------------------------
                                      WHEN     1 = 1
                                           AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                OR pi.Purchased_Type = 10)
                                           AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
                                                                         --OR pi.Seller_Province_ID = 4
                                               )
                                      THEN
                                         0
                                      ---------------------------------------------------------

                                      ELSE
                                         CASE
                                            WHEN pi.Doc_Type_id = 3
                                            THEN
                                               NVL (pi.Purchase_Value, 0)
                                            ELSE
                                               NVL (pi.Purchase_Value, 0)
                                         END
                                   END
                             END
                       END)
                       AS GROSS_VALUE_UnRegistered,
                    SUM (
                       CASE
                          WHEN    Splr_Type = 2
                               OR Splr_Type = 3
                               OR NVL (pi.fixed_asset, 0) = 1
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN    pi.Rate_ID = 10
                                     OR pi.Purchased_Type = 4
                                     OR pi.Purchased_Type = 40
                                     OR pi.Purchased_Type = 6
                                     OR pi.Purchased_Type = 11
                                     OR pi.Purchased_Type = 72 --Excludes the exampt new value from taxable value
                                     OR pi.Cr_Disallowed > 0
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN pi.Doc_Type_id = 7
                                      THEN
                                         0
                                      ELSE
                                         CASE
                                            WHEN     1 = 1 
                                                 AND ( --pi.Purchased_Type = 2
                                                      --OR
                                                      pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
                                                                           )
                                                 AND (   pi.Seller_Province_ID =
                                                            1
                                                      OR pi.Seller_Province_ID =
                                                            3
                                                      OR pi.Seller_Province_ID =
                                                            4)
                                            THEN
                                               0
                                            ---------------------------------------------------------
                                            WHEN
                                                1     = 1
                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                      OR pi.Purchased_Type = 10)
                                                 AND (   pi.Seller_Province_ID =
                                                            1
                                                      OR pi.Seller_Province_ID =
                                                            5 --OR pi.Seller_Province_ID = 3
                                                             --OR pi.Seller_Province_ID = 4
                                                     )
                                            THEN
                                               0
                                            ---------------------------------------------------------


                                            ELSE
                                               CASE
                                                  WHEN pi.Doc_Type_id = 3
                                                  THEN
                                                     NVL (pi.Purchase_Value, 0)
                                                  ELSE
                                                     CASE
                                                        WHEN pi.doc_type_id = 9
                                                        THEN
                                                             -1
                                                           * NVL (
                                                                pi.Purchase_Value,
                                                                0)
                                                        ELSE
                                                           CASE
                                                              WHEN pi.PURCHASED_TYPE IN (72,
                                                                                         81)
                                                              THEN
                                                                 0 --exempted goods
                                                              ELSE
                                                                 NVL (
                                                                    pi.Purchase_Value,
                                                                    0)
                                                           END
                                                     END
                                               END
                                         END
                                   END
                             END
                       END)
                       AS TAXABLE_VALUE_DP,*/
                    SUM (
                       CASE
--09052022                          WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7

WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7 and NVL (pi.IS_INADMIS, 0) = 0 and pi.rate_id not in (28,10,123,133)
and NVL (pi.SPLR_TRUST_STATUS,9) = 1

                          THEN
                            -- pi.Purchase_Value
                            case when pi.PURCHASED_TYPE in (12,23) then NVL(pi.RETAIL_PRICE,0) else NVL (pi.Purchase_Value, 0) end
                          ELSE
                             0
                       END)
                       AS TAXABLE_VALUE_Fixed,
                    /*SUM (
                       CASE
                          WHEN Splr_Type = 1 OR NVL (pi.fixed_asset, 0) = 1
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN    pi.Rate_ID = 10
                                     OR pi.Purchased_Type = 4
                                     OR pi.Purchased_Type = 40
                                     OR pi.Purchased_Type = 6
                                     OR pi.Purchased_Type = 11
                                     OR pi.Cr_Disallowed > 0
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN pi.Doc_Type_id = 7
                                      THEN
                                         0
                                      ELSE
                                         CASE
                                            WHEN     1 = 1
                                                 AND ( -- pi.Purchased_Type = 2
                                                      --OR
                                                      pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
                                                                           )
                                                 AND (   pi.Seller_Province_ID =
                                                            1
                                                      OR pi.Seller_Province_ID =
                                                            3
                                                      OR pi.Seller_Province_ID =
                                                            4)
                                            THEN
                                               0
                                            ---------------------------------------------------------
                                            WHEN
                                                1     = 1
                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                      OR pi.Purchased_Type = 10)
                                                 AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
                                                                               --OR pi.Seller_Province_ID = 4
                                                     )
                                            THEN
                                               0
                                            ---------------------------------------------------------


                                            ELSE
                                               CASE
                                                  WHEN pi.Doc_Type_id = 3
                                                  THEN
                                                     -NVL (pi.Purchase_Value,
                                                           0)
                                                  ELSE
                                                     NVL (pi.Purchase_Value, 0)
                                               END
                                         END
                                   END
                             END
                       END)
                       AS TAXABLE_VALUE_UnRegistered,
                    SUM (
                       CASE
                          WHEN    Splr_Type = 2
                               OR Splr_Type = 3
                               OR NVL (pi.fixed_asset, 0) = 1
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN    pi.Rate_ID = 10
                                     OR pi.Rate_ID = 5
                                     OR pi.Purchased_Type = 4
                                     OR pi.Purchased_Type = 40
                                     OR pi.Purchased_Type = 6
                                     OR pi.Purchased_Type = 11
                                     OR pi.Cr_Disallowed > 0
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN pi.Doc_Type_id = 7
                                      THEN
                                         0
                                      ELSE
                                         CASE
                                            WHEN     1 = 1 
                                                 AND ( --pi.Purchased_Type = 2
                                                      --OR
                                                      pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
                                                                           )
                                                 AND (   pi.Seller_Province_ID =
                                                            1
                                                      OR pi.Seller_Province_ID =
                                                            3
                                                      OR pi.Seller_Province_ID =
                                                            4)
                                            THEN
                                               0
                                            ---------------------------------------------------------
                                            --Nauman sb commented it...on 20-02-2017 enabled with this new less than '201606' also included 5 for blochistan
                                            WHEN
                                                1     = 1
                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                      OR pi.Purchased_Type = 10)
                                                 AND (   pi.Seller_Province_ID =
                                                            1
                                                      OR pi.Seller_Province_ID =
                                                            5 --OR pi.Seller_Province_ID = 3
                                                             --OR pi.Seller_Province_ID = 4
                                                     )
                                            THEN
                                               0
                                            ---------------------------------------------------------

                                            ELSE
                                               CASE
                                                  WHEN pi.Doc_Type_id = 3
                                                  THEN
                                                     -ROUND (
                                                         NVL (pi.VAT_Amount, 0),
                                                         0)
                                                  ELSE
                                                     CASE
                                                        WHEN pi.doc_type_id = 9
                                                        THEN
                                                             -1
                                                           * ROUND (
                                                                NVL (
                                                                   pi.VAT_Amount,
                                                                   0))
                                                        ELSE
                                                           ROUND (
                                                              NVL (
                                                                 pi.VAT_Amount,
                                                                 0))
                                                     END
                                               END
                                         END
                                   END
                             END
                       END)
                       AS VAT_INVOLVED_DP,*/
                    SUM (
                       CASE
--09052022                          WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7 THEN pi.VAT_Amount

--WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7  and NVL (pi.IS_INADMIS, 0) = 0 and pi.rate_id not in (28,10,123,133) THEN pi.VAT_Amount
  WHEN NVL (pi.fixed_asset, 0) = 1 and pi.doc_type_id<> 7 and NVL (pi.IS_INADMIS, 0) = 0 and pi.rate_id not in (28,10,123,133) and NVL (pi.SPLR_TRUST_STATUS,9) = 1 THEN pi.VAT_Amount                        ELSE 0
                       END)
                       AS VAT_INVOLVED_Fixed
                       /*,
                    SUM (
                       CASE
                          WHEN Splr_Type = 1 OR NVL (pi.fixed_asset, 0) = 1
                          THEN
                             0
                          ELSE
                             CASE
                                WHEN    pi.Rate_ID = 10
                                     OR pi.Rate_ID = 5
                                     OR pi.Purchased_Type = 4
                                     OR pi.Purchased_Type = 40
                                     OR pi.Purchased_Type = 6
                                     OR pi.Purchased_Type = 11
                                     OR pi.Cr_Disallowed > 0
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN pi.Doc_Type_id = 7
                                      THEN
                                         0
                                      ELSE
                                         CASE
                                            WHEN     1 = 1 
                                                 AND ( --pi.Purchased_Type = 2
                                                      --OR
                                                      pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
                                                                           )
                                                 AND (   pi.Seller_Province_ID =
                                                            1
                                                      OR pi.Seller_Province_ID =
                                                            3
                                                      OR pi.Seller_Province_ID =
                                                            4)
                                            THEN
                                               0
                                            ---------------------------------------------------------
                                            WHEN     1 = 1 
                                                 AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                      OR pi.Purchased_Type = 10)
                                                 AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
                                                                               --OR pi.Seller_Province_ID = 4
                                                     )
                                            THEN
                                               0
                                            ---------------------------------------------------------


                                            ELSE
                                               CASE
                                                  WHEN pi.Doc_Type_id = 3
                                                  THEN
                                                     -ROUND (
                                                         NVL (pi.VAT_Amount, 0),
                                                         0)
                                                  ELSE
                                                     ROUND (
                                                        NVL (pi.VAT_Amount, 0),
                                                        0)
                                               END
                                         END
                                   END
                             END
                       END)
                       AS VAT_INVOLVED_UnRegistered,
                    SUM (
                       CASE
                          WHEN Purchased_Type = 55 AND pi.Rate_ID = 90
                          THEN
                             CASE
                                WHEN pi.Doc_Type_id = 7
                                THEN
                                   0
                                ELSE
                                   CASE
                                      WHEN     1 = 1
                                           AND (       --pi.Purchased_Type = 2
                                                --OR
                                                pi.Purchased_Type = 7 --OR pi.Purchased_Type = 10
                                                                     )
                                           AND (   pi.Seller_Province_ID = 1
                                                OR pi.Seller_Province_ID = 3
                                                OR pi.Seller_Province_ID = 4)
                                      THEN
                                         0
                                      ---------------------------------------------------------
                                      WHEN     1 = 1
                                           AND (   pi.Purchased_Type = 2 -- OR pi.Purchased_Type = 7
                                                OR pi.Purchased_Type = 10)
                                           AND (pi.Seller_Province_ID = 1 --OR pi.Seller_Province_ID = 3
                                                                         --OR pi.Seller_Province_ID = 4
                                               )
                                      THEN
                                         0
                                      ---------------------------------------------------------

                                      ELSE
                                         CASE
                                            WHEN pi.Doc_Type_id = 3
                                            THEN
                                               -NVL (pi.FED_Charged, 0)
                                            ELSE
                                               NVL (pi.FED_Charged, 0)
                                         END
                                   END
                             END
                          ELSE
                             0
                       END)
                       Total_FED_Charged,
                    SUM (
                       CASE
                          WHEN PI.Doc_Type_ID = 3 THEN NVL (PI.VAT_WITHHELD, 0)
                          ELSE NVL (PI.VAT_WITHHELD, 0)
                       END)
                       VAT_WITHHELD_DP
               ----

               /** WORKFLOW TABLE JOIN HAS BEEN COMMENTED BY WAJAHAT ABBASI because system
                will be launched in 20210 and calcuation cannot be performed on criteria provided for workflow.**/
               FROM Form_Purchase_Invoices pi               --,DEV.WORKFLOW wF
              WHERE  pi.Form_ID = p_form_id
              AND nvl(pi.vat_amount,0) > 0 
              AND NVL(PI.ORG_ID,1) = 1
--09052022                AND NVL (PI.IS_INADMIS, 0) = 0 --AND WF.TRANSACTION_ID=:p_form_id
           --AND (Splr_Trust_Status NOT IN (9, 4, 5))
              GROUP BY pi.Form_ID) B;
              --b where b.transaction_id=p_form_id;
      EXCEPTION WHEN NO_DATA_FOUND THEN
            V_DPI_COL_A:=0;
            V_DPI_COL_B:=0;
            V_DPI_COL_C:=0;
       WHEN OTHERS THEN
    IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100104');
          ROLLBACK; 

  END;
    
  l_SUM_COL_A:=NVL(V_IMP_COL_A,0)+NVL(V_DPI_COL_A,0);
  l_SUM_COL_B:=NVL(V_IMP_COL_B,0)+NVL(V_DPI_COL_B,0);
  l_SUM_COL_C:=NVL(V_IMP_COL_C,0)+NVL(V_DPI_COL_C,0);
  
      
  IF ( l_row_count = 0 ) THEN
    INSERT INTO IRIS.WF_DATA (TRANSACTION_ID,AMOUNT_CODE,COL_A,COL_B,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
    VALUES (p_form_id,'100104',l_SUM_COL_A,l_SUM_COL_B,l_SUM_COL_C,0,0);
  ELSE
    UPDATE IRIS.WF_DATA SET COL_A = l_SUM_COL_A,COL_B = l_SUM_COL_B,COL_C = l_SUM_COL_C WHERE amount_code = '100104' and transaction_id = p_form_id;
  END IF;
  
  COMMIT;

  End Update_Amount_code_100104;
  
  ---UPDATE PROCEDURE IN ST_RTN_CALCULATION
 /* PROCEDURE Update_Amount_code_100501 (p_form_id in number)
  IS
  col1 number := 0;
  col2 number := 0;
  col3 number := 0;
  col1_count number := 0;
  col2_count number := 0;
  col3_count number := 0;
  
  BEGIN
  
  select count(*) into col1_count from IRIS.wf_data where amount_code = '100502' and transaction_id = p_form_id;  
  if col1_count <> 0 then
  select  col_a into col1 from IRIS.wf_data where amount_code = '100502' and transaction_id = p_form_id;  
  else --if col1_count <> 0 then
  col1 := 0;
  end if; --if col1_count <> 0 then
 
 select count(*) into col2_count from IRIS.wf_data where amount_code = '100503' and transaction_id = p_form_id;  
 if col2_count <> 0 then
  select  col_a into col2 from IRIS.wf_data where amount_code = '100503' and transaction_id = p_form_id;  
  else --if col2_count <> 0 then
  col2 := 0;
  end if; --if col2_count <> 0 then
  
  select count(*) into col3_count from IRIS.wf_data where amount_code = '100501' and transaction_id = p_form_id;
  if col3_count <> 0 then 
  select col_a into col3 from IRIS.wf_data where amount_code = '100501' and transaction_id = p_form_id;
  else -- if col3_count <> 0 then 
  col3 := 0;  
  end if;
  
  col3 := col3 - (col1 + col2);
  
  update IRIS.wf_data set col_a = col3 where amount_code =  '100501' and transaction_id = p_form_id;
  
  END Update_Amount_code_100501;
  */
  
procedure credit_disallowed_input (p_form_id in number,p_amount out number)
IS
begin

 merge into form_purchase_invoices i
  using 
  (
/*    Select * From 
    (

            with Reg_STRN 
                as ( select Registration_No, STRN ,substr(NTN,1,7) NTN
                      From IRIS.REGISTRATION 
                        where Registration_No in 
                                    ( Select seller_regno from form_purchase_invoices 
                                        where form_id=p_form_id 
                                      group by seller_regno ) 
                    ),
            Reg_STRN_ATL 
                as ( Select A.Registration_No, A.STRN, Case when b.isactivetaxpayer=1 Then 1 Else 9 End Trust_Status
                            From Reg_STRN A Join  efbr.reg_trust_level@ods b  on a.ntn=b.ntn and b.isactive=1)
  */      
--        select  FORM_PI_ID,form_id,(Case when R.isactivetaxpayer=1 Then 1 Else 9 End) splr_Trust_level, 
--                Case when (Case when R.isactivetaxpayer=1 Then 1 Else 9 End)=9 Then f.vat_amount End Cr_Disallowed
--        from form_purchase_invoices f 
--        --join Reg_STRN_ATL r on f.seller_regno = r.registration_no and nvl(f.splr_trust_status,0) <> r.Trust_Status
--        join reg_Trust_level r on f.seller_regno = r.registration_no and r.isactive=1 and nvl(f.splr_trust_status,0) <> (Case when R.isactivetaxpayer=1 Then 1 Else 9 End)
--        Where f.form_id=p_form_id
--        AND (nvl(f.org_id,0) = 1
        select FORM_PI_ID,form_id,
        (Case when (R.isactivetaxpayer=1 AND NVL(R.isblacklist,0)=0 AND NVL(isblocked,0)=0 AND NVL(R.issuspended,0)=0) Then 1 Else 9 End) splr_Trust_level,
        Case when (Case when R.isactivetaxpayer=1 Then 1 Else 9 End)=9 Then f.vat_amount End Cr_Disallowed
        From form_purchase_invoices f
        join reg_Trust_level r on f.seller_regno = r.registration_no and r.isactive=1 and nvl(f.splr_trust_status,0) <> (Case when (R.isactivetaxpayer=1 AND NVL(R.isblacklist,0)=0 AND NVL(isblocked,0)=0 AND NVL(R.issuspended,0)=0) Then 1 Else 9 End)
        Where f.form_id=p_form_id
        AND (nvl(f.org_id,0) = 1  AND F.FORM_SI_ID<>444444444444444487
         or (nvl(f.vat_amount,0) > 0 and nvl(f.org_id,0) <>1))
  --      )
        
   ) b 
    
    on (i.FORM_PI_ID=b.FORM_PI_ID and i.form_id = b.form_id)
    
    when matched then 
    update set i.cr_disallowed = b.Cr_Disallowed,i.splr_trust_status =  b.splr_Trust_level;
     
  select sum(cr_disallowed) into p_amount
  from form_purchase_invoices  
  Where form_id = p_form_id;
  
EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.credit_disallowed_input');
          ROLLBACK; 
    

end credit_disallowed_input;

---UPDATE PROCEDURE IN ST_RTN_CALCULATION
    PROCEDURE Update_Amount_code_100501 (p_form_id in number)
  IS
  col1 number := 0;
  col2 number := 0;
  col3 number := 0;
  col1_count number := 0;
  col2_count number := 0;
  col3_count number := 0;
  
  BEGIN
  
  select count(*) into col1_count from IRIS.wf_data where amount_code = '100502' and transaction_id = p_form_id;  
  if col1_count <> 0 then
  select  nvl(col_a,0) into col1 from IRIS.wf_data where amount_code = '100502' and transaction_id = p_form_id;  
  else --if col1_count <> 0 then
  col1 := 0;
  end if; --if col1_count <> 0 then
 
 select count(*) into col2_count from IRIS.wf_data where amount_code = '100503' and transaction_id = p_form_id;  
 if col2_count <> 0 then
  select nvl(col_a,0) into col2 from IRIS.wf_data where amount_code = '100503' and transaction_id = p_form_id;  
  else --if col2_count <> 0 then
  col2 := 0;
  end if; --if col2_count <> 0 then
  
  select count(*) into col3_count from IRIS.wf_data where amount_code = '100501' and transaction_id = p_form_id;
  if col3_count <> 0 then 
  select nvl(col_a,0) into col3 from IRIS.wf_data where amount_code = '100501' and transaction_id = p_form_id;
  else -- if col3_count <> 0 then 
  col3 := 0;  
  end if;
  
  col3 := nvl(col3 - (col1 + col2),0);
  
  update IRIS.wf_data set col_a = col3 where amount_code =  '100501' and transaction_id = p_form_id;

EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_code_100501');
          ROLLBACK;
  
  END Update_Amount_code_100501;

procedure Form_7ABC_Calculation (p_Form_ID number) IS
vRegNo Varchar2(13);
begin

    Select Registration_no  Into vRegNo
    From IRIS.WORKFLOW Where Transaction_id=p_Form_ID;

Delete from form_7abc Where Form_id=p_Form_ID and org_id = 1;

merge into form_7abc a
using  (select p_Form_ID Form_id,
                DD.DDOC_ID,
                case    when DD.DOC_STAGE_CODE = 4 then '100111' 
                        when DD.DOC_STAGE_CODE = 5 then '100113' 
                        when DD.DOC_STAGE_CODE = 6 then '100112' 
                end amount_code,
 --               round(DD.VAT_AMOUNT) VAT_AMOUNT
 
            case when doc_type_id=7 then round(DD.vat_withheld) else round(dd.VAT_AMOUNT) end VAT_AMOUNT,
            DD.ORG_ID
            from domestic_documents dd
            --where DD.DOC_TYPE_ID in (7,10,4,9)
            where NVL(DD.ORG_ID,0) = 1
            and DD.DOC_TYPE_ID in (1,7, 10, 4, 9)
            and Dd.DOC_STAGE_CODE in (4,5,6)
            and (dd.seller_reg_no=vRegNo or dd.buyer_Reg_no=vRegNo)
--            and (case when DD.DOC_TYPE_ID in (7,10) and DD.FORM_SI_ID is not null and DD.FORM_ID_SALE is not null then DD.SELLER_REG_NO 
--                      when DD.DOC_TYPE_ID in (4,9) and DD.FORM_PI_ID is not null and DD.FORM_ID_PURCHASE is not null then DD.BUYER_REG_NO 
--                  end
--                )=vRegNo
            --NEW CODE
          and (
          case when DD.DOC_TYPE_ID in (10) and DD.TAX_TYPE_ID = 3 and DD.FORM_SI_ID is not null and DD.FORM_ID_SALE is not null then DD.SELLER_REG_NO 
          when DD.DOC_TYPE_ID in (10) and DD.TAX_TYPE_ID = 1 and DD.FORM_PI_ID is not null and DD.FORM_ID_purchase is not null then DD.BUYER_REG_NO 
          when DD.DOC_TYPE_ID in (7) and DD.TAX_TYPE_ID in ( 3,1) and DD.FORM_SI_ID is not null and DD.FORM_ID_SALE is not null then DD.SELLER_REG_NO
          when DD.DOC_TYPE_ID in (4,9) and DD.FORM_PI_ID is not null and DD.FORM_ID_PURCHASE is not null then DD.BUYER_REG_NO
          when DD.transaction_type_id=131 and DD.DOC_TYPE_ID in (1) and NVL(DD.vat_withheld,0)=0 and  DD.FORM_SI_ID is null and DD.FORM_ID_SALE is null and DD.TAX_TYPE_ID = 1 and DD.FORM_PI_ID is not null and DD.FORM_ID_purchase is not null then DD.BUYER_REG_NO        
         end) = vRegNo
            --and (case when DD.DOC_TYPE_ID in (7,10) then DD.SELLER_REG_NO when DD.DOC_TYPE_ID in (4,9) then DD.BUYER_REG_NO end) = p_Registration_No
            
            ) b
on (a.form_id = b.form_id and a.org_id=b.org_id and a.amount_code = b.amount_code)
    when not matched then
      insert
        (a.FORM_ID, a.DDOC_ID, a.AMOUNT_CODE, a.ST_AMOUNT,a.org_id)
      values
        (b.form_id, b.DDOC_ID, b.amount_code, b.VAT_AMOUNT,b.org_id);


Merge into IRIS.WF_DATA a
Using (
        Select Amount_Code, Sum(ST_AMOUNT) VAT_AMOUNT
        From form_7abc 
        Where Form_id=p_Form_ID
         and nvl(org_id,0) = 1
        group by Amount_Code ) B
on (A.Transaction_id=p_Form_ID and a.Amount_Code=b.Amount_Code)
when matched then 
update set a.col_c = b.vat_amount
when not matched then insert (TRANSACTION_ID,AMOUNT_CODE,COL_C,SOURCE_REGISTRATION_NO_A,SOURCE_REGISTRATION_NO_B)
values (p_Form_ID,b.Amount_Code, b.VAT_AMOUNT, '0','0');

commit;


EXCEPTION
    WHEN OTHERS THEN
    ROLLBACK;
    IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Form_7ABC_Calculation');
               
end Form_7ABC_Calculation;
 
  -------------------------------------------------------
  
 /* PROCEDURE POS_INOVICE_FEE_COUNT (p_form_id in Number) As
 
  V_INV NUMBER;
  V_REG_NO VARCHAR2(25);
  V_PERIOD_START_DATE DATE;
  V_PERIOD_END_DATE DATE;
  v_count_c  nUMBER;
  v_col_c NUMBER;
  v_tax_period NUMBER;
  Begin
  
  SELECT REGISTRATION_NO, PERIOD_START_DATE, PERIOD_END_DATE, TAX_PERIOD INTO V_REG_NO,  V_PERIOD_START_DATE, V_PERIOD_END_DATE, v_tax_period
  FROM IRIS.WORKFLOW 
  WHERE transaction_id = p_form_id;
  
  IF V_PERIOD_START_DATE>='01-MAR-22' THEN
      
      IF V_PERIOD_START_DATE<='01-MAR-22' THEN
         
          BEGIN
                  select  count(*), sum(a.col_c)   into v_count_c  , v_col_c
                  from IRIS.workflow w 
                  join IRIS.attributes_data  d on w.transaction_id = d.transaction_id  and d.attrib_id=18 and  d.VALUE = 181
                  join IRIS.wf_data  a   on w.transaction_id = a.transaction_id and a.amount_code='200423'
                  where w.task_code = '102503' 
                    and w.tax_period=v_tax_period
                    and w.registration_no = V_REG_NO
                    and w.case_stage_code = 2
                    ;
              
             --  IRIS_TST.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', v_count_c-'||v_count_c||', v_col_c-'||v_col_c,'SYSTEM','ST_RTN_CALCULATION.POS_INOVICE_FEE_COUNT');
               
          EXCEPTION WHEN OTHERS THEN
                v_count_c:=0;
                v_col_c:=0; 
          END;
      
      END IF;
      
      
      IF  NVL(v_count_c,0)=0 THEN 
          SELECT SUM(INVOICES) INTO V_INV 
          FROM IMSDB.POS_INVOICE_COUNT@ods
          WHERE REGISTRATION_NO =V_REG_NO 
          AND TAX_PERIOD<=202203;
          
      ELSE
      
      SELECT SUM(INVOICES)+NVL(v_col_c,0) INTO V_INV FROM IMSDB.POS_INVOICE_COUNT@ods
      WHERE REGISTRATION_NO =V_REG_NO AND TO_DATE(TAX_PERIOD,'YYYYMM') BETWEEN V_PERIOD_START_DATE AND V_PERIOD_END_DATE;
      
      END IF;
      
      
      MERGE INTO IRIS.WF_DATA A
      USING ( SELECT V_INV COL_C, p_form_id TRANSACTION_ID, '100402' AMOUNT_CODE FROM DUAL) B
      ON (A.TRANSACTION_ID=B.TRANSACTION_ID AND A.AMOUNT_CODE=B.AMOUNT_CODE )
      WHEN MATCHED THEN UPDATE SET A.COL_C=B.COL_C
      WHEN NOT MATCHED THEN INSERT  (A.TRANSACTION_ID,A.AMOUNT_CODE,A.COL_C,A.SOURCE_REGISTRATION_NO_A,A.SOURCE_REGISTRATION_NO_B)
        VALUES (B.TRANSACTION_ID,B.AMOUNT_CODE,B.COL_C,0,0);
      
     Commit;
     
 END IF;
 
 EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.POS_INOVICE_FEE_COUNT');
          ROLLBACK;     
  End POS_INOVICE_FEE_COUNT;*/
   PROCEDURE POS_INOVICE_FEE_COUNT (p_form_id in Number) As
 
  V_INV NUMBER;
  V_REG_NO VARCHAR2(25);
  V_PERIOD_START_DATE DATE;
  V_PERIOD_END_DATE DATE;
  v_count_c  nUMBER;
  v_col_c NUMBER;
  v_tax_period NUMBER;
  Begin
  
  SELECT REGISTRATION_NO, PERIOD_START_DATE, PERIOD_END_DATE, TAX_PERIOD INTO V_REG_NO,  V_PERIOD_START_DATE, V_PERIOD_END_DATE, v_tax_period
  FROM IRIS.WORKFLOW 
  WHERE transaction_id = p_form_id;
  
  IF V_PERIOD_START_DATE>='01-MAR-22' THEN
      
      IF V_PERIOD_START_DATE<='01-MAR-22' THEN
         
          BEGIN
                  select  count(*), sum(a.col_c)   into v_count_c  , v_col_c
                  from IRIS.workflow w 
                  join IRIS.attributes_data  d on w.transaction_id = d.transaction_id  and d.attrib_id=18 and  d.VALUE = 181
                  join IRIS.wf_data  a   on w.transaction_id = a.transaction_id and a.amount_code='200423'
                  where w.task_code = '102503' 
                    and w.tax_period=v_tax_period
                    and w.registration_no = V_REG_NO
                    and w.case_stage_code = 2
                    ;
              
             --  IRIS_TST.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', v_count_c-'||v_count_c||', v_col_c-'||v_col_c,'SYSTEM','ST_RTN_CALCULATION.POS_INOVICE_FEE_COUNT');
               
          EXCEPTION WHEN OTHERS THEN
                v_count_c:=0;
                v_col_c:=0; 
          END;
          
          
      
      IF  NVL(v_count_c,0)=0 THEN 
          --SELECT SUM(INVOICES) INTO V_INV 
          SELECT SUM(INVOICES) INTO v_col_c
          FROM IMSDB.POS_INVOICE_COUNT@ods
          WHERE REGISTRATION_NO =V_REG_NO 
          AND TAX_PERIOD<=202202;
          
      end if;
      
      END IF;
      
      
      SELECT SUM(INVOICES)+NVL(v_col_c,0) INTO V_INV FROM IMSDB.POS_INVOICE_COUNT@ods
      WHERE REGISTRATION_NO =V_REG_NO AND TO_DATE(TAX_PERIOD,'YYYYMM') BETWEEN V_PERIOD_START_DATE AND V_PERIOD_END_DATE;
      
      
      
      
      MERGE INTO IRIS.WF_DATA A
      USING ( SELECT V_INV COL_C, p_form_id TRANSACTION_ID, '100402' AMOUNT_CODE FROM DUAL) B
      ON (A.TRANSACTION_ID=B.TRANSACTION_ID AND A.AMOUNT_CODE=B.AMOUNT_CODE )
      WHEN MATCHED THEN UPDATE SET A.COL_C=B.COL_C
      WHEN NOT MATCHED THEN INSERT  (A.TRANSACTION_ID,A.AMOUNT_CODE,A.COL_C,A.SOURCE_REGISTRATION_NO_A,A.SOURCE_REGISTRATION_NO_B)
        VALUES (B.TRANSACTION_ID,B.AMOUNT_CODE,B.COL_C,0,0);
      
     Commit;
     
 END IF;
 
 EXCEPTION WHEN OTHERS THEN
  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.POS_INOVICE_FEE_COUNT');
          ROLLBACK;     
  End POS_INOVICE_FEE_COUNT;
  
  procedure Update_Amount_Code_100206(p_form_id number)
    is
    begin
    
/* 04112022      MERGE INTO IRIS.WF_DATA A
      USING ( SELECT  nvl(sum(sale_value),0) col_a,nvl(sum(sale_value),0) col_b,nvl(sum(vat_amount),0) col_c, p_form_id TRANSACTION_ID, '100206' AMOUNT_CODE 
       from iris_strv.form_sale_invoices 
*/
---  04112022    
    MERGE INTO IRIS.WF_DATA A
      USING ( SELECT  
     sum(case  WHEN doc_type_id = 10 THEN -1 * nvl(sale_value,0) else nvl(sale_value,0) end) col_a,
     sum(case  WHEN doc_type_id = 10 THEN -1 * nvl(sale_value,0) else nvl(sale_value,0) end) col_b,
     sum(case  WHEN doc_type_id = 10 THEN -1 * nvl(vat_amount,0) else nvl(vat_amount,0) end) col_c,
     P_FORM_ID TRANSACTION_ID, '100206' AMOUNT_CODE 
       from iris_strv.form_sale_invoices 
--- 04112022
       
--       where sro_id in (372,392) 
--           and SRO_ITEM_ID in (18145,18148,18149)
where sro_id in (372,392,440)  
  and SRO_ITEM_ID in (18145,18148,18149,18155)
          and form_id = p_form_id) B
      ON (A.TRANSACTION_ID=B.TRANSACTION_ID AND A.AMOUNT_CODE=B.AMOUNT_CODE )
      WHEN MATCHED THEN UPDATE SET A.COL_A=B.COL_A, A.COL_B=B.COL_B, A.COL_C=B.COL_C
      WHEN NOT MATCHED THEN INSERT  (A.TRANSACTION_ID,A.AMOUNT_CODE,A.COL_A,A.COL_B,A.COL_C,A.SOURCE_REGISTRATION_NO_A,A.SOURCE_REGISTRATION_NO_B)
        VALUES (B.TRANSACTION_ID,B.AMOUNT_CODE,B.COL_A,B.COL_B,B.COL_C,0,0);
      
      commit;
      
    EXCEPTION WHEN OTHERS THEN
     IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Update_Amount_Code_100206');
     ROLLBACK;     
    
    end Update_Amount_Code_100206;
  
  procedure Annex_G_Calculation_Discos (p_form_id number) 
is
v_registration_no varchar2(13);
v_period_start_date date;
--v_period_end_date date;
v_is_disco_exists number;
v_recievable_arrears number;
v_recived_arrears number;
v_output_discos number;
v_payable number;
--v_task_code number;

begin

select registration_no,period_start_date into v_registration_no,v_period_start_date
   from iris.workflow 
 where transaction_id = p_form_id and case_Stage_code<>9;

select count(*) into v_is_disco_exists 
   from VAT_RULE_GRNTORREVACCESSTONTN
 where RULEID = 43
    and REGISTRATION_NO = v_registration_no
    and isactive =1;
    
    
     if v_is_disco_exists > 0 and v_period_start_date >= to_date('01-FEB-2023') then
     
     select nvl(sum(col_a),0) into v_recievable_arrears
     from iris.wf_data w
    where W.AMOUNT_CODE = '100602'-----recievable
        and w.transaction_id = p_form_id;


        
     select nvl(sum(col_a),0) into v_recived_arrears
     from iris.wf_data w
    where W.AMOUNT_CODE = '100603'----receive
        and w.transaction_id = p_form_id;
        
        --and W.SORT_ORDER = 1;
    
    
    select nvl(sum(col_c),0) into v_output_discos
     from iris.wf_data w 
    where W.AMOUNT_CODE = '100201' 
        and w.transaction_id = p_form_id;
   v_payable :=  nvl(v_output_discos,0 )- nvl (v_recievable_arrears,0);
    v_payable :=  nvl(v_payable,0 ) + nvl (v_recived_arrears,0);
   
   
   update  iris.wf_data w set col_c=NVL(v_payable,0) where W.AMOUNT_CODE = '100201' and w.transaction_id = p_form_id;
    
    end if;
    
     EXCEPTION WHEN OTHERS THEN
     IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Annex_G_Calculation_Discos');
     ROLLBACK; 
   
end Annex_G_Calculation_Discos;

-------------------------------------------------------ST_RTN_CALCULATION

-------------------------------------------------------Replace Code From Line No "6656" To "6783"


procedure Calculate_Annex_J (p_form_id number) As
v_cut_off_date date;
v_period_start_date date;
v_period_end_date date;
v_registration_no varchar2(20);
v_prev_transaction_id number;
v_tax_period   VARCHAR2(8);
v_prev_period VARCHAR2(8);

begin



select period_start_date,period_end_date,registration_no,TO_CHAR(Period_start_date,'YYYYMM')
 into v_period_start_date,v_period_end_date,v_registration_no,v_tax_period
from IRIS.workflow
where transaction_id = p_form_id;

select nvl(max(transaction_id),0)
into v_prev_transaction_id
from IRIS.workflow
where registration_no = v_registration_no
and task_code in (2171,2172,2192,2193,2175)
and case_stage_code = 2
and period_start_date = add_months (v_period_start_date,-1);

begin
select to_char(period_start_date,'YYYYMM')
into v_prev_period
from IRIS.workflow
where transaction_id = v_prev_transaction_id;

Exception when no_data_found then
  v_prev_period := '0';
END;  



if v_period_start_date >= '01-Mar-2025' then


/*MERGE INTO IRIS_STRV.form_srps_details A
USING
(
  WITH main AS (
    SELECT 
        SUM(s.QTY) AS SALE_QTY,
        SUM(s.SALE_VALUE) AS SALE_VALUE,
        REPLACE(s.HS_CODE, '.', '') AS HS_CODE,
        s.FORM_ID
    FROM IRIS_STRV.FORM_SALE_INVOICES  s 
    WHERE s.FORM_ID = P_FORM_ID
    and s.HS_CODE is not null
    and s.doc_type_id = 4
    GROUP BY s.HS_CODE, s.FORM_ID
),
SUB_MAIN AS (
    SELECT 
        SUM(QTY) AS EXPORT_QTY,  -- Always zero for EXPORT_QTY
        SUM(GD_VALUE) AS EXPORT_VALUE,
        REPLACE(HS_CODE, '.', '') AS HS_CODE,
        FORM_ID
    FROM IRIS_STRV.FORM_EXPORT_DETAILS
    WHERE FORM_ID = P_FORM_ID
    and HS_CODE is not null
    GROUP BY HS_CODE, FORM_ID
),
Credit_Main AS (
 SELECT 
        sum(abs(DIFF_QTY)) AS CR_QTY,
        sum(abs(DIFF_VALUEEXSTAX)) AS CR_VALUE,
        REPLACE(s.HS_CODE, '.', '') AS HS_CODE,
        s.FORM_ID
    FROM IRIS_STRV.FORM_DCN_DETAILS  s 
    WHERE s.FORM_ID = P_FORM_ID
    and s.HS_CODE is not null
    and s.doc_type_id = 10
    and s.org_id = 1
    GROUP BY s.HS_CODE, s.FORM_ID
),
Debit_Main AS (
 SELECT 
       sum(abs(DIFF_QTY)) AS DR_QTY,
        sum(abs(DIFF_VALUEEXSTAX)) AS DR_VALUE,
        REPLACE(s.HS_CODE, '.', '') AS HS_CODE,
        s.FORM_ID
    FROM IRIS_STRV.FORM_DCN_DETAILS  s 
    WHERE s.FORM_ID = P_FORM_ID
    and s.HS_CODE is not null
    and s.doc_type_id = 9
    and s.org_id = 1
    GROUP BY s.HS_CODE, s.FORM_ID
),
OPENING_BAL_PCT AS (
  
SELECT P_FORM_ID FORM_ID,REPLACE(F.HS_CODE,'.','') HS_CODE,F.ITEM_DESC_ID,NVL(F.QTY_IN_CLOSING_BALANCE,0) QTY_IN_OPENING_BALACE,NVL(F.VALUE_CLOSING_STOCK,0) VALUE_OPENING_STOCK     
    FROM IRIS_STRV.FORM_SRPS_DETAILS F
   WHERE F.Form_Id = v_prev_transaction_id
), 
NET_CALC AS
(
-- Final calculation combining sales and export data
SELECT 
    p.form_srps_items_id,
    p.form_id,
    ((NVL(M.SALE_QTY,0) + NVL(D.DR_QTY,0)) - NVL(C.CR_QTY,0)) SALE_QTY,
    ((nvl(M.SALE_VALUE,0) + NVL(D.DR_VALUE,0)) - NVL(C.CR_VALUE,0)) SALE_VALUE,
    nvl(S.EXPORT_QTY,0) EXPORT_QTY,
    nvl(S.EXPORT_VALUE,0) EXPORT_VALUE,
    (nvl(P.QTY_IN_OPENING_BALACE,0) + nvl(P.QTY_PRODUCED,0)) QTY_PRODUCED,  -- (nvl(M.SALE_QTY,0) + nvl(S.EXPORT_QTY,0))) AS CLOSING_QTY,
    (nvl(P.VALUE_OPENING_STOCK,0) + nvl(P.VALUE_QTY_PROD_DURING_MONTH,0))  VALUE_OF_STOCK,  --- (nvl(M.SALE_VALUE,0) + nvl(S.EXPORT_VALUE,0))) AS CLOSING_VALUE
    nvl(E.QTY_IN_OPENING_BALACE,0) QTY_IN_OPENING_BALACE,
    nvl(E.VALUE_OPENING_STOCK,0) VALUE_OPENING_STOCK
FROM IRIS_STRV.form_srps_details P
FULL OUTER JOIN main M ON P.FORM_ID = M.FORM_ID AND REPLACE(P.HS_CODE, '.', '') = M.HS_CODE
FULL OUTER JOIN SUB_MAIN S ON P.FORM_ID = S.FORM_ID AND REPLACE(P.HS_CODE, '.', '') = S.HS_CODE
FULL OUTER JOIN Credit_Main C ON P.FORM_ID = C.FORM_ID AND REPLACE(P.HS_CODE, '.', '') = C.HS_CODE
FULL OUTER JOIN Debit_Main D ON P.FORM_ID = D.FORM_ID AND REPLACE(P.HS_CODE, '.', '') = D.HS_CODE
FULL OUTER JOIN OPENING_BAL_PCT E ON P.FORM_ID = E.FORM_ID AND REPLACE(P.HS_CODE,'.','') = E.HS_CODE
WHERE P.FORM_ID = P_FORM_ID)

SELECT n.form_srps_items_id,
    n.form_id,
    n.SALE_QTY,
    n.SALE_VALUE,
    n.EXPORT_QTY,
    n.EXPORT_VALUE,
    (n.QTY_PRODUCED  - (n.SALE_QTY + n.EXPORT_QTY)) AS CLOSING_QTY, 
    (n.VALUE_OF_STOCK - (n.SALE_VALUE + n.EXPORT_VALUE))  AS CLOSING_VALUE,
    QTY_IN_OPENING_BALACE,
    VALUE_OPENING_STOCK
    FROM NET_CALC N
    where n.form_id = P_FORM_ID
) B ON (A.FORM_ID = B.FORM_ID AND A.form_srps_items_id = B.form_srps_items_id)
WHEN MATCHED THEN UPDATE SET A.QUANTITY_SUPPLIED_LOCALLY = B.SALE_QTY,
                             A.VALUE_OF_LOCAL_SUPPLIES = B.SALE_VALUE,
                             A.QUANTITY_EXPORTED = B.EXPORT_QTY,
                             A.VALUE_SUPPLIES_EXPORT = B.EXPORT_VALUE,
--                             A.QTY_IN_CLOSING_BALANCE = B.CLOSING_QTY,
--                             A.QTY_IN_OPENING_BALACE = CASE WHEN v_prev_period = '202503' then B.QTY_IN_OPENING_BALACE else A.QTY_IN_OPENING_BALACE end,
--                             A.VALUE_OPENING_STOCK = CASE WHEN v_prev_period = '202503' then B.VALUE_OPENING_STOCK else A.VALUE_OPENING_STOCK end;
                            A.QTY_IN_CLOSING_BALANCE    = B.CLOSING_QTY;
                                                                             
Commit;
*/
MERGE INTO IRIS_STRV.form_srps_details A
USING (
WITH main AS
(

SELECT SUM(s.QTY) AS SALE_QTY,
SUM(s.SALE_VALUE) AS SALE_VALUE,
REPLACE(s.HS_CODE, '.', '') AS HS_CODE,
S.MEASUREMENT_CODE uom_id,
s.FORM_ID
FROM IRIS_STRV.FORM_SALE_INVOICES s
WHERE s.FORM_ID = P_FORM_ID
and s.HS_CODE is not null
and s.doc_type_id = 4
GROUP BY s.HS_CODE, s.FORM_ID,s.measurement_code),
SUB_MAIN AS
(SELECT SUM(e.QTY) AS EXPORT_QTY, -- Always zero for EXPORT_QTY
SUM(e.GD_VALUE) AS EXPORT_VALUE,
REPLACE(e.HS_CODE, '.', '') AS HS_CODE,
u.uom_id,
e.FORM_ID
FROM IRIS_STRV.FORM_EXPORT_DETAILS E INNER JOIN IRIS_STRV.SA_UOM_HSCODE H ON REPLACE(E.HS_CODE,'.','') = REPLACE(H.ITEM_DESC_CODE,'.','')
INNER JOIN IRIS_STRV.SA_VAT_UOM U ON U.UOM_ID = H.UOM_ID
WHERE FORM_ID = P_FORM_ID
and HS_CODE is not null
and u.isactive = 1
and nvl(u.is_alternative,0) = 0
and u.category = 3
GROUP BY HS_CODE, FORM_ID,u.uom_id),
Credit_Main AS
(SELECT sum(abs(DIFF_QTY)) AS CR_QTY,
sum(abs(DIFF_VALUEEXSTAX)) AS CR_VALUE,
REPLACE(s.HS_CODE, '.', '') AS HS_CODE,
s.measurement_code uom_id,
s.FORM_ID
FROM IRIS_STRV.FORM_DCN_DETAILS s
WHERE s.FORM_ID = P_FORM_ID
and s.HS_CODE is not null
and s.doc_type_id = 10
and s.org_id = 1
GROUP BY s.HS_CODE, s.FORM_ID, s.measurement_code),
Debit_Main AS
(SELECT sum(abs(DIFF_QTY)) AS DR_QTY,
sum(abs(DIFF_VALUEEXSTAX)) AS DR_VALUE,
REPLACE(s.HS_CODE, '.', '') AS HS_CODE,
s.measurement_code uom_id,
s.FORM_ID
FROM IRIS_STRV.FORM_DCN_DETAILS s
WHERE s.FORM_ID = P_FORM_ID
and s.HS_CODE is not null
and s.doc_type_id = 9
and s.org_id = 1
GROUP BY s.HS_CODE, s.FORM_ID,s.measurement_code),
OPENING_BAL_PCT AS
(

SELECT P_FORM_ID FORM_ID,
REPLACE(F.HS_CODE, '.', '') HS_CODE,
F.ITEM_DESC_ID,
f.uom_id,
NVL(F.QTY_IN_CLOSING_BALANCE, 0) QTY_IN_OPENING_BALACE,
NVL(F.VALUE_CLOSING_STOCK, 0) VALUE_OPENING_STOCK
FROM IRIS_STRV.FORM_SRPS_DETAILS F
WHERE F.Form_Id = v_prev_transaction_id),
NET_CALC AS
(
-- Final calculation combining sales and export data
SELECT p.form_srps_items_id,
p.form_id,
P.HS_CODE,
P.UOM_ID,
((NVL(M.SALE_QTY, 0) + NVL(D.DR_QTY, 0)) - NVL(C.CR_QTY, 0)) SALE_QTY,
((nvl(M.SALE_VALUE, 0) + NVL(D.DR_VALUE, 0)) -
NVL(C.CR_VALUE, 0)) SALE_VALUE,
nvl(S.EXPORT_QTY, 0) EXPORT_QTY,
nvl(S.EXPORT_VALUE, 0) EXPORT_VALUE,
(nvl(P.QTY_IN_OPENING_BALACE, 0) + nvl(P.QTY_PRODUCED, 0)) QTY_PRODUCED, -- (nvl(M.SALE_QTY,0) + nvl(S.EXPORT_QTY,0))) AS CLOSING_QTY,
(nvl(P.VALUE_OPENING_STOCK, 0) +
nvl(P.VALUE_QTY_PROD_DURING_MONTH, 0)) VALUE_OF_STOCK, --- (nvl(M.SALE_VALUE,0) + nvl(S.EXPORT_VALUE,0))) AS CLOSING_VALUE
nvl(E.QTY_IN_OPENING_BALACE, 0) QTY_IN_OPENING_BALACE,
nvl(E.VALUE_OPENING_STOCK, 0) VALUE_OPENING_STOCK
FROM IRIS_STRV.form_srps_details P
FULL OUTER JOIN main M
ON P.FORM_ID = M.FORM_ID
AND REPLACE(P.HS_CODE, '.', '') = M.HS_CODE AND P.UOM_ID = M.UOM_ID
FULL OUTER JOIN SUB_MAIN S
ON P.FORM_ID = S.FORM_ID
AND REPLACE(P.HS_CODE, '.', '') = S.HS_CODE AND P.UOM_ID = S.UOM_ID
FULL OUTER JOIN Credit_Main C
ON P.FORM_ID = C.FORM_ID
AND REPLACE(P.HS_CODE, '.', '') = C.HS_CODE AND P.UOM_ID = C.UOM_ID
FULL OUTER JOIN Debit_Main D
ON P.FORM_ID = D.FORM_ID
AND REPLACE(P.HS_CODE, '.', '') = D.HS_CODE AND P.UOM_ID = D.UOM_ID
FULL OUTER JOIN OPENING_BAL_PCT E
ON P.FORM_ID = E.FORM_ID
AND REPLACE(P.HS_CODE, '.', '') = E.HS_CODE AND P.UOM_ID = E.UOM_ID
WHERE P.FORM_ID = P_FORM_ID)

SELECT
n.form_srps_items_id,
n.form_id,
n.hs_code,
n.uom_id,
n.SALE_QTY,
n.SALE_VALUE,
n.EXPORT_QTY,
n.EXPORT_VALUE,
(n.QTY_PRODUCED - (n.SALE_QTY + n.EXPORT_QTY)) AS CLOSING_QTY,
(n.VALUE_OF_STOCK - (n.SALE_VALUE + n.EXPORT_VALUE)) AS CLOSING_VALUE,
QTY_IN_OPENING_BALACE,
VALUE_OPENING_STOCK
FROM NET_CALC N
where n.form_id = P_FORM_ID

) B ON (A.FORM_ID = B.FORM_ID AND A.form_srps_items_id = B.form_srps_items_id) WHEN MATCHED THEN
UPDATE
SET A.QUANTITY_SUPPLIED_LOCALLY = B.SALE_QTY,
A.VALUE_OF_LOCAL_SUPPLIES = B.SALE_VALUE,
A.QUANTITY_EXPORTED = B.EXPORT_QTY,
A.VALUE_SUPPLIES_EXPORT = B.EXPORT_VALUE,
A.QTY_IN_CLOSING_BALANCE = B.CLOSING_QTY
/*,
A.QTY_IN_OPENING_BALACE = CASE
WHEN v_prev_period = '202503' then
B.QTY_IN_OPENING_BALACE
else
A.QTY_IN_OPENING_BALACE
end,
A.VALUE_OPENING_STOCK = CASE
WHEN v_prev_period = '202503' then
B.VALUE_OPENING_STOCK
else
A.VALUE_OPENING_STOCK
end*/
;

Commit;
                             
/*
      -- [(a) + (b)] - [(e) + (g)]
-- (a) = QTY_IN_OPENING_BALACE (Quantity in opening balance) 
-- (b) = VALUE_OPENING_STOCK (Value of opening stock)
-- (e) = SALE_QTY (Quantity of sales)
-- (g) = EXPORT_QTY (Quantity of exports)
-- This calculates the remaining quantity after subtracting the quantity sold and exported from the opening balance.
((P.QTY_IN_OPENING_BALACE + P.VALUE_OPENING_STOCK) - (M.SALE_QTY + S.EXPORT_QTY)) AS REMAINING_QTY,

-- [(b) + (d)] - [(f) + (h)]
-- (b) = VALUE_OPENING_STOCK (Value of opening stock)
-- (d) = VALUE_QTY_PROD_DURING_MONTH (Value of quantity produced during the month)
-- (f) = SALE_VALUE (Value of sales)
-- (h) = EXPORT_VALUE (Value of exports)
-- This calculates the remaining value after subtracting the value of sales and exports from the combined value of opening stock and production during the month.
((P.VALUE_OPENING_STOCK + P.VALUE_QTY_PROD_DURING_MONTH) - (M.SALE_VALUE + S.EXPORT_VALUE)) AS REMAINING_VALUE

*/

end if;

 EXCEPTION WHEN OTHERS THEN
     IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.Calculate_Annex_J');
     ROLLBACK; 

end Calculate_Annex_J;


PROCEDURE calculate_annex_h1(p_form_id NUMBER) IS
    v_prev_transaction_id NUMBER;
    v_registration_no     VARCHAR2(20);
    v_period_start_date   DATE;
    v_tax_period          VARCHAR2(8);
  
  BEGIN
    ---Delete those records in current return which are newly inserted rec_status "0" with no sales,import,export available
    DELETE FROM Iris_Strv.form_prm1_details p
      WHERE form_id = P_FORM_ID
        And (Nvl(OPENING_VALUE,0)<=0 And Nvl(OPENING_QUANTITY,0)<=0
        And Nvl(PURCHASE_VALUE_PERIOD,0)<=0 And Nvl(PURCHASE_QUANTITY_PERIOD,0)<=0 
        And Nvl(SALE_VALUE_DS_PERIOD,0)<=0 And Nvl(SALE_QUANTITY_DS_PERIOD,0)<=0
        And Nvl(SALE_VALUE_EXM_PERIOD,0)<=0 And Nvl(SALE_QUANTITY_EXM_PERIOD,0)<=0 
        And Nvl(SALE_VALUE_DZE_PERIOD,0)<=0 And Nvl(SALE_QUANTITY_DZE_PERIOD,0)<=0 
        And Nvl(CLOSING_VALUE,0)<=0 And Nvl(CLOSING_QUANTITY,0)<=0);
  
    COMMIT;
  
    ---Update those records in current return which are previoulsy inserted rec_status "1" with no sales,import,export available
  
    -----SALE WITHOUT ZERO RATED AND INCLUDING CREDIT/DEBIT NOTE
    UPDATE IRIS_STRV.form_prm1_details p
       SET P.SALE_VALUE_DS_PERIOD     = 0,
           P.SALE_QUANTITY_DS_PERIOD  = 0,
           P.SALE_VALUE_EXM_PERIOD    = 0,
           P.SALE_QUANTITY_EXM_PERIOD = 0
     WHERE form_id = p_form_id
          -- AND nvl(p.rec_status, 0) = 1
       AND NOT EXISTS
     (SELECT 1
              FROM IRIS_STRV.form_sale_invoices f
             WHERE f.form_id = p.form_id
               AND replace(f.hs_code, '.') = replace(p.hs_code, '.')
               AND f.measurement_code = p.uom_id
               AND nvl(f.org_id, 1) = 1
            UNION ALL
            SELECT 1
              FROM IRIS_STRV.form_dcn_details j
             WHERE j.form_id = p.form_id
               AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
               AND j.measurement_code = p.uom_id
               AND nvl(j.org_id, 1) = 1);
    -----SALE WITH ZERO RATED AND INCLUDING CREDIT/DEBIT NOTE AND EXPORT   
    UPDATE IRIS_STRV.form_prm1_details p
       SET P.SALE_VALUE_DZE_PERIOD = 0, P.SALE_QUANTITY_DZE_PERIOD = 0
     WHERE form_id = p_form_id
          --AND nvl(p.rec_status, 0) = 1
       AND NOT EXISTS
     (SELECT 1
              FROM IRIS_STRV.form_sale_invoices f
             WHERE f.form_id = p.form_id
               AND replace(f.hs_code, '.') = replace(p.hs_code, '.')
               AND f.measurement_code = p.uom_id
               AND nvl(f.org_id, 1) = 1
            UNION ALL
            SELECT 1
              FROM IRIS_STRV.form_dcn_details j
             WHERE j.form_id = p.form_id
               AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
               AND j.measurement_code = p.uom_id
               AND nvl(j.org_id, 1) = 1
            UNION ALL
            SELECT 1
              FROM IRIS_STRV.form_export_details i
             INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
                ON replace(i.hs_code, '.', '') =
                   replace(h.item_desc_code, '.', '')
             INNER JOIN IRIS_STRV.SA_VAT_UOM U
                ON U.UOM_ID = H.UOM_ID
             WHERE nvl(i.org_id, 1) = 1
               AND i.form_id = P_FORM_ID
               AND U.CATEGORY = 3
               AND U.ISACTIVE = 1
               AND NVL(U.IS_ALTERNATIVE, 0) = 0
               AND replace(p.hs_code, '.', '') = replace(i.hs_code, '.', ''));
    -----PURCHASE WITH CREDIT/DEBIT AND IMPORT
    UPDATE IRIS_STRV.form_prm1_details p
       SET P.PURCHASE_VALUE_PERIOD = 0, P.PURCHASE_QUANTITY_PERIOD = 0
     WHERE form_id = p_form_id
          --AND nvl(p.rec_status, 0) = 1
       AND NOT EXISTS
     (SELECT 1
              FROM IRIS_STRV.form_purchase_invoices g
             WHERE g.form_id = p.form_id
               AND replace(g.hs_code, '.') = replace(p.hs_code, '.')
               AND g.measurement_code = p.uom_id
               AND nvl(g.org_id, 1) = 1
            UNION ALL
            SELECT 1
              FROM IRIS_STRV.form_dcn_details j
             WHERE j.form_id = p.form_id
               AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
               AND j.measurement_code = p.uom_id
               AND nvl(j.org_id, 1) = 1
            UNION ALL
            SELECT 1
              FROM IRIS_STRV.form_gdi_details k
             INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
                ON replace(k.hs_code, '.', '') =
                   replace(h.item_desc_code, '.', '')
             INNER JOIN IRIS_STRV.SA_VAT_UOM U
                ON U.UOM_ID = H.UOM_ID
             WHERE nvl(k.org_id, 1) = 1
               AND k.form_id = P_FORM_ID
               AND U.CATEGORY = 3
               AND U.ISACTIVE = 1
               AND NVL(U.IS_ALTERNATIVE, 0) = 0
               AND replace(p.hs_code, '.', '') = replace(k.hs_code, '.', ''));
  
    COMMIT;
  
    SELECT registration_no,
           period_start_date,
           to_char(period_start_date, 'YYYYMM')
      INTO v_registration_no, v_period_start_date, v_tax_period
      FROM IRIS.workflow
     WHERE transaction_id = p_form_id
       AND case_stage_code = 1;
  
    ---Get previous transaction_id    
    select nvl(max(transaction_id), 0)
      into v_prev_transaction_id
      from IRIS.workflow
     where registration_no = v_registration_no
       and task_code in (2171, 2172, 2192, 2193, 2175)
       and period_start_date = add_months(v_period_start_date, -1)
       and case_stage_code = 2;
  
MERGE INTO IRIS_STRV.form_prm1_details a
USING (
SELECT z.form_id,
                    z.pur_qty,
                    z.pur_value,
                    z.sl_excl_ex_qty,
                    z.sl_excl_ex_value,
                    z.sl_exmpt_qty,
                    z.sl_exmpt_value,
                    z.sl_zero_qty,
                    z.sl_zero_value,
                    substr(z.hs_code, 1, 4) || '.' || substr(z.hs_code, 5) hs_code,
                    z.uom_id,
                    r.item_desc_id,
                    r.item_desc
             
               FROM (
                     
                     SELECT
                     
                      coalesce(pur.form_id_pur,
                                --pur_Unreg.form_id_pur,
                                imp.form_id_imp,
                                cdt_pur.form_id_cr,
                                dbt_pur.form_id_dbt,
                                sl_excl_ex.form_id_sl_excl_ex,
                                
                                sl_exmp.form_id_sl_exmp,
                                sl_zero.form_id_sl_zero,
                                sl_export.form_id_exp,
                                cdt_sale_excl_ex.form_id_cr,
                                
                                cdt_sale_exmpt.form_id_cr,
                                
                                cdt_sale_zero.form_id_cr,
                                dbt_sale_excl_exmp.form_id_dbt,
                                dbt_sale_exmp.form_id_dbt,
                                dbt_sale_zero.form_id_dbt) form_id,
                       
                       SUM(nvl(imp.imp_qty, 0) +
                           ((nvl(pur.pur_qty, 0) + --nvl(pur_unreg.pur_qty, 0) +
                            nvl(cdt_pur.diff_qty_cr, 0)) -
                            nvl(dbt_pur.diff_qty_dr, 0))) pur_qty,
                       
                       SUM(nvl(imp.imp_value, 0) +
                           ((nvl(pur.pur_value, 0) +
                            --nvl(pur_Unreg.pur_value, 0) +
                            nvl(cdt_pur.diff_value_cr, 0)) -
                            nvl(dbt_pur.diff_value_dr,
                                
                                0))) pur_value,
                       
                       SUM((nvl(sl_excl_ex.sale_qty, 0) +
                           nvl(dbt_sale_excl_exmp.diff_qty_dr, 0)) -
                           nvl(cdt_sale_excl_ex.diff_qty_cr,
                               
                               0)) sl_excl_ex_qty,
                       
                       SUM(((nvl(sl_excl_ex.sale_value, 0) +
                           nvl(dbt_sale_excl_exmp.diff_value_dr, 0)) -
                           nvl(cdt_sale_excl_ex.diff_value_cr,
                                
                                0))) sl_excl_ex_value,
                       
                       SUM((nvl(sl_exmp.sale_qty, 0) +
                           nvl(dbt_sale_exmp.diff_qty_dr, 0)) -
                           nvl(cdt_sale_exmpt.diff_qty_cr, 0)) sl_exmpt_qty,
                       
                       SUM(((nvl(sl_exmp.sale_value, 0) +
                           nvl(dbt_sale_exmp.diff_value_dr, 0)) -
                           nvl(cdt_sale_exmpt.diff_value_cr,
                                
                                0))) sl_exmpt_value,
                       
                       SUM(((nvl(sl_zero.sale_qty, 0) +
                           nvl(dbt_sale_zero.diff_qty_dr, 0)) -
                           nvl(cdt_sale_zero.diff_qty_cr, 0)) + nvl(
                                                                    
                                                                    sl_export.exp_qty,
                                                                    0)) sl_zero_qty,
                       
                       SUM(((nvl(sl_zero.sale_value, 0) +
                           nvl(dbt_sale_zero.diff_value_dr, 0)) -
                           nvl(cdt_sale_zero.diff_value_cr, 0)) +
                           
                           nvl(sl_export.exp_value, 0)) sl_zero_value,
                       
                       coalesce(pur.pur_hs_code,
                                --pur_unreg.pur_hs_code,
                                imp.imp_hs_code,
                                cdt_pur.diff_hs_code_cr,
                                dbt_pur.diff_hs_code_dbt,
                                sl_excl_ex.sl_excl_ex_hs_code,
                                
                                sl_exmp.sl_exmp_hs_code,
                                sl_zero.sl_zero_hs_code,
                                sl_export.exp_hs_code,
                                cdt_sale_excl_ex.diff_hs_code_cr,
                                
                                cdt_sale_exmpt.diff_hs_code_cr,
                                
                                cdt_sale_zero.diff_hs_code_cr,
                                dbt_sale_excl_exmp.diff_hs_code_dbt,
                                dbt_sale_exmp.diff_hs_code_dbt,
                                
                                dbt_sale_zero.diff_hs_code_dbt) hs_code,
                       
                       coalesce(pur.uom_id,
                                --pur_Unreg.uom_id,
                                imp.uom_id,
                                cdt_pur.uom_id,
                                dbt_pur.uom_id,
                                sl_excl_ex.uom_id,
                                
                                sl_exmp.uom_id,
                                sl_zero.uom_id,
                                sl_export.uom_id,
                                cdt_sale_excl_ex.uom_id,
                                
                                cdt_sale_exmpt.uom_id,
                                
                                cdt_sale_zero.uom_id,
                                dbt_sale_excl_exmp.uom_id,
                                dbt_sale_exmp.uom_id,
                                
                                dbt_sale_zero.uom_id) uom_id
                     
                       FROM (
                                        
                                        SELECT nvl(SUM(p.qty), 0) pur_qty,
                                                nvl(SUM(p.purchase_value), 0) pur_value,
                                                replace(p.hs_code, '.', '') pur_hs_code,
                                                Z.SALE_UOM_ID Uom_Id,
                                                p.form_id form_id_pur
                                          FROM IRIS_STRV.form_purchase_invoices p
                                         inner join IRIS_STRV.SA_VAT_UOM_MAPPING 
                                         Z ON (INSTR(',' || z.other_uom_id || ',', ',' || p.measurement_code || ',') > 0)
                                         where p.org_id = 1
                                           AND p.doc_type_id <> 7
                                           AND p.form_id = P_FORM_ID
                                        
                                         GROUP BY replace(p.hs_code, '.', ''),
                                                  Z.SALE_UOM_ID,
                                                  p.form_id) Pur
                     
                       FULL OUTER JOIN (
                                        
                                         SELECT
                                        
                                          nvl(SUM(imp_quantity), 0) imp_qty,
                                          
                                          nvl(SUM(imp_value), 0) imp_value,
                                          
                                          replace(hs_code, '.', '') imp_hs_code,
                                          
                                          u.uom_id,
                                          
                                          p.form_id form_id_imp
                                        
                                          FROM IRIS_STRV.form_gdi_details p
                                         INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
                                            ON replace(p.hs_code, '.', '') = replace(h.item_desc_code, '.', '')
                                        
                                         inner join IRIS_STRV.SA_VAT_UOM U ON U.UOM_ID = H.UOM_ID
                                        
                                         WHERE
                                        
                                         P.org_id = 1
                                        
                                     AND P.form_id = P_FORM_ID
                                     
                                     AND u.category = 3
                                     
                                     AND u.isactive = 1
                                     
                                     AND u.is_alternative = 0
                                        
                                         GROUP BY replace(p.hs_code, '.', ''),
                                                   u.uom_id,                                                   
                                                   p.form_id
                                        
                                        ) imp
                         ON (pur.form_id_pur = imp.form_id_imp AND
                            pur.pur_hs_code = imp.imp_hs_code AND
                            pur.uom_id = imp.uom_id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT nvl(SUM(abs(p.diff_qty)), 0) diff_qty_cr,
                                                
                                                nvl(SUM(abs(p.diff_valueexstax)),
                                                    0) diff_value_cr,
                                                
                                                replace(p.hs_code, '.', '') diff_hs_code_cr,
                                                
                                                Z.SALE_UOM_ID UOM_ID,
                                                
                                                p.form_id form_id_cr
                                        
                                          FROM IRIS_STRV.form_dcn_details p
                                        
                                         inner join IRIS_STRV.SA_VAT_UOM_MAPPING 
                                          Z ON (INSTR(',' || z.other_uom_id || ',', ',' || p.measurement_code || ',') > 0)                                        
                                         where p.org_id = 1 
                                           AND p.doc_type_id = 10 
                                           AND p.annexure_id = 1 
                                           AND p.tax_type_id = 3 
                                           AND p.form_id = P_FORM_ID
                                        
                                         GROUP BY replace(p.hs_code, '.', ''),
                                                  z.sale_uom_id,
                                                  p.form_id) cdt_pur
                     
                         ON (pur.form_id_pur = cdt_pur.form_id_cr AND
                            pur.pur_hs_code = cdt_pur.diff_hs_code_cr AND
                            pur.uom_id = cdt_pur.uom_id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT nvl(SUM(abs(p.diff_qty)), 0) diff_qty_dr,
                                                nvl(SUM(abs(p.diff_valueexstax)),
                                                    0) diff_value_dr,
                                                replace(p.hs_code, '.', '') diff_hs_code_dbt,
                                                z.sale_uom_id uom_id,
                                                p.form_id form_id_dbt
                                        
                                          FROM IRIS_STRV.form_dcn_details p
                                        inner join IRIS_STRV.SA_VAT_UOM_MAPPING 
                                          Z ON (INSTR(',' || z.other_uom_id || ',', ',' || p.measurement_code || ',') > 0)
                                        where p.org_id = 1 
                                          AND p.doc_type_id = 9 
                                          AND p.annexure_id = 1 
                                          AND p.tax_type_id = 1 
                                          AND p.form_id = P_FORM_ID
                                        
                                         GROUP BY replace(p.hs_code, '.', ''),
                                                  z.sale_uom_id,
                                                  p.form_id) dbt_pur
                     
                         ON (pur.form_id_pur = dbt_pur.form_id_dbt
                            
                            AND pur.pur_hs_code = dbt_pur.diff_hs_code_dbt
                            
                            AND pur.uom_id = dbt_pur.uom_id)   
                     
                       FULL OUTER JOIN (SELECT nvl(SUM(s.quantity), 0) sale_qty,
                                               sum(case
                                                     when s.sale_type in (23) then
                                                      nvl(s.retail_price, 0)
                                                     else
                                                      nvl(s.sale_value, 0)
                                                   end) sale_value,
                                               replace(s.hs_code, '.', '') sl_excl_ex_hs_code,
                                               z.sale_uom_id uom_id,
                                               s.form_id form_id_sl_excl_ex
                                          FROM IRIS_STRV.form_sale_invoices s
                                         inner join IRIS_STRV.SA_VAT_UOM_MAPPING
                                            Z ON (INSTR(',' || z.other_uom_id || ',', ',' || s.measurement_code || ',') > 0)
                                         WHERE s.org_id = 1
                                           AND s.doc_type_id = 4
                                           AND s.form_id = P_FORM_ID
                                           AND s.rate_id NOT IN (21,
                                                                 28,
                                                                 131,
                                                                 133,
                                                                 266,
                                                                 269,
                                                                 280,
                                                                 308,
                                                                 654,
                                                                 727,
                                                                 1028)
                                         GROUP BY replace(s.hs_code, '.', ''),
                                                  z.sale_uom_id,
                                                  s.form_id) sl_excl_ex
                         ON (pur.form_id_pur = sl_excl_ex.form_id_sl_excl_ex AND
                            pur.pur_hs_code = sl_excl_ex.sl_excl_ex_hs_code AND
                            pur.Uom_Id = sl_excl_ex.Uom_Id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT nvl(SUM(s.quantity), 0) sale_qty,
                                                nvl(SUM(s.sale_value), 0) sale_value,
                                                replace(s.hs_code, '.', '') sl_exmp_hs_code,
                                                z.sale_uom_id Uom_Id,
                                                s.form_id form_id_sl_exmp
                                          FROM IRIS_STRV.form_sale_invoices s
                                         inner join IRIS_STRV.SA_VAT_UOM_MAPPING
                                            Z ON (INSTR(',' || z.other_uom_id || ',', ',' || s.measurement_code || ',') > 0)
                                         WHERE s.org_id = 1
                                           AND s.doc_type_id = 4
                                           AND s.form_id = P_FORM_ID
                                           AND s.rate_id IN (28, 133)
                                        
                                         GROUP BY replace(s.hs_code, '.', ''),
                                                   z.sale_uom_id,
                                                   s.form_id) sl_exmp
                         ON (pur.form_id_pur = sl_exmp.form_id_sl_exmp AND
                            pur.pur_hs_code = sl_exmp.sl_exmp_hs_code AND
                            pur.Uom_Id = sl_exmp.Uom_Id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT nvl(SUM(s.quantity), 0) sale_qty,
                                                nvl(SUM(s.sale_value), 0) sale_value,
                                                replace(s.hs_code, '.', '') sl_zero_hs_code,
                                                z.sale_uom_id uom_id,
                                                s.form_id form_id_sl_zero
                                          FROM IRIS_STRV.form_sale_invoices s
                                         inner join IRIS_STRV.SA_VAT_UOM_MAPPING
                                            Z ON (INSTR(',' || z.other_uom_id || ',', ',' || s.measurement_code || ',') > 0)
                                         WHERE s.org_id = 1
                                           AND s.doc_type_id = 4
                                           AND s.form_id = P_FORM_ID
                                           AND s.rate_id IN (21,
                                                             131,
                                                             266,
                                                             269,
                                                             280,
                                                             308,
                                                             654,
                                                             727,
                                                             1028)
                                         GROUP BY replace(s.hs_code, '.', ''),
                                                   z.sale_uom_id,
                                                   form_id) sl_zero
                         ON (pur.form_id_pur = sl_zero.form_id_sl_zero AND
                            pur.pur_hs_code = sl_zero.sl_zero_hs_code AND
                            pur.uom_id = sl_zero.uom_id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT
                                        
                                         nvl(SUM(abs(p.diff_qty)), 0) diff_qty_cr,
                                          
                                         nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
                                          
                                         replace(p.hs_code, '.', '') diff_hs_code_cr,
                                          
                                         Z.SALE_UOM_ID UOM_ID,
                                          
                                         p.form_id form_id_cr
                                        
                                        FROM IRIS_STRV.form_dcn_details p
                                        inner join IRIS_STRV.SA_VAT_UOM_MAPPING 
                                          Z ON (INSTR(',' || z.other_uom_id || ',', ',' || p.measurement_code || ',') > 0)
                                          
                                     WHERE
                                        
                                         p.org_id = 1
                                        
                                     AND p.doc_type_id = 10
                                        
                                     AND p.annexure_id = 3
                                        
                                     AND p.tax_type_id = 1
                                        
                                     AND p.form_id = P_FORM_ID
                                        
                                     AND p.rate_id NOT IN (21,
                                                           28,
                                                           131,
                                                           133,
                                                           266,
                                                           269,
                                                           280,
                                                           308,
                                                           654,
                                                           727,
                                                           1028)
                                        
                                         GROUP BY replace(p.hs_code, '.', ''),
                                                   Z.SALE_UOM_ID,
                                                   form_id
                                        
                                        ) cdt_sale_excl_ex
                         ON (sl_excl_ex.form_id_sl_excl_ex = cdt_sale_excl_ex.form_id_cr
                            
                            AND sl_excl_ex.sl_excl_ex_hs_code = cdt_sale_excl_ex.diff_hs_code_cr
                            
                            AND sl_excl_ex.uom_id = cdt_sale_excl_ex.uom_id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT
                                        
                                         nvl(SUM(abs(p.diff_qty)), 0) diff_qty_cr,
                                          
                                          nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
                                          
                                          replace(p.hs_code, '.', '') diff_hs_code_cr,
                                          
                                          Z.SALE_UOM_ID uom_id,
                                          
                                          p.form_id form_id_cr
                                        
                                         FROM IRIS_STRV.form_dcn_details p
                                         inner join IRIS_STRV.SA_VAT_UOM_MAPPING 
                                          Z ON (INSTR(',' || z.other_uom_id || ',', ',' || p.measurement_code || ',') > 0)
                                          
                                         WHERE
                                        
                                         p.org_id = 1
                                        
                                     AND p.doc_type_id = 10
                                        
                                     AND p.annexure_id = 3
                                        
                                     AND p.tax_type_id = 1
                                        
                                     AND p.form_id = P_FORM_ID
                                        
                                     AND p.rate_id IN (28, 133)
                                        
                                GROUP BY replace(p.hs_code, '.', ''),
                                                 Z.SALE_UOM_ID,  
                                                 form_id
                                        
                                        ) cdt_sale_exmpt
                         ON (sl_exmp.form_id_sl_exmp =
                            cdt_sale_exmpt.form_id_cr
                            
                            AND sl_exmp.sl_exmp_hs_code =
                            cdt_sale_exmpt.diff_hs_code_cr
                            
                            AND sl_exmp.uom_id = cdt_sale_exmpt.uom_id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT
                                        
                                         nvl(SUM(abs(p.diff_qty)), 0) diff_qty_cr,
                                          
                                          nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
                                          
                                          replace(p.hs_code, '.', '') diff_hs_code_cr,
                                          
                                          Z.SALE_UOM_ID UOM_ID,
                                          
                                          p.form_id form_id_cr
                                        
                                         FROM IRIS_STRV.form_dcn_details p
                                         inner join IRIS_STRV.SA_VAT_UOM_MAPPING 
                                          Z ON (INSTR(',' || z.other_uom_id || ',', ',' || p.measurement_code || ',') > 0)
                                        
                                   WHERE
                                        
                                     p.org_id = 1
                                        
                                     AND p.doc_type_id = 10
                                        
                                     AND p.annexure_id = 3
                                        
                                     AND p.tax_type_id = 1
                                        
                                     AND p.form_id = P_FORM_ID
                                        
                                     AND p.rate_id IN (21,
                                                       131,
                                                       266,
                                                       269,
                                                       280,
                                                       308,
                                                       654,
                                                       727,
                                                       1028)
                                        
                                         GROUP BY replace(p.hs_code, '.', ''),
                                                   Z.SALE_UOM_ID,                                                 
                                                   form_id
                                        
                                        ) cdt_sale_zero
                         ON (sl_zero.form_id_sl_zero =
                            cdt_sale_zero.form_id_cr
                            
                            AND sl_zero.sl_zero_hs_code =
                            cdt_sale_zero.diff_hs_code_cr
                            
                            AND sl_zero.uom_id = cdt_sale_zero.uom_id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT nvl(SUM(abs(p.diff_qty)), 0) diff_qty_dr,
                                                nvl(SUM(abs(p.diff_valueexstax)),
                                                    0) diff_value_dr,
                                                replace(p.hs_code, '.', '') diff_hs_code_dbt,
                                                Z.SALE_UOM_ID uom_id,
                                                form_id form_id_dbt
                                          FROM IRIS_STRV.form_dcn_details p
                                         inner join IRIS_STRV.SA_VAT_UOM_MAPPING 
                                          Z ON (INSTR(',' || z.other_uom_id || ',', ',' || p.measurement_code || ',') > 0)
                                        
                                         WHERE p.org_id = 1
                                           AND p.doc_type_id = 9
                                           AND p.annexure_id = 3
                                           AND p.tax_type_id = 3
                                           AND p.form_id = P_FORM_ID
                                           AND p.rate_id NOT IN (21,
                                                                 28,
                                                                 131,
                                                                 133,
                                                                 266,
                                                                 269,
                                                                 280,
                                                                 308,
                                                                 654,
                                                                 727,
                                                                 1028)
                                         GROUP BY replace(p.hs_code, '.', ''),
                                                   z.sale_uom_id,
                                                   p.form_id) dbt_sale_excl_exmp
                         ON (sl_excl_ex.form_id_sl_excl_ex =
                            dbt_sale_excl_exmp.form_id_dbt AND
                            sl_excl_ex.sl_excl_ex_hs_code =
                            dbt_sale_excl_exmp.diff_hs_code_dbt AND
                            sl_excl_ex.uom_id = dbt_sale_excl_exmp.uom_id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT nvl(SUM(abs(p.diff_qty)), 0) diff_qty_dr,
                                                nvl(SUM(abs(p.diff_valueexstax)),
                                                    0) diff_value_dr,
                                                replace(p.hs_code, '.', '') diff_hs_code_dbt,
                                                Z.SALE_UOM_ID uom_id,
                                                form_id form_id_dbt
                                          FROM IRIS_STRV.form_dcn_details p
                                         inner join IRIS_STRV.SA_VAT_UOM_MAPPING 
                                          Z ON (INSTR(',' || z.other_uom_id || ',', ',' || p.measurement_code || ',') > 0)
                                         WHERE p.org_id = 1
                                           AND p.doc_type_id = 9
                                           AND p.annexure_id = 3
                                           AND p.tax_type_id = 3
                                           AND p.form_id = P_FORM_ID
                                           AND p.rate_id IN (28, 133)
                                        
                                         GROUP BY replace(p.hs_code, '.', ''),
                                                   Z.SALE_UOM_ID,
                                                   p.form_id) dbt_sale_exmp
                         ON (sl_exmp.form_id_sl_exmp =
                            dbt_sale_exmp.form_id_dbt AND
                            sl_exmp.sl_exmp_hs_code =
                            dbt_sale_exmp.diff_hs_code_dbt AND
                            sl_exmp.uom_id = dbt_sale_exmp.uom_id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT nvl(SUM(abs(p.diff_qty)), 0) diff_qty_dr,
                                                nvl(SUM(abs(p.diff_valueexstax)),
                                                    0) diff_value_dr,
                                                replace(p.hs_code, '.', '') diff_hs_code_dbt,
                                                z.SALE_UOM_ID uom_id,
                                                form_id form_id_dbt
                                        
                                          FROM IRIS_STRV.form_dcn_details p
                                         inner join IRIS_STRV.SA_VAT_UOM_MAPPING 
                                          Z ON (INSTR(',' || z.other_uom_id || ',', ',' || p.measurement_code || ',') > 0)
                                         WHERE p.org_id = 1
                                           AND p.doc_type_id = 9
                                           AND p.annexure_id = 3
                                           AND p.tax_type_id = 3
                                           AND p.form_id = P_FORM_ID
                                           AND p.rate_id IN (21,
                                                             131,
                                                             266,
                                                             269,
                                                             280,
                                                             308,
                                                             654,
                                                             727,
                                                             1028)
                                         GROUP BY replace(p.hs_code, '.', ''),
                                                   z.SALE_UOM_ID,
                                                   p.form_id) dbt_sale_zero
                         ON (sl_zero.form_id_sl_zero =
                            dbt_sale_zero.form_id_dbt AND
                            sl_zero.sl_zero_hs_code =
                            dbt_sale_zero.diff_hs_code_dbt AND
                            sl_zero.uom_id = dbt_sale_zero.uom_id)
                     
                       FULL OUTER JOIN (
                                        
                                        SELECT nvl(SUM(s.qty), 0) exp_qty,
                                                nvl(SUM(s.gd_value), 0) exp_value,
                                                replace(s.hs_code, '.', '') exp_hs_code,
                                                U.UOM_ID,
                                                s.form_id form_id_exp
                                          FROM IRIS_STRV.form_export_details s
                                         inner join IRIS_STRV.sa_uom_hscode h
                                            on replace(s.hs_code, '.', '') = replace(h.item_desc_code, '.', '')
                                         inner join IRIS_STRV.SA_VAT_UOM U ON U.UOM_ID = H.UOM_ID
                                        
                                         WHERE 1 = 1 --org_id = 1
                                              
                                           AND s.form_id = P_FORM_ID
                                           AND u.category = 3
                                           AND u.isactive = 1
                                           AND u.is_alternative = 0
                                           
                                         GROUP BY replace(s.hs_code, '.', ''),
                                                   u.UOM_ID,
                                                   s.form_id   ) sl_export
                         ON (pur.form_id_pur = sl_export.form_id_exp AND
                            pur.pur_hs_code = sl_export.exp_hs_code AND
                            pur.uom_id = sl_export.uom_id)
                            
                     
                      GROUP BY coalesce(pur.form_id_pur,
                                         --pur_Unreg.form_id_pur,
                                         imp.form_id_imp,
                                         cdt_pur.form_id_cr,
                                         dbt_pur.form_id_dbt,
                                         sl_excl_ex.form_id_sl_excl_ex,
                                         sl_exmp.form_id_sl_exmp,
                                         sl_zero.form_id_sl_zero,
                                         sl_export.form_id_exp,
                                         cdt_sale_excl_ex.form_id_cr,
                                         cdt_sale_exmpt.form_id_cr,
                                         cdt_sale_zero.form_id_cr,
                                         dbt_sale_excl_exmp.form_id_dbt,
                                         dbt_sale_exmp.form_id_dbt,
                                         dbt_sale_zero.form_id_dbt
                                         ),
                                
                                coalesce(pur.pur_hs_code,
                                         --pur_unreg.pur_hs_code,
                                         imp.imp_hs_code,
                                         cdt_pur.diff_hs_code_cr,
                                         dbt_pur.diff_hs_code_dbt,
                                         sl_excl_ex.sl_excl_ex_hs_code,
                                         sl_exmp.sl_exmp_hs_code,
                                         sl_zero.sl_zero_hs_code,
                                         sl_export.exp_hs_code,
                                         cdt_sale_excl_ex.diff_hs_code_cr,
                                         cdt_sale_exmpt.diff_hs_code_cr,
                                         cdt_sale_zero.diff_hs_code_cr,
                                         dbt_sale_excl_exmp.diff_hs_code_dbt,
                                         dbt_sale_exmp.diff_hs_code_dbt,
                                         dbt_sale_zero.diff_hs_code_dbt),
                                coalesce(pur.uom_id,
                                         --pur_Unreg.uom_id,
                                         imp.uom_id,
                                         cdt_pur.uom_id,
                                         dbt_pur.uom_id,
                                         sl_excl_ex.uom_id,
                                         sl_exmp.uom_id,
                                         sl_zero.uom_id,
                                         sl_export.uom_id,
                                         cdt_sale_excl_ex.uom_id,
                                         cdt_sale_exmpt.uom_id,
                                         cdt_sale_zero.uom_id,
                                         dbt_sale_excl_exmp.uom_id,
                                         dbt_sale_exmp.uom_id,
                                         dbt_sale_zero.uom_id)) z
             
              INNER JOIN IRIS_STRV.sa_vat_item_desc_code r
                 ON (replace(z.hs_code, '.', '') =
                    replace(r.item_desc_code, '.', '') AND
                    r.end_date IS NULL AND r.annexure_id = 3 AND
                    r.org_id = 1 AND r.item_desc_code NOT LIKE '98%')
      ) b
      ON (a.form_id = b.form_id AND a.hs_code = b.hs_code AND a.item_type = b.item_desc_id AND a.uom_id = b.uom_id)
      WHEN MATCHED THEN
        UPDATE
           SET a.purchase_quantity_period = NVL(b.pur_qty, 0),
               a.purchase_value_period    = NVL(b.pur_value, 0),
               a.sale_value_ds_period     = NVL(b.sl_excl_ex_value, 0),
               a.sale_quantity_ds_period  = NVL(b.sl_excl_ex_qty, 0),
               a.sale_value_exm_period    = NVL(b.sl_exmpt_value, 0),
               a.sale_quantity_exm_period = NVL(b.sl_exmpt_qty, 0),
               a.sale_value_dze_period    = NVL(b.sl_zero_value, 0),
               a.sale_quantity_dze_period = NVL(b.sl_zero_qty, 0),
               
               a.closing_quantity         =
               ((nvl(a.opening_quantity, 0) + nvl(b.pur_qty, 0)) -
               (nvl(b.sl_excl_ex_qty, 0) + nvl(b.sl_exmpt_qty, 0) +nvl(b.sl_zero_qty, 0))),
               -------Used for closing value auto-calculation
               a.closing_value           = 
               case when to_number(IRIS.app_options.get_option('ANNEX_J_H1_OPENING')) >= to_number(v_tax_period)
                 then a.closing_value 
               else
                 ((NVL(a.opening_value,0) + NVL(b.pur_value , 0)) - 
                  (NVL(b.sl_excl_ex_value, 0) + NVL(b.sl_exmpt_value, 0) + NVL(b.sl_zero_value, 0)))
               end,
               -------Used for closing value auto-calculation              
               a.remarks                  = 'Data updated as per sale, import, purchase and exports having records already exists.'
      WHEN NOT MATCHED THEN
        INSERT
          (a.form_id,
           a.hs_code,
           a.item_code,
           a.uom_id,
           a.rate_id,
           a.cat_id,
           a.item_type,
           a.item_desc,
           a.rate_value,
           a.case_status_code,
           a.purchase_value_period,
           a.purchase_quantity_period,
           a.sale_value_ds_period,
           a.sale_quantity_ds_period,
           a.sale_value_exm_period,
           a.sale_quantity_exm_period,
           a.sale_value_dze_period,
           a.sale_quantity_dze_period,
           a.closing_quantity,
           a.closing_value,
           a.medium_code,
           a.file_id,
           a.isfromprevious,
           a.inserted_by,
           a.inserted_date,
           a.updated_by,
           a.updated_date,
           a.case_stage_code,
           a.isactive,
           a.rec_status,
           a.prev_prm_id,
           a.remarks,
           a.stock_source,
           a.stock_status,
           a.org_id)
        VALUES
          (b.form_id,
           b.hs_code,
           b.hs_code,
           b.uom_id,
           NULL,
           NULL,
           b.item_desc_id,
           b.item_desc,
           NULL,
           2,
           NVL(b.pur_value, 0),
           NVL(b.pur_qty, 0),
           NVL(b.sl_excl_ex_value, 0),
           NVL(b.sl_excl_ex_qty, 0),
           NVL(b.sl_exmpt_value, 0),
           NVL(b.sl_exmpt_qty, 0),
           NVL(b.sl_zero_value, 0),
           NVL(b.sl_zero_qty, 0),
           ((0 + nvl(b.pur_qty, 0)) -
           (nvl(b.sl_excl_ex_qty, 0) + nvl(b.sl_exmpt_qty, 0) + nvl(b.sl_zero_qty, 0))),
           -------Used for closing value auto-calculation
           case when to_number(IRIS.app_options.get_option('ANNEX_J_H1_OPENING')) >= to_number(v_tax_period)
           then
           ((0 + NVL(b.pur_value , 0)) - 
           (NVL(b.sl_excl_ex_value, 0) + NVL(b.sl_exmpt_value, 0) + NVL(b.sl_zero_value, 0)))
           end,
           -------Used for closing value auto-calculation
           NULL,
           NULL,
           NULL,
           v_registration_no,
           sysdate,
           NULL,
           NULL,
           1,
           1,
           0,
           NULL,
           'Data inserted as per sale, import, purchase and exports having records not already exists.',
           NULL,
           NULL,
           1);

              
if to_number(IRIS.app_options.get_option('ANNEX_J_H1_OPENING')) >= to_number(v_tax_period) then
      
  MERGE INTO IRIS_STRV.FORM_PRM1_DETAILS A
    USING (SELECT P_FORM_ID FORM_ID,
                  PR.HS_CODE,
                  pr.UOM_ID,
                  nvl(PR.CLOSING_QUANTITY, 0) OPENING_QUANTITY,
                  nvl(PR.CLOSING_VALUE, 0) OPENING_VALUE
             FROM IRIS_STRV.FORM_PRM1_DETAILS PR
            WHERE PR.FORM_ID = v_prev_transaction_id) B
    ON (A.FORM_ID = B.FORM_ID AND A.HS_CODE = B.HS_CODE AND A.UOM_ID = B.UOM_ID)
    WHEN MATCHED THEN
      UPDATE
         SET A.OPENING_VALUE    = NVL(B.OPENING_VALUE, 0),
             A.OPENING_QUANTITY = NVL(B.OPENING_QUANTITY, 0),
             A.REMARKS          = 'Opening value and opening quantity imported from previous return having record already exists VIA Calculation.';
  
  end if;
  
  UPDATE IRIS_STRV.form_prm1_details p
      SET P.CLOSING_VALUE = NVL(P.OPENING_VALUE,0), P.CLOSING_QUANTITY = NVL(P.OPENING_QUANTITY, 0)
    WHERE form_id = p_form_id
       AND 1=1
       AND NOT EXISTS
     (SELECT 1
              FROM IRIS_STRV.form_sale_invoices f
             WHERE f.form_id = p.form_id
               AND replace(f.hs_code, '.') = replace(p.hs_code, '.')
               AND f.measurement_code = p.uom_id
               AND nvl(f.org_id, 1) = 1
            UNION
            SELECT 1
              FROM IRIS_STRV.form_purchase_invoices g
             WHERE g.form_id = p.form_id
               AND replace(g.hs_code, '.') = replace(p.hs_code, '.')
               AND g.measurement_code = p.uom_id
               AND nvl(g.org_id, 1) In (1)
            UNION
            SELECT 1
              FROM IRIS_STRV.form_gdi_details k
             INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
                ON replace(k.hs_code, '.', '') =
                   replace(h.item_desc_code, '.', '')
             INNER JOIN IRIS_STRV.SA_VAT_UOM U
                ON U.UOM_ID = H.UOM_ID
             WHERE nvl(k.org_id, 1) = 1
               AND k.form_id = P_FORM_ID
               AND U.CATEGORY = 3
               AND U.ISACTIVE = 1
               AND NVL(U.IS_ALTERNATIVE, 0) = 0
               AND replace(p.hs_code, '.', '') = replace(k.hs_code, '.', '')
            
            UNION
            SELECT 1
              FROM IRIS_STRV.form_export_details i
             INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
                ON replace(i.hs_code, '.', '') =
                   replace(h.item_desc_code, '.', '')
             INNER JOIN IRIS_STRV.SA_VAT_UOM U
                ON U.UOM_ID = H.UOM_ID
             WHERE nvl(i.org_id, 1) = 1
               AND i.form_id = P_FORM_ID
               AND U.CATEGORY = 3
               AND U.ISACTIVE = 1
               AND NVL(U.IS_ALTERNATIVE, 0) = 0
               AND replace(p.hs_code, '.', '') = replace(i.hs_code, '.', '')
            UNION
            SELECT 1
              FROM IRIS_STRV.form_dcn_details j
             WHERE j.form_id = p.form_id
               AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
               AND j.measurement_code = p.uom_id
               AND nvl(j.org_id, 1) = 1);
    
    COMMIT;
      
  
  EXCEPTION
    WHEN OTHERS THEN
      IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || ', ERROR-' ||
                                   SQLERRM,
                                   'SYSTEM',
                                   'ST_RTN_CALCULATION.CALCULATE_ANNEX_H1');
      ROLLBACK;
    
  end CALCULATE_ANNEX_H1;


/*
PROCEDURE calculate_annex_h1 (

p_form_id NUMBER

) AS

v_prev_transaction_id NUMBER;
v_registration_no VARCHAR2(20);
v_tax_period VARCHAR2(6);
v_period_start_date date;

BEGIN
---Delete those records in current return which are newly inserted rec_status "0" with no sales,import,export available

--DELETE FROM IRIS_STRV.form_prm1_details p
--WHERE form_id = p_form_id
--AND NOT EXISTS
--(SELECT 1
--FROM IRIS_STRV.form_sale_invoices f
--WHERE f.form_id = p.form_id
--AND replace(f.hs_code, '.') = replace(p.hs_code, '.')
--AND f.measurement_code = p.uom_id
--AND nvl(f.org_id, 1) = 1
--UNION
--SELECT 1
--FROM IRIS_STRV.form_purchase_invoices g
--WHERE g.form_id = p.form_id
--AND replace(g.hs_code, '.') = replace(p.hs_code, '.')
--AND g.measurement_code = p.uom_id
--AND nvl(g.org_id, 1) = 1
--UNION
--SELECT 1
--FROM IRIS_STRV.form_gdi_details k
--INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
--ON replace(k.hs_code, '.', '') =
--replace(h.item_desc_code, '.', '')
--INNER JOIN IRIS_STRV.SA_VAT_UOM U
--ON U.UOM_ID = H.UOM_ID
--WHERE nvl(k.org_id, 1) = 1
--AND k.form_id = P_FORM_ID
--AND U.CATEGORY = 3
--AND U.ISACTIVE = 1
--AND NVL(U.IS_ALTERNATIVE, 0) = 0
--AND replace(p.hs_code, '.', '') = replace(k.hs_code, '.', '')
--
--UNION
--SELECT 1
--FROM IRIS_STRV.form_export_details i
--INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
--ON replace(i.hs_code, '.', '') =
--replace(h.item_desc_code, '.', '')
--INNER JOIN IRIS_STRV.SA_VAT_UOM U
--ON U.UOM_ID = H.UOM_ID
--WHERE nvl(i.org_id, 1) = 1
--AND i.form_id = P_FORM_ID
--AND U.CATEGORY = 3
--AND U.ISACTIVE = 1
--AND NVL(U.IS_ALTERNATIVE, 0) = 0
--AND replace(p.hs_code, '.', '') = replace(i.hs_code, '.', '')
--UNION
--SELECT 1
--FROM IRIS_STRV.form_dcn_details j
--WHERE j.form_id = p.form_id
--AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
--AND j.measurement_code = p.uom_id
--AND nvl(j.org_id, 1) = 1)
--AND nvl(p.rec_status, 0) = 0;
--
--commit;
--
--SELECT registration_no,
--period_start_date,
--to_char(period_start_date, 'YYYYMM')
--INTO v_registration_no, v_period_start_date, v_tax_period
--FROM IRIS.workflow
--WHERE transaction_id = p_form_id
--AND case_stage_code = 1;
--
-----Get previous transaction_id
--select nvl(max(transaction_id),0)
--into v_prev_transaction_id
--from IRIS.workflow
--where registration_no = v_registration_no
--and task_code in (2171,2172,2192,2193,2175)
--and period_start_date = add_months (v_period_start_date,-1)
--and case_stage_code = 2;
--
------------UPDATE/INSERT OPENING BALANCE,OPENING QUANTITY IN NEW RETURN
--MERGE INTO IRIS_STRV.FORM_PRM1_DETAILS A
--USING
--(SELECT P_FORM_ID FORM_ID,
--PR.HS_CODE,
--PR.ITEM_TYPE,
--PR.item_desc,
--pr.UOM_ID,
--pr.rate_id,
--pr.cat_id,
--pr.rate_value,
--nvl(PR.CLOSING_QUANTITY,0) OPENING_QUANTITY,
--nvl(PR.CLOSING_VALUE,0) OPENING_VALUE
--FROM IRIS_STRV.FORM_PRM1_DETAILS PR
--WHERE PR.FORM_ID = v_prev_transaction_id) B
--ON (A.FORM_ID = B.FORM_ID
--AND A.HS_CODE = B.HS_CODE
--AND A.ITEM_TYPE = B.ITEM_TYPE
--AND A.UOM_ID = B.UOM_ID)
--WHEN MATCHED THEN UPDATE SET A.OPENING_VALUE = nvl(B.OPENING_VALUE,0),
--A.OPENING_QUANTITY = nvl(B.OPENING_QUANTITY,0),
--A.CLOSING_QUANTITY = NVL(B.OPENING_QUANTITY, 0),
--A.REMARKS = 'Opening value and opening quantity imported from previous return having record already exists via Calculation.'
--WHEN NOT MATCHED THEN
--INSERT (
--a.form_id,
--a.hs_code,
--a.item_code,
--a.uom_id,
--a.rate_id,
--a.cat_id,
--a.item_type,
--a.item_desc,
--a.rate_value,
--a.case_status_code,
--a.opening_value,
--a.opening_quantity,
--a.purchase_value_period,
--a.purchase_quantity_period,
--a.sale_value_ds_period,
--a.sale_quantity_ds_period,
--a.sale_value_exm_period,
--a.sale_quantity_exm_period,
--a.sale_value_dze_period,
--a.sale_quantity_dze_period,
--a.closing_quantity,
--a.medium_code,
--a.file_id,
--a.isfromprevious,
--a.inserted_by,
--a.inserted_date,
--a.updated_by,
--a.updated_date,
--a.case_stage_code,
--a.isactive,
--a.rec_status,
--a.prev_prm_id,
--a.remarks,
--a.stock_source,
--a.stock_status,
--a.org_id )
--VALUES
--( b.form_id,
--b.hs_code,
--b.hs_code,
--b.uom_id,
--b.rate_id,
--b.cat_id,
--b.item_type,
--b.item_desc,
--b.rate_value,
--2,
--nvl(b.opening_value,0),
--nvl(b.opening_quantity,0),
--null,
--null,
--null,
--null,
--null,
--null,
--null,
--null,
--nvl(b.opening_quantity,0),
--NULL,
--NULL,
--NULL,
--v_registration_no,
--sysdate,
--NULL,
--NULL,
--1,
--1,
--1,
--NULL,
--'Data inserted from previous return VIA Calculation.',
--NULL,
--NULL,
--1);
--
--commit;

DELETE FROM IRIS_STRV.form_prm1_details p
     WHERE form_id = p_form_id
     AND (NVL(OPENING_VALUE,0)=0 Or NVL(CLOSING_VALUE,0)=0)
     AND NOT EXISTS
     (SELECT 1
              FROM IRIS_STRV.form_sale_invoices f
             WHERE f.form_id = p.form_id
               AND replace(f.hs_code, '.') = replace(p.hs_code, '.')
               AND f.measurement_code = p.uom_id
               AND nvl(f.org_id, 1) = 1
            UNION
            SELECT 1
              FROM IRIS_STRV.form_purchase_invoices g
             WHERE g.form_id = p.form_id
               AND replace(g.hs_code, '.') = replace(p.hs_code, '.')
               AND g.measurement_code = p.uom_id
               AND nvl(g.org_id, 1) In (1)
            UNION
            SELECT 1
              FROM IRIS_STRV.form_gdi_details k
             INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
                ON replace(k.hs_code, '.', '') =
                   replace(h.item_desc_code, '.', '')
             INNER JOIN IRIS_STRV.SA_VAT_UOM U
                ON U.UOM_ID = H.UOM_ID
             WHERE nvl(k.org_id, 1) = 1
               AND k.form_id = P_FORM_ID
               AND U.CATEGORY = 3
               AND U.ISACTIVE = 1
               AND NVL(U.IS_ALTERNATIVE, 0) = 0
               AND replace(p.hs_code, '.', '') = replace(k.hs_code, '.', '')
            
            UNION
            SELECT 1
              FROM IRIS_STRV.form_export_details i
             INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
                ON replace(i.hs_code, '.', '') =
                   replace(h.item_desc_code, '.', '')
             INNER JOIN IRIS_STRV.SA_VAT_UOM U
                ON U.UOM_ID = H.UOM_ID
             WHERE nvl(i.org_id, 1) = 1
               AND i.form_id = P_FORM_ID
               AND U.CATEGORY = 3
               AND U.ISACTIVE = 1
               AND NVL(U.IS_ALTERNATIVE, 0) = 0
               AND replace(p.hs_code, '.', '') = replace(i.hs_code, '.', '')
            UNION 
            SELECT 1
              FROM IRIS_STRV.form_dcn_details j
             WHERE j.form_id = p.form_id
               AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
               AND j.measurement_code = p.uom_id
               AND nvl(j.org_id, 1) = 1)
       AND nvl(p.rec_status, 0) = 0;
  
    COMMIT;
    
    ---Update those records in current return which are previoulsy inserted rec_status "1" with no sales,import,export available
    
    -----SALE WITHOUT ZERO RATED AND INCLUDING CREDIT/DEBIT NOTE
    UPDATE IRIS_STRV.form_prm1_details p
     SET P.SALE_VALUE_DS_PERIOD = 0,
         P.SALE_QUANTITY_DS_PERIOD = 0,
         P.SALE_VALUE_EXM_PERIOD = 0,
         P.SALE_QUANTITY_EXM_PERIOD = 0   
     WHERE form_id = p_form_id
      -- AND nvl(p.rec_status, 0) = 1
       AND NOT EXISTS
        (SELECT 1
              FROM IRIS_STRV.form_sale_invoices f
             WHERE f.form_id = p.form_id
               AND replace(f.hs_code, '.') = replace(p.hs_code, '.')
               AND f.measurement_code = p.uom_id
               AND nvl(f.org_id, 1) = 1
          UNION ALL     
          SELECT 1
                 FROM IRIS_STRV.form_dcn_details j
                WHERE j.form_id = p.form_id
                  AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
                  AND j.measurement_code = p.uom_id
                  AND nvl(j.org_id, 1) = 1       
         );
     -----SALE WITH ZERO RATED AND INCLUDING CREDIT/DEBIT NOTE AND EXPORT   
     UPDATE IRIS_STRV.form_prm1_details p
     SET P.SALE_VALUE_DZE_PERIOD = 0,
         P.SALE_QUANTITY_DZE_PERIOD = 0   
     WHERE form_id = p_form_id
       --AND nvl(p.rec_status, 0) = 1
       AND NOT EXISTS
        (SELECT 1
              FROM IRIS_STRV.form_sale_invoices f
             WHERE f.form_id = p.form_id
               AND replace(f.hs_code, '.') = replace(p.hs_code, '.')
               AND f.measurement_code = p.uom_id
               AND nvl(f.org_id, 1) = 1
          UNION ALL    
          SELECT 1
                 FROM IRIS_STRV.form_dcn_details j
                WHERE j.form_id = p.form_id
                  AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
                  AND j.measurement_code = p.uom_id
                  AND nvl(j.org_id, 1) = 1
          UNION ALL
          SELECT 1
                 FROM IRIS_STRV.form_export_details i
                INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
                   ON replace(i.hs_code, '.', '') =
                      replace(h.item_desc_code, '.', '')
                INNER JOIN IRIS_STRV.SA_VAT_UOM U
                   ON U.UOM_ID = H.UOM_ID
                WHERE nvl(i.org_id, 1) = 1
                  AND i.form_id = P_FORM_ID
                  AND U.CATEGORY = 3
                  AND U.ISACTIVE = 1
                  AND NVL(U.IS_ALTERNATIVE, 0) = 0
                  AND replace(p.hs_code, '.', '') = replace(i.hs_code, '.', '')               
         );
       -----PURCHASE WITH CREDIT/DEBIT AND IMPORT
       UPDATE IRIS_STRV.form_prm1_details p
          SET P.PURCHASE_VALUE_PERIOD = 0,
              P.PURCHASE_QUANTITY_PERIOD = 0
        WHERE form_id = p_form_id
          --AND nvl(p.rec_status, 0) = 1
          AND NOT EXISTS
           (SELECT 1
              FROM IRIS_STRV.form_purchase_invoices g
             WHERE g.form_id = p.form_id
               AND replace(g.hs_code, '.') = replace(p.hs_code, '.')
               AND g.measurement_code = p.uom_id
               AND nvl(g.org_id, 1) = 1
           UNION ALL   
            SELECT 1
                 FROM IRIS_STRV.form_dcn_details j
                WHERE j.form_id = p.form_id
                  AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
                  AND j.measurement_code = p.uom_id
                  AND nvl(j.org_id, 1) = 1
           UNION ALL
           SELECT 1
              FROM IRIS_STRV.form_gdi_details k
             INNER JOIN IRIS_STRV.SA_UOM_HSCODE H
                ON replace(k.hs_code, '.', '') = replace(h.item_desc_code, '.', '')
             INNER JOIN IRIS_STRV.SA_VAT_UOM U
                ON U.UOM_ID = H.UOM_ID
             WHERE nvl(k.org_id, 1) = 1
               AND k.form_id = P_FORM_ID
               AND U.CATEGORY = 3
               AND U.ISACTIVE = 1
               AND NVL(U.IS_ALTERNATIVE, 0) = 0
               AND replace(p.hs_code, '.', '') = replace(k.hs_code, '.', '')       
           );
  
    COMMIT;
  
    SELECT registration_no,
           period_start_date,
           to_char(period_start_date, 'YYYYMM')
      INTO v_registration_no, v_period_start_date, v_tax_period
      FROM IRIS.workflow
     WHERE transaction_id = p_form_id
       AND case_stage_code = 1;
  
    ---Get previous transaction_id    
    select nvl(max(transaction_id), 0)
      into v_prev_transaction_id
      from IRIS.workflow
     where registration_no = v_registration_no
       and task_code in (2171, 2172, 2192, 2193, 2175)
       and period_start_date = add_months(v_period_start_date, -1)
       and case_stage_code = 2;
  
    ----------UPDATE/INSERT OPENING BALANCE,OPENING QUANTITY IN NEW RETURN          
    MERGE INTO IRIS_STRV.FORM_PRM1_DETAILS A
    USING (SELECT P_FORM_ID FORM_ID,
                  PR.HS_CODE,
                  PR.ITEM_TYPE,
                  PR.item_desc,
                  pr.UOM_ID,
                  pr.rate_id,
                  pr.cat_id,
                  pr.rate_value,
                  pr.rate_desc,
                  nvl(PR.CLOSING_QUANTITY, 0) OPENING_QUANTITY,
                  nvl(PR.CLOSING_VALUE, 0) OPENING_VALUE
             FROM IRIS_STRV.FORM_PRM1_DETAILS PR
            WHERE PR.FORM_ID = v_prev_transaction_id) B
    ON (A.FORM_ID = B.FORM_ID AND A.HS_CODE = B.HS_CODE AND A.ITEM_TYPE = B.ITEM_TYPE AND A.UOM_ID = B.UOM_ID)
    WHEN MATCHED THEN
      UPDATE
         SET --A.OPENING_VALUE    = NVL(B.OPENING_VALUE, 0),
            -- A.OPENING_QUANTITY = NVL(B.OPENING_QUANTITY, 0),
             A.CLOSING_QUANTITY = NVL(B.OPENING_QUANTITY, 0),
             A.REMARKS          = 'Opening value and opening quantity imported from previous return having record already exists VIA Calculation.'
    WHEN NOT MATCHED THEN
      INSERT
        (a.form_id,
         a.hs_code,
         a.item_code,
         a.uom_id,
         a.rate_id,
         a.cat_id,
         a.item_type,
         a.item_desc,
         a.rate_value,
         a.case_status_code,
         a.opening_value,
         a.opening_quantity,
         a.purchase_value_period,
         a.purchase_quantity_period,
         a.sale_value_ds_period,
         a.sale_quantity_ds_period,
         a.sale_value_exm_period,
         a.sale_quantity_exm_period,
         a.sale_value_dze_period,
         a.sale_quantity_dze_period,
         a.closing_quantity,
         a.medium_code,
         a.file_id,
         a.isfromprevious,
         a.inserted_by,
         a.inserted_date,
         a.updated_by,
         a.updated_date,
         a.case_stage_code,
         a.isactive,
         a.rec_status,
         a.prev_prm_id,
         a.remarks,
         a.stock_source,
         a.stock_status,
         a.org_id,
         a.import_quantity,
         a.import_value,
         a.export_quantity,
         a.export_value,
         a.total_export_quantity,
         a.is_alternative,
         a.rate_desc)
      VALUES
        (b.form_id,
         b.hs_code,
         b.hs_code,
         b.uom_id,
         b.rate_id,
         b.cat_id,
         b.item_type,
         b.item_desc,
         b.rate_value,
         2,
         NVL(b.opening_value, 0),
         NVL(b.opening_quantity, 0),
         null,
         null,
         null,
         null,
         null,
         null,
         null,
         null,
         NVL(b.opening_quantity, 0),
         NULL,
         NULL,
         NULL,
         v_registration_no,
         sysdate,
         NULL,
         NULL,
         1,
         1,
         1,
         NULL,
         'Data inserted from previous return VIA Calculation.',
         NULL,
         NULL,
         1,
         NULL,
         NULL,
         NULL,
         NULL,
         NULL,
         NULL,
         b.rate_desc);
  
    commit;
    


--Update sale,import,export,purchase of those records which are already exists also insert those records having sale,import,export,purchases exists in current return (not exists in previous return)

MERGE INTO IRIS_STRV.form_prm1_details a
      USING (
             SELECT
z.form_id,
z.pur_qty,
z.pur_value,
z.sl_excl_ex_qty,
z.sl_excl_ex_value,
z.sl_exmpt_qty,
z.sl_exmpt_value,
z.sl_zero_qty,
z.sl_zero_value,
substr(z.hs_code, 1, 4)|| '.'|| substr(z.hs_code, 5) hs_code,
z.uom_id,
r.item_desc_id,
r.item_desc

FROM

(

SELECT

coalesce(pur.form_id_pur,pur_Unreg.form_id_pur, imp.form_id_imp, cdt_pur.form_id_cr, dbt_pur.form_id_dbt, sl_excl_ex.form_id_sl_excl_ex,

sl_exmp.form_id_sl_exmp, sl_zero.form_id_sl_zero, sl_export.form_id_exp, cdt_sale_excl_ex.form_id_cr,

cdt_sale_exmpt.form_id_cr,

cdt_sale_zero.form_id_cr, dbt_sale_excl_exmp.form_id_dbt, dbt_sale_exmp.form_id_dbt, dbt_sale_zero.

form_id_dbt) form_id,

SUM(nvl(imp.imp_qty, 0) +((nvl(pur.pur_qty, 0) +nvl(pur_unreg.pur_qty, 0) + nvl(cdt_pur.diff_qty_cr, 0)) - nvl(dbt_pur.diff_qty_dr, 0))) pur_qty,

SUM(nvl(imp.imp_value, 0) + ((nvl(pur.pur_value, 0) + nvl(pur_Unreg.pur_value, 0) + nvl(cdt_pur.diff_value_cr, 0)) - nvl(dbt_pur.diff_value_dr,

0))) pur_value,

SUM((nvl(sl_excl_ex.sale_qty, 0) + nvl(dbt_sale_excl_exmp.diff_qty_dr, 0)) - nvl(cdt_sale_excl_ex.diff_qty_cr,

0)) sl_excl_ex_qty,

SUM(((nvl(sl_excl_ex.sale_value, 0) + nvl(dbt_sale_excl_exmp.diff_value_dr, 0)) - nvl(cdt_sale_excl_ex.diff_value_cr,

0))) sl_excl_ex_value,

SUM((nvl(sl_exmp.sale_qty, 0) + nvl(dbt_sale_exmp.diff_qty_dr, 0)) - nvl(cdt_sale_exmpt.diff_qty_cr, 0)) sl_exmpt_qty,

SUM(((nvl(sl_exmp.sale_value, 0) + nvl(dbt_sale_exmp.diff_value_dr, 0)) - nvl(cdt_sale_exmpt.diff_value_cr,

0))) sl_exmpt_value,

SUM(((nvl(sl_zero.sale_qty, 0) + nvl(dbt_sale_zero.diff_qty_dr, 0)) - nvl(cdt_sale_zero.diff_qty_cr, 0)) + nvl(

sl_export.exp_qty, 0)) sl_zero_qty,

SUM(((nvl(sl_zero.sale_value, 0) + nvl(dbt_sale_zero.diff_value_dr, 0)) - nvl(cdt_sale_zero.diff_value_cr, 0)) +

nvl(sl_export.exp_value, 0)) sl_zero_value,

coalesce(pur.pur_hs_code, pur_unreg.pur_hs_code,imp.imp_hs_code, cdt_pur.diff_hs_code_cr, dbt_pur.diff_hs_code_dbt, sl_excl_ex.sl_excl_ex_hs_code,

sl_exmp.sl_exmp_hs_code, sl_zero.sl_zero_hs_code, sl_export.exp_hs_code, cdt_sale_excl_ex.diff_hs_code_cr,

cdt_sale_exmpt.diff_hs_code_cr,

cdt_sale_zero.diff_hs_code_cr, dbt_sale_excl_exmp.diff_hs_code_dbt, dbt_sale_exmp.diff_hs_code_dbt,

dbt_sale_zero.diff_hs_code_dbt) hs_code,

coalesce(pur.uom_id,pur_Unreg.uom_id, imp.uom_id, cdt_pur.uom_id, dbt_pur.uom_id, sl_excl_ex.uom_id,

sl_exmp.uom_id, sl_zero.uom_id, sl_export.uom_id, cdt_sale_excl_ex.uom_id,

cdt_sale_exmpt.uom_id,

cdt_sale_zero.uom_id, dbt_sale_excl_exmp.uom_id, dbt_sale_exmp.uom_id,

dbt_sale_zero.uom_id) uom_id



FROM

(

SELECT nvl(SUM(p.qty), 0) pur_qty,
nvl(SUM(p.purchase_value), 0) pur_value,
replace(p.hs_code, '.', '') pur_hs_code,
U.Uom_Id,
p.form_id form_id_pur
FROM IRIS_STRV.form_purchase_invoices p
inner join IRIS_STRV.SA_VAT_UOM U
ON P.MEASUREMENT_CODE = U.UOM_ID
WHERE p.org_id = 1
AND p.form_id = P_FORM_ID
AND p.doc_type_id = 1
AND U.CATEGORY = 3
AND U.ISACTIVE = 1
GROUP BY replace(p.hs_code, '.', ''),
U.Uom_Id,
p.form_id

) pur


Full Outer Join (

SELECT nvl(SUM(p.qty), 0) pur_qty,
nvl(SUM(p.purchase_value), 0) pur_value,
replace(p.hs_code, '.', '') pur_hs_code,
Z.SALE_UOM_ID Uom_Id,
p.form_id form_id_pur
FROM IRIS_STRV.form_purchase_invoices p
inner join

(With Purchase_UOM As (Select *
From Iris_Strv.Sa_vat_Uom
Where Category = 1
and isactive = 1
AND NVL(IS_ALTERNATIVE, 0) = 0)

Select uom.UOM_ID SALE_UOM_ID,
uom.description SALE_UOM_DESC,
pur.UOM_ID PUR_UOM_ID,
pur.DESCRIPTION PUR_UOM_DESC
From Purchase_UOM pur
Join Iris_Strv.Sa_Vat_Uom uom
On (Trim(pur.Description) =Trim(UOM.Description) And Uom.Category = 3 And
uom.isactive = 1)
Where NVL(uom.IS_ALTERNATIVE, 0) = 0) Z ON (P.Measurement_Code = Z.PUR_UOM_ID)
where p.org_id = 1
And p.Splr_Type=2
AND p.form_id = P_FORM_ID

GROUP BY replace(p.hs_code, '.', ''),
Z.SALE_UOM_ID,
z.pur_uom_id,
p.form_id ) Pur_unreg

ON ( pur.form_id_pur = Pur_unreg.form_id_pur AND pur.pur_hs_code = Pur_unreg.pur_hs_code AND pur.uom_id = Pur_unreg.uom_id)

FULL OUTER JOIN (

SELECT

nvl(SUM(imp_quantity), 0) imp_qty,

nvl(SUM(imp_value), 0) imp_value,

replace(hs_code, '.', '') imp_hs_code,

U.Uom_Id,

p.form_id form_id_imp

FROM

IRIS_STRV.form_gdi_details p INNER JOIN IRIS_STRV.SA_UOM_HSCODE H ON replace(p.hs_code,'.','') = replace(h.item_desc_code,'.','')

INNER JOIN IRIS_STRV.SA_VAT_UOM U ON U.UOM_ID = H.UOM_ID



WHERE

org_id = 1

AND form_id = P_FORM_ID

AND U.CATEGORY = 3

AND U.ISACTIVE = 1
AND NVL(U.IS_ALTERNATIVE, 0) = 0

GROUP BY

replace(p.hs_code, '.', ''),U.Uom_Id,

form_id

) imp ON ( pur.form_id_pur = imp.form_id_imp AND pur.pur_hs_code = imp.imp_hs_code AND pur.uom_id = imp.uom_id)

FULL OUTER JOIN (

SELECT

nvl(SUM(abs(p.diff_qty)), 0) diff_qty_cr,

nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,

replace(p.hs_code, '.', '') diff_hs_code_cr,

u.uom_id,

form_id form_id_cr

FROM

IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id



WHERE

p.org_id = 1

AND p.doc_type_id = 10

AND p.annexure_id = 1

AND p.tax_type_id = 3

AND p.form_id = P_FORM_ID

AND U.CATEGORY = 3

AND U.ISACTIVE = 1

GROUP BY

replace(p.hs_code, '.', ''),u.Uom_Id,

form_id

) cdt_pur ON ( pur.form_id_pur = cdt_pur.form_id_cr

AND pur.pur_hs_code = cdt_pur.diff_hs_code_cr

AND pur.uom_id = cdt_pur.uom_id)

FULL OUTER JOIN (

SELECT

nvl(SUM(abs(p.diff_qty)), 0) diff_qty_dr,

nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,

replace(p.hs_code, '.', '') diff_hs_code_dbt,

u.uom_id,

p.form_id form_id_dbt

FROM

IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id



WHERE

p.org_id = 1

AND p.doc_type_id = 9

AND p.annexure_id = 1

AND p.tax_type_id = 1

AND p.form_id = P_FORM_ID

AND U.CATEGORY = 3

AND U.ISACTIVE = 1

GROUP BY

replace(p.hs_code, '.', ''),u.Uom_Id,

p.form_id

) dbt_pur ON ( pur.form_id_pur = dbt_pur.form_id_dbt

AND pur.pur_hs_code = dbt_pur.diff_hs_code_dbt

AND pur.uom_id = cdt_pur.uom_id)

FULL OUTER JOIN (SELECT nvl(SUM(s.quantity), 0) sale_qty,
sum(case
when s.sale_type in (23) then
nvl(s.retail_price, 0)
else
nvl(s.sale_value, 0)
end) sale_value,
replace(s.hs_code, '.', '') sl_excl_ex_hs_code,
u.uom_id,
s.form_id form_id_sl_excl_ex
FROM IRIS_STRV.form_sale_invoices s
inner join IRIS_STRV.sa_vat_uom u
on s.measurement_code = u.uom_id
WHERE s.org_id = 1
AND s.doc_type_id = 4
AND s.form_id = P_FORM_ID
AND s.rate_id NOT IN (21,
28,
131,
133,
266,
269,
280,
308,
654,
727,
1028)
AND U.CATEGORY = 3
AND U.ISACTIVE = 1
GROUP BY replace(s.hs_code, '.', ''),
u.Uom_Id,
s.form_id) sl_excl_ex
ON (pur.form_id_pur = sl_excl_ex.form_id_sl_excl_ex AND
pur.pur_hs_code = sl_excl_ex.sl_excl_ex_hs_code AND
pur.Uom_Id = sl_excl_ex.Uom_Id)


FULL OUTER JOIN (

SELECT

nvl(SUM(s.quantity), 0) sale_qty,

nvl(SUM(s.sale_value), 0) sale_value,

replace(s.hs_code, '.', '') sl_exmp_hs_code,

u.Uom_Id,

s.form_id form_id_sl_exmp

FROM

IRIS_STRV.form_sale_invoices s inner join IRIS_STRV.sa_vat_uom u on s.measurement_code = u.uom_id

WHERE

s.org_id = 1

AND s.doc_type_id = 4

AND s.form_id = P_FORM_ID

AND s.rate_id IN ( 28, 133 )

AND U.CATEGORY = 3

AND U.ISACTIVE = 1

GROUP BY

replace(s.hs_code, '.', ''),u.Uom_Id,

s.form_id

) sl_exmp ON ( pur.form_id_pur = sl_exmp.form_id_sl_exmp

AND pur.pur_hs_code = sl_exmp.sl_exmp_hs_code

AND pur.Uom_Id = sl_exmp.Uom_Id)

FULL OUTER JOIN (

SELECT

nvl(SUM(s.quantity), 0) sale_qty,

nvl(SUM(s.sale_value), 0) sale_value,

replace(s.hs_code, '.', '') sl_zero_hs_code,

u.uom_id,

s.form_id form_id_sl_zero

FROM

IRIS_STRV.form_sale_invoices s inner join IRIS_STRV.sa_vat_uom u on s.measurement_code = u.uom_id



WHERE

s.org_id = 1

AND s.doc_type_id = 4

AND s.form_id = P_FORM_ID

AND s.rate_id IN ( 21, 131, 266, 269, 280,

308, 654, 727, 1028 )

AND U.CATEGORY = 3

AND U.ISACTIVE = 1

GROUP BY

replace(s.hs_code, '.', ''),u.uom_id,

form_id

) sl_zero ON ( pur.form_id_pur = sl_zero.form_id_sl_zero

AND pur.pur_hs_code = sl_zero.sl_zero_hs_code

AND pur.uom_id = sl_zero.uom_id)

FULL OUTER JOIN (

SELECT

nvl(SUM(abs(p.diff_qty)), 0) diff_qty_cr,

nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,

replace(p.hs_code, '.', '') diff_hs_code_cr,

u.uom_id,

p.form_id form_id_cr

FROM

IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id

WHERE

p.org_id = 1

AND p.doc_type_id = 10

AND p.annexure_id = 3

AND p.tax_type_id = 1

AND p.form_id = P_FORM_ID

AND p.rate_id NOT IN ( 21, 28, 131, 133, 266,

269, 280, 308, 654, 727,

1028 )

AND U.CATEGORY = 3

AND U.ISACTIVE = 1

GROUP BY

replace(p.hs_code, '.', ''),u.uom_id,

form_id

) cdt_sale_excl_ex ON ( sl_excl_ex.form_id_sl_excl_ex = cdt_sale_excl_ex.form_id_cr

AND sl_excl_ex.sl_excl_ex_hs_code = cdt_sale_excl_ex.diff_hs_code_cr

AND sl_excl_ex.uom_id = cdt_sale_excl_ex.uom_id)

FULL OUTER JOIN (

SELECT

nvl(SUM(abs(p.diff_qty)), 0) diff_qty_cr,

nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,

replace(p.hs_code, '.', '') diff_hs_code_cr,

u.uom_id,

p.form_id form_id_cr

FROM

IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id

WHERE

p.org_id = 1

AND p.doc_type_id = 10

AND p.annexure_id = 3

AND p.tax_type_id = 1

AND p.form_id = P_FORM_ID

AND p.rate_id IN ( 28, 133 )

AND U.CATEGORY = 3

AND U.ISACTIVE = 1

GROUP BY

replace(p.hs_code, '.', ''),u.uom_id,

form_id

) cdt_sale_exmpt ON ( sl_exmp.form_id_sl_exmp = cdt_sale_exmpt.form_id_cr

AND sl_exmp.sl_exmp_hs_code = cdt_sale_exmpt.diff_hs_code_cr

AND sl_exmp.uom_id = cdt_sale_exmpt.uom_id)

FULL OUTER JOIN (

SELECT

nvl(SUM(abs(p.diff_qty)), 0) diff_qty_cr,

nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,

replace(p.hs_code, '.', '') diff_hs_code_cr,

u.uom_id,

p.form_id form_id_cr

FROM

IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id

WHERE

p.org_id = 1

AND p.doc_type_id = 10

AND p.annexure_id = 3

AND p.tax_type_id = 1

AND p.form_id = P_FORM_ID

AND p.rate_id IN ( 21, 131, 266, 269, 280,

308, 654, 727, 1028 )

AND U.CATEGORY = 3

AND U.ISACTIVE = 1

GROUP BY

replace(p.hs_code, '.', ''),u.uom_id,

form_id

) cdt_sale_zero ON ( sl_zero.form_id_sl_zero = cdt_sale_zero.form_id_cr

AND sl_zero.sl_zero_hs_code = cdt_sale_zero.diff_hs_code_cr

AND sl_zero.uom_id = cdt_sale_zero.uom_id)

FULL OUTER JOIN (

SELECT

nvl(SUM(abs(p.diff_qty)), 0) diff_qty_dr,

nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,

replace(p.hs_code, '.', '') diff_hs_code_dbt,

u.uom_id,

form_id form_id_dbt

FROM

IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id

WHERE

p.org_id = 1

AND p.doc_type_id = 9

AND p.annexure_id = 3

AND p.tax_type_id = 3

AND p.form_id = P_FORM_ID

AND p.rate_id NOT IN ( 21, 28, 131, 133, 266,

269, 280, 308, 654, 727,

1028 )

AND U.CATEGORY = 3

AND U.ISACTIVE = 1

GROUP BY

replace(p.hs_code, '.', ''),u.uom_id,

p.form_id

) dbt_sale_excl_exmp ON ( sl_excl_ex.form_id_sl_excl_ex = dbt_sale_excl_exmp.form_id_dbt

AND sl_excl_ex.sl_excl_ex_hs_code = dbt_sale_excl_exmp.diff_hs_code_dbt

AND sl_excl_ex.uom_id = dbt_sale_excl_exmp.uom_id)

FULL OUTER JOIN (

SELECT

nvl(SUM(abs(p.diff_qty)), 0) diff_qty_dr,

nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,

replace(p.hs_code, '.', '') diff_hs_code_dbt,

u.uom_id,

form_id form_id_dbt

FROM

IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id

WHERE

p.org_id = 1

AND p.doc_type_id = 9

AND p.annexure_id = 3

AND p.tax_type_id = 3

AND p.form_id = P_FORM_ID

AND p.rate_id IN ( 28, 133 )

AND U.CATEGORY = 3

AND U.ISACTIVE = 1

GROUP BY

replace(p.hs_code, '.', ''),u.uom_id,

p.form_id

) dbt_sale_exmp ON ( sl_exmp.form_id_sl_exmp = dbt_sale_exmp.form_id_dbt

AND sl_exmp.sl_exmp_hs_code = dbt_sale_exmp.diff_hs_code_dbt

AND sl_exmp.uom_id = dbt_sale_exmp.uom_id)

FULL OUTER JOIN (

SELECT

nvl(SUM(abs(p.diff_qty)), 0) diff_qty_dr,

nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,

replace(p.hs_code, '.', '') diff_hs_code_dbt,

u.uom_id,

form_id form_id_dbt

FROM

IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id

WHERE

p.org_id = 1

AND p.doc_type_id = 9

AND p.annexure_id = 3

AND p.tax_type_id = 3

AND p.form_id = P_FORM_ID

AND p.rate_id IN ( 21, 131, 266, 269, 280,

308, 654, 727, 1028 )

AND U.CATEGORY = 3

AND U.ISACTIVE = 1

GROUP BY

replace(p.hs_code, '.', ''),u.uom_id,

p.form_id

) dbt_sale_zero ON ( sl_zero.form_id_sl_zero = dbt_sale_zero.form_id_dbt

AND sl_zero.sl_zero_hs_code = dbt_sale_zero.diff_hs_code_dbt

AND sl_zero.uom_id = dbt_sale_zero.uom_id)



FULL OUTER JOIN (

SELECT

nvl(SUM(s.qty), 0) exp_qty,

nvl(SUM(s.gd_value), 0) exp_value,

replace(hs_code, '.', '') exp_hs_code,

u.uom_id,

form_id form_id_exp

FROM

IRIS_STRV.form_export_details s inner join IRIS_STRV.sa_uom_hscode h on replace(s.hs_code,'.','') = replace(h.item_desc_code,'.','')

inner join IRIS_STRV.sa_vat_uom u on u.uom_id = h.uom_id

WHERE

1 = 1--org_id = 1



AND form_id = P_FORM_ID

AND U.CATEGORY = 3

AND U.ISACTIVE = 1
AND NVL(U.IS_ALTERNATIVE, 0) = 0

GROUP BY

replace(hs_code, '.', ''),u.uom_id,

form_id

) sl_export ON ( pur.form_id_pur = sl_export.form_id_exp

AND pur.pur_hs_code = sl_export.exp_hs_code

AND pur.uom_id = sl_export.uom_id )

GROUP BY

coalesce(pur.form_id_pur,pur_Unreg.form_id_pur, imp.form_id_imp, cdt_pur.form_id_cr, dbt_pur.form_id_dbt, sl_excl_ex.form_id_sl_excl_ex,
sl_exmp.form_id_sl_exmp, sl_zero.form_id_sl_zero, sl_export.form_id_exp, cdt_sale_excl_ex.form_id_cr,
cdt_sale_exmpt.form_id_cr,
cdt_sale_zero.form_id_cr, dbt_sale_excl_exmp.form_id_dbt, dbt_sale_exmp.form_id_dbt, dbt_sale_zero.
form_id_dbt) ,

coalesce(pur.pur_hs_code, pur_unreg.pur_hs_code,imp.imp_hs_code, cdt_pur.diff_hs_code_cr, dbt_pur.diff_hs_code_dbt, sl_excl_ex.sl_excl_ex_hs_code,
sl_exmp.sl_exmp_hs_code, sl_zero.sl_zero_hs_code, sl_export.exp_hs_code, cdt_sale_excl_ex.diff_hs_code_cr,
cdt_sale_exmpt.diff_hs_code_cr,
cdt_sale_zero.diff_hs_code_cr, dbt_sale_excl_exmp.diff_hs_code_dbt, dbt_sale_exmp.diff_hs_code_dbt,
dbt_sale_zero.diff_hs_code_dbt) ,
coalesce(pur.uom_id,pur_Unreg.uom_id, imp.uom_id, cdt_pur.uom_id, dbt_pur.uom_id, sl_excl_ex.uom_id,
sl_exmp.uom_id, sl_zero.uom_id, sl_export.uom_id, cdt_sale_excl_ex.uom_id,
cdt_sale_exmpt.uom_id,
cdt_sale_zero.uom_id, dbt_sale_excl_exmp.uom_id, dbt_sale_exmp.uom_id,
dbt_sale_zero.uom_id) 
) z

INNER JOIN IRIS_STRV.sa_vat_item_desc_code r ON ( replace(z.hs_code, '.', '') = replace(r.item_desc_code, '.', '')
AND r.end_date IS NULL
AND r.annexure_id = 3
AND r.org_id = 1
AND r.item_desc_code NOT LIKE '98%' )) b


 ON ( a.form_id = b.form_id
AND a.hs_code = b.hs_code
AND a.item_type = b.item_desc_id
AND a.uom_id = b.uom_id )

WHEN MATCHED THEN UPDATE
SET a.purchase_quantity_period = b.pur_qty,
a.purchase_value_period = b.pur_value,
a.sale_value_ds_period = b.sl_excl_ex_value,
a.sale_quantity_ds_period = b.sl_excl_ex_qty,
a.sale_value_exm_period = b.sl_exmpt_value,
a.sale_quantity_exm_period = b.sl_exmpt_qty,
a.sale_value_dze_period = b.sl_zero_value,
a.sale_quantity_dze_period = b.sl_zero_qty,
a.closing_quantity = ( ( nvl(a.opening_quantity, 0) + nvl(b.pur_qty, 0) ) - ( nvl(b.sl_excl_ex_qty, 0) + nvl(b.sl_exmpt_qty, 0) +
nvl(b.sl_zero_qty, 0) ) ),
a.remarks = 'Data updated as per sale, import, purchase and exports having records already exists.'

WHEN NOT MATCHED THEN
INSERT (

a.form_id,
a.hs_code,
a.item_code,
a.uom_id,
a.rate_id,
a.cat_id,
a.item_type,
a.item_desc,
a.rate_value,
a.case_status_code,
a.opening_value,
a.opening_quantity,
a.purchase_value_period,
a.purchase_quantity_period,
a.sale_value_ds_period,
a.sale_quantity_ds_period,
a.sale_value_exm_period,
a.sale_quantity_exm_period,
a.sale_value_dze_period,
a.sale_quantity_dze_period,
a.closing_quantity,
a.medium_code,
a.file_id,
a.isfromprevious,
a.inserted_by,
a.inserted_date,
a.updated_by,
a.updated_date,
a.case_stage_code,
a.isactive,
a.rec_status,
a.prev_prm_id,
a.remarks,
a.stock_source,
a.stock_status,
a.org_id )

VALUES

( b.form_id,
b.hs_code,
b.hs_code,
b.uom_id,
NULL,
NULL,
b.item_desc_id,
b.item_desc,
NULL,
2,
NULL,
NULL,
b.pur_value,
b.pur_qty,
b.sl_excl_ex_value,
b.sl_excl_ex_qty,
b.sl_exmpt_value,
b.sl_exmpt_qty,
b.sl_zero_value,
b.sl_zero_qty,
( ( 0 + nvl(b.pur_qty, 0) ) - ( nvl(b.sl_excl_ex_qty, 0) + nvl(b.sl_exmpt_qty, 0) + nvl(b.sl_zero_qty, 0) ) ),
NULL,
NULL,
NULL,
v_registration_no,
sysdate,
NULL,
NULL,
1,
1,
0,
NULL,
'Data inserted as per sale, import, purchase and exports having records not already exists.',
NULL,
NULL,
1 );

commit;

EXCEPTION WHEN OTHERS THEN

IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.CALCULATE_ANNEX_H1');

ROLLBACK;



end CALCULATE_ANNEX_H1;
*/

/*PROCEDURE CALCULATE_ANNEX_H1 (P_FORM_ID NUMBER) AS
            V_PREV_TRANSACTION_ID NUMBER;
            v_registration_no VARCHAR2(20);
            v_tax_period varchar2(6);

            BEGIN
            

            Select registration_no,to_char(period_start_date,'YYYYMM') into v_registration_no,v_tax_period
                  from iris.WORKFLOW 
                 where transaction_id = P_FORM_ID AND CASE_STAGE_CODE=1;
          
       

           --"Calculated value 
            --[(a) + (c)] - [(e) + (g) + (i)]"

            --"Calculated quantity
            --[(b) + (d)] - [(f) + (h) + (j)]"
            
            update FORM_PRM1_DETAILS a
            set a.purchase_value_period = null,  
            a.purchase_quantity_period = null,    
            a.sale_value_ds_period = null,    
            a.sale_quantity_ds_period = null,
            a.sale_value_exm_period = null,
            a.sale_quantity_exm_period = null,  
            a.sale_value_dze_period = null,  
            a.sale_quantity_dze_period = null,
            a.closing_quantity = opening_quantity,
           -- a.closing_value = opening_value,
            a.updated_by = v_registration_no, 
            a.updated_date = sysdate
            where form_id = P_FORM_ID;
            
            commit;
                

            MERGE INTO FORM_PRM1_DETAILS X
            USING
            (
                
                SELECT  A.form_prm1_id, A.FORM_ID ,   nVL(a.hs_code,B.HS_CODE) HS_CODE ,     a.item_code,    a.uom_id,    a.cat_id,    a.item_type,    a.item_desc,    a.rate_value,    a.case_status_code,

                A.opening_value,    a.opening_quantity,    a.purchase_value_period,    a.purchase_quantity_period,    a.sale_value_ds_period,    a.sale_quantity_ds_period,

                sale_value_exm_period,    a.sale_quantity_exm_period,    a.sale_value_dze_period,    a.sale_quantity_dze_period,    a.closing_value,    a.closing_quantity,

                medium_code,    a.file_id,    a.isfromprevious,    a.inserted_by,    a.inserted_date,    a.updated_by,    a.updated_date,    a.case_stage_code,

                isactive,    a.rec_status,    a.prev_prm_id,    a.remarks,    a.stock_source,    a.stock_status,    a.org_id,

                b.pur_qty,b.pur_value,B.sl_excl_ex_qty,b.sl_excl_ex_value,b.sl_exmpt_qty,b.sl_exmpt_value,b.sl_zero_qty,b.sl_zero_value

 

            FROM

 

            (

            select

                form_prm1_id,

                    form_id , Replace(hs_code,'.','')  hs_code,     item_code,    uom_id,    cat_id,    item_type,    item_desc,    rate_value,    case_status_code,

                opening_value,    opening_quantity,    purchase_value_period,    purchase_quantity_period,    sale_value_ds_period,    sale_quantity_ds_period,

                sale_value_exm_period,    sale_quantity_exm_period,    sale_value_dze_period,    sale_quantity_dze_period,    closing_value,    closing_quantity,

                medium_code,    file_id,    isfromprevious,    inserted_by,    inserted_date,    updated_by,    updated_date,    case_stage_code,

                isactive,    rec_status,    prev_prm_id,    remarks,    stock_source,    stock_status,    org_id

 

            from form_prm1_details

            where form_id = P_FORM_ID

           ) a

            inner join

            (

                            select   Coalesce(PUR.FORM_ID_PUR,IMP.FORM_ID_IMP,CDT.FORM_ID_CR,DBT.FORM_ID_DBT,sl_excl_ex.FORM_ID_SL_EXCL_EX,sl_exmp.FORM_ID_SL_EXMP,sl_zero.FORM_ID_SL_ZERO,sl_export.FORM_ID_EXP)  FORM_ID,

                            sum(nvl(imp.IMP_QTY,0) + ((nvl(pur.pur_qty,0) + nvl(cdt.diff_qty_cr,0)) - nvl(dbt.diff_qty,0))) pur_qty,

                            sum(nvl(imp.IMP_VALUE,0) + ((nvl(pur.pur_value,0) + nvl(cdt.diff_value_cr,0) ) - nvl(dbt.diff_value,0))) pur_value,

                            sum((nvl(sl_excl_ex.sale_qty,0) + nvl(dbt.diff_qty,0)) - nvl(cdt.diff_qty_cr,0)) sl_excl_ex_qty,

                            sum(((nvl(sl_excl_ex.sale_value,0) + nvl(dbt.diff_value,0) ) - nvl(cdt.diff_value_cr,0))) sl_excl_ex_value,

                            sum((nvl(sl_exmp.sale_qty,0) + nvl(dbt.diff_qty,0)) - nvl(cdt.diff_qty_cr,0)) sl_exmpt_qty,

                            sum(((nvl(sl_exmp.sale_value,0) + nvl(dbt.diff_value,0) ) - nvl(cdt.diff_value_cr,0))) sl_exmpt_value,

                            sum(((nvl(sl_zero.sale_qty,0) + nvl(dbt.diff_qty,0)) - nvl(cdt.diff_qty_cr,0)) + NVL(sl_export.exp_qty,0) ) sl_zero_qty,

                            sum(((nvl(sl_zero.sale_value,0) + nvl(dbt.diff_value,0) ) - nvl(cdt.diff_value_cr,0)) + NVL(sl_export.exp_value,0)) sl_zero_value,

                             Coalesce(PUR.PUR_HS_CODE,IMP.IMP_HS_CODE,CDT.Diff_HS_CODE_cr,DBT.Diff_HS_CODE,sl_excl_ex.sl_excl_ex_HS_CODE,sl_exmp.sl_exmp_HS_CODE,sl_zero.sl_zero_HS_CODE,sl_export.exp_HS_CODE)  HS_CODE

                           

                            FROM

 

            (

            SELECT nvl(sum(qty),0) pur_qty,nvl(sum(PURCHASE_VALUE),0) pur_value,replace(HS_CODE,'.','') PUR_HS_CODE,--TO_CHAR(DOC_DATE,'YYYYMM') PUR_TAX_PERIOD
                        FORM_ID FORM_ID_PUR

            FROM form_purchase_invoices p

            where org_id = 1

            and form_id = P_FORM_ID

            and doc_type_id = 1

            GROUP BY replace(HS_CODE,'.',''),FORM_ID  --TO_CHAR(DOC_DATE,'YYYYMM'),

            ) PUR

 

            FULL OUTER JOIN

 

            (

            SELECT nvl(sum(imp_quantity),0) IMP_QTY,nvl(sum(imp_value),0) IMP_VALUE,replace(HS_CODE,'.','') IMP_HS_CODE,FORM_ID FORM_ID_IMP

            FROM form_gdi_details p

            where org_id = 1

            and form_id = P_FORM_ID

            GROUP BY replace(HS_CODE,'.',''),FORM_ID

            ) IMP

 

            ON  (PUR.FORM_ID_PUR = IMP.FORM_ID_IMP AND pur.PUR_HS_CODE = imp.IMP_HS_CODE)

 

            FULL OUTER JOIN

            (

            SELECT nvl(sum(abs(DIFF_QTY)),0) diff_qty_cr,nvl(sum(abs(DIFF_VALUEEXSTAX)),0) diff_value_cr,replace(HS_CODE,'.','') Diff_HS_CODE_cr,TO_CHAR(DOC_DATE,'YYYYMM') Diff_TAX_PERIOD_cr,FORM_ID FORM_ID_CR

            FROM form_dcn_details p

            where org_id = 1

            and doc_type_id = 10

            and form_id = P_FORM_ID

            GROUP BY replace(HS_CODE,'.',''),TO_CHAR(DOC_DATE,'YYYYMM'),FORM_ID

            ) cdt

 

            ON  (PUR.FORM_ID_PUR = CDT.FORM_ID_CR AND pur.PUR_HS_CODE = CDT.Diff_HS_CODE_cr)

 

            FULL OUTER JOIN

 

            (

            SELECT nvl(sum(abs(DIFF_QTY)),0) diff_qty,nvl(sum(abs(DIFF_VALUEEXSTAX)),0) diff_value,replace(HS_CODE,'.','') Diff_HS_CODE,TO_CHAR(DOC_DATE,'YYYYMM') Diff_TAX_PERIOD,FORM_ID FORM_ID_DBT

            FROM form_dcn_details p

            where org_id = 1

            and doc_type_id = 9

            and form_id = P_FORM_ID

            GROUP BY replace(HS_CODE,'.',''),TO_CHAR(DOC_DATE,'YYYYMM'),FORM_ID

            ) dbt

 

            ON  (PUR.FORM_ID_PUR = DBT.FORM_ID_DBT AND pur.PUR_HS_CODE = DBT.Diff_HS_CODE)

 

            FULL OUTER JOIN

 

            (

            SELECT nvl(sum(s.quantity),0) sale_qty,nvl(sum(s.sale_value),0) sale_value,replace(HS_CODE,'.','') sl_excl_ex_HS_CODE,TO_CHAR(DOC_DATE,'YYYYMM') Sale_TAX_PERIOD,FORM_ID FORM_ID_SL_EXCL_EX

            FROM form_sale_invoices s

            where org_id = 1

            and doc_type_id = 4

            and form_id = P_FORM_ID

            and rate_id not in (21,28,131,133,266,269,280,308,654,727,1028)

            GROUP BY replace(HS_CODE,'.',''),TO_CHAR(DOC_DATE,'YYYYMM'),FORM_ID

            ) sl_excl_ex

 

            ON  (PUR.FORM_ID_PUR = sl_excl_ex.FORM_ID_SL_EXCL_EX AND pur.PUR_HS_CODE = sl_excl_ex.sl_excl_ex_HS_CODE)

 

            FULL OUTER JOIN

 

            (

            SELECT nvl(sum(s.quantity),0) sale_qty,nvl(sum(s.sale_value),0) sale_value,replace(HS_CODE,'.','') sl_exmp_HS_CODE,TO_CHAR(DOC_DATE,'YYYYMM') Sale_TAX_PERIOD,FORM_ID FORM_ID_SL_EXMP

            FROM form_sale_invoices s

            where org_id = 1

            and doc_type_id = 4

            and form_id = P_FORM_ID

            and rate_id in (28,133)

            GROUP BY replace(HS_CODE,'.',''),TO_CHAR(DOC_DATE,'YYYYMM'),FORM_ID

            ) sl_exmp

 

            ON  (PUR.FORM_ID_PUR = sl_exmp.FORM_ID_SL_EXMP AND pur.PUR_HS_CODE = sl_exmp.sl_exmp_HS_CODE)

 

            FULL OUTER JOIN

 

            (

            SELECT nvl(sum(s.quantity),0) sale_qty,nvl(sum(s.sale_value),0) sale_value,replace(HS_CODE,'.','') sl_zero_HS_CODE,TO_CHAR(DOC_DATE,'YYYYMM') Sale_TAX_PERIOD,FORM_ID FORM_ID_SL_ZERO

            FROM form_sale_invoices s

            where org_id = 1

            and doc_type_id = 4

            and form_id = P_FORM_ID

            and rate_id in (21,131,266,269,280,308,654,727,1028)

            GROUP BY replace(HS_CODE,'.',''),TO_CHAR(DOC_DATE,'YYYYMM'),FORM_ID

            ) sl_zero

 

            ON  (PUR.FORM_ID_PUR = sl_zero.FORM_ID_SL_ZERO AND pur.PUR_HS_CODE = sl_zero.sl_zero_HS_CODE)
            
            FULL OUTER JOIN 
            
            

            (SELECT nvl(sum(s.QTY),0) exp_qty,nvl(sum(s.GD_VALUE),0) exp_value,replace(HS_CODE,'.','') exp_HS_CODE,TO_CHAR(GD_DATE,'YYYYMM') exp_tax_period,FORM_ID FORM_ID_EXP

            FROM iris_Strv.form_Export_details s

            where  1=1--org_id = 1

            and form_id = P_FORM_ID

            GROUP BY replace(HS_CODE,'.',''),TO_CHAR(GD_DATE,'YYYYMM'),FORM_ID
            
            ) sl_export
            
            ON  (PUR.FORM_ID_PUR = sl_export.FORM_ID_EXP AND pur.PUR_HS_CODE = sl_export.exp_HS_CODE)

            Group by Coalesce(PUR.FORM_ID_PUR,IMP.FORM_ID_IMP,CDT.FORM_ID_CR,DBT.FORM_ID_DBT,sl_excl_ex.FORM_ID_SL_EXCL_EX,sl_exmp.FORM_ID_SL_EXMP,sl_zero.FORM_ID_SL_ZERO,sl_export.FORM_ID_EXP) ,

            Coalesce(PUR.PUR_HS_CODE,IMP.IMP_HS_CODE,CDT.Diff_HS_CODE_cr,DBT.Diff_HS_CODE,sl_excl_ex.sl_excl_ex_HS_CODE,sl_exmp.sl_exmp_HS_CODE,sl_zero.sl_zero_HS_CODE,sl_export.exp_HS_CODE) 

            ) b on

            (a.form_id = b.FORM_ID  and replace(a.hs_code,'.','') = b.HS_CODE)

                   and a.isactive=1

            ) Y ON (X.FORM_PRM1_ID = Y.FORM_PRM1_ID 
                   AND X.FORM_ID = Y.FORM_ID 
                   AND replace(X.HS_CODE,'.','') =replace(Y.HS_CODE,'.','') 
                   AND Y.isactive=1)
            WHEN MATCHED THEN UPDATE SET
                                         X.OPENING_QUANTITY = Y.OPENING_QUANTITY,
                                         X.OPENING_VALUE = Y.OPENING_VALUE,
                                         X.PURCHASE_QUANTITY_PERIOD = Y.pur_qty,
                                         X.PURCHASE_VALUE_PERIOD = Y.pur_value,
                                         X.SALE_VALUE_DS_PERIOD =   Y.sl_excl_ex_value,
                                         X.SALE_QUANTITY_DS_PERIOD = Y.sl_excl_ex_qty,
                                         X.SALE_VALUE_EXM_PERIOD = Y.sl_exmpt_value,
                                         X.SALE_QUANTITY_EXM_PERIOD = Y.sl_exmpt_qty,
                                         X.SALE_VALUE_DZE_PERIOD = Y.sl_zero_value,
                                         X.SALE_QUANTITY_DZE_PERIOD = Y.sl_zero_qty,
                                         --X.CLOSING_VALUE = ((nvl(Y.OPENING_VALUE,0) + nvl(Y.pur_value,0)) - (nvl(Y.sl_excl_ex_value,0) + nvl(Y.sl_exmpt_value,0) + nvl(Y.sl_zero_value,0))),
                                         X.CLOSING_QUANTITY = ((nvl(y.OPENING_QUANTITY,0) + nvl(y.pur_qty,0)) - (nvl(y.sl_excl_ex_qty,0) + nvl(y.sl_exmpt_qty,0) + nvl(y.sl_zero_qty,0)));

            commit;
            
     EXCEPTION WHEN OTHERS THEN
     iris.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.CALCULATE_ANNEX_H1');
     ROLLBACK; 

end CALCULATE_ANNEX_H1;*/ --date 12052025
--PROCEDURE calculate_annex_h1 (
--    p_form_id NUMBER
--) AS
--    v_prev_transaction_id NUMBER;
--    v_registration_no     VARCHAR2(20);
--    v_tax_period          VARCHAR2(6);
--BEGIN
--
--/* DELETE FROM FORM_PRM1_DETAILS
--WHERE form_id=p_form_id AND rec_status=0;
--*/
--    DELETE FROM iris_strv.form_prm1_details p
--    WHERE
--            form_id = p_form_id
--        AND NOT EXISTS (
--            SELECT
--                1
--            FROM
--                iris_strv.form_sale_invoices f
--            WHERE
--                    f.form_id = p.form_id
--                AND replace(f.hs_code, '.') = replace(p.hs_code, '.')
--            UNION
--            SELECT
--                1
--            FROM
--                iris_strv.form_purchase_invoices g
--            WHERE
--                    g.form_id = p.form_id
--                AND replace(g.hs_code, '.') = replace(p.hs_code, '.')
--            UNION
--            SELECT
--                1
--            FROM
--                iris_strv.form_gdi_details h
--            WHERE
--                    h.form_id = p.form_id
--                AND replace(h.hs_code, '.') = replace(p.hs_code, '.')
--            UNION
--            SELECT
--                1
--            FROM
--                iris_strv.form_export_details i
--            WHERE
--                    i.form_id = p.form_id
--                AND replace(i.hs_code, '.') = replace(p.hs_code, '.')
--            UNION
--            SELECT
--                1
--            FROM
--                iris_strv.form_dcn_details j
--            WHERE
--                    j.form_id = p.form_id
--                AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
--        )
--        AND p.rec_status = 0;
--
--    SELECT
--        registration_no,
--        to_char(period_start_date, 'YYYYMM')
--    INTO
--        v_registration_no,
--        v_tax_period
--    FROM
--        iris.workflow
--    WHERE
--            transaction_id = p_form_id
--        AND case_stage_code = 1;
--
--/* update FORM_PRM1_DETAILS a
--set a.purchase_value_period = null,
--a.purchase_quantity_period = null,
--a.sale_value_ds_period = null,
--a.sale_quantity_ds_period = null,
--a.sale_value_exm_period = null,
--a.sale_quantity_exm_period = null,
--a.sale_value_dze_period = null,
--a.sale_quantity_dze_period = null,
--a.closing_quantity = opening_quantity,
---- a.closing_value = opening_value,
--a.updated_by = v_registration_no,
--a.updated_date = sysdate
--where form_id = P_FORM_ID;
--
--commit;
--*/
--    MERGE INTO iris_strv.form_prm1_details a
--    USING (
--              SELECT
--                  z.form_id,
--                  z.pur_qty,
--                  z.pur_value,
--                  z.sl_excl_ex_qty,
--                  z.sl_excl_ex_value,
--                  z.sl_exmpt_qty,
--                  z.sl_exmpt_value,
--                  z.sl_zero_qty,
--                  z.sl_zero_value,
--                  substr(z.hs_code, 1, 4)
--                  || '.'
--                  || substr(z.hs_code, 5) hs_code,
--                  h.uom_id,
--                  r.item_desc_id,
--                  r.item_desc
--              FROM
--                       (
--                      SELECT
--                          coalesce(pur.form_id_pur, imp.form_id_imp, cdt_pur.form_id_cr, dbt_pur.form_id_dbt, sl_excl_ex.form_id_sl_excl_ex,
--                                   sl_exmp.form_id_sl_exmp, sl_zero.form_id_sl_zero, sl_export.form_id_exp, cdt_sale_excl_ex.form_id_cr,
--                                   cdt_sale_exmpt.form_id_cr,
--                                   cdt_sale_zero.form_id_cr, dbt_sale_excl_exmp.form_id_dbt, dbt_sale_exmp.form_id_dbt, dbt_sale_zero.
--                                   form_id_dbt)                      form_id,
--                          SUM(nvl(imp.imp_qty, 0) +((nvl(pur.pur_qty, 0) + nvl(cdt_pur.diff_qty_cr, 0)) - nvl(dbt_pur.diff_qty_dr, 0)))                                 pur_qty,
--                          SUM(nvl(imp.imp_value, 0) +((nvl(pur.pur_value, 0) + nvl(cdt_pur.diff_value_cr, 0)) - nvl(dbt_pur.diff_value_dr,
--                          0)))                         pur_value,
--                          SUM((nvl(sl_excl_ex.sale_qty, 0) + nvl(dbt_sale_excl_exmp.diff_qty_dr, 0)) - nvl(cdt_sale_excl_ex.diff_qty_cr,
--                          0))                            sl_excl_ex_qty,
--                          SUM(((nvl(sl_excl_ex.sale_value, 0) + nvl(dbt_sale_excl_exmp.diff_value_dr, 0)) - nvl(cdt_sale_excl_ex.diff_value_cr,
--                          0)))                    sl_excl_ex_value,
--                          SUM((nvl(sl_exmp.sale_qty, 0) + nvl(dbt_sale_exmp.diff_qty_dr, 0)) - nvl(cdt_sale_exmpt.diff_qty_cr, 0))                                      sl_exmpt_qty,
--                          SUM(((nvl(sl_exmp.sale_value, 0) + nvl(dbt_sale_exmp.diff_value_dr, 0)) - nvl(cdt_sale_exmpt.diff_value_cr,
--                          0)))                              sl_exmpt_value,
--                          SUM(((nvl(sl_zero.sale_qty, 0) + nvl(dbt_sale_zero.diff_qty_dr, 0)) - nvl(cdt_sale_zero.diff_qty_cr, 0)) + nvl(
--                          sl_export.exp_qty, 0))         sl_zero_qty,
--                          SUM(((nvl(sl_zero.sale_value, 0) + nvl(dbt_sale_zero.diff_value_dr, 0)) - nvl(cdt_sale_zero.diff_value_cr, 0)) +
--                          nvl(sl_export.exp_value, 0)) sl_zero_value,
--                          coalesce(pur.pur_hs_code, imp.imp_hs_code, cdt_pur.diff_hs_code_cr, dbt_pur.diff_hs_code_dbt, sl_excl_ex.sl_excl_ex_hs_code,
--                                   sl_exmp.sl_exmp_hs_code, sl_zero.sl_zero_hs_code, sl_export.exp_hs_code, cdt_sale_excl_ex.diff_hs_code_cr,
--                                   cdt_sale_exmpt.diff_hs_code_cr,
--                                   cdt_sale_zero.diff_hs_code_cr, dbt_sale_excl_exmp.diff_hs_code_dbt, dbt_sale_exmp.diff_hs_code_dbt,
--                                   dbt_sale_zero.diff_hs_code_dbt)  hs_code
----,Coalesce(PUR.UOM,IMP.UOM,CDT_PUR.UOM,DBT_PUR.UOM,sl_excl_ex.UOM,sl_exmp.UOM,sl_zero.UOM,sl_export.UOM,cdt_sale_excl_ex.UOM,cdt_sale_exmpt.UOM,cdt_sale_zero.UOM,dbt_sale_excl_exmp.UOM,dbt_sale_exmp.UOM,dbt_sale_zero.UOM) UOM_ID
--
--                      FROM
--                          (
--                              SELECT
--                                  nvl(SUM(p.qty), 0)            pur_qty,
--                                  nvl(SUM(p.purchase_value), 0) pur_value,
--                                  replace(p.hs_code, '.', '')   pur_hs_code,
--                                  MAX(p.measurement_code)       uom,
--                                --  MAX(p.rate_id)                rate_id,
--                                --  MAX(d.rate_value)             rate_value,
--                                  p.form_id                     form_id_pur
--                              FROM
--                                       iris_strv.form_purchase_invoices p
--                              --    INNER JOIN iris_strv.domestic_documents d ON ( d.ddoc_id = p.ddoc_id
--                                 --                                                AND d.form_id_purchase = p.form_id )
--                              WHERE
--                                      p.org_id = 1
--                                  AND p.form_id = p_form_id
--                                  AND p.doc_type_id = 1
--                              GROUP BY
--                                  replace(p.hs_code, '.', ''),
--                                  p.form_id
--                          ) pur
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(imp_quantity), 0) imp_qty,
--                                  nvl(SUM(imp_value), 0)    imp_value,
--                                  replace(hs_code, '.', '') imp_hs_code,
---- MAX((SELECT UOM_ID FROM IRIS_STRV.SA_VAT_UOM U WHERE U.DESCRIPTION = P.UOM AND U.CATEGORY = 1 AND U.ISACTIVE = 1 AND ROWNUM = 1)) UOM,
--                                  MAX((
--                                      SELECT
--                                          h.uom_id
--                                      FROM
--                                          iris_strv.sa_uom_hscode h
--                                      WHERE
--                                              replace(h.item_desc_code, '.', '') = replace(p.hs_code, '.', '')
--                                          AND h.isactive = 1
--                                          AND h.annexure_id = 3
--                                          AND rownum=1
--                                  ))                        uom,
--                                /*  MAX((
--                                      SELECT
--                                          rate_id
--                                      FROM
--                                          iris_strv.sa_vat_rate_code r
--                                      WHERE
--                                              r.rate_value = p.rate_value
--                                          AND r.annexure_id = 1
--                                          AND r.status_code = 4
--                                          AND r.end_date IS NULL
--                                          AND r.org_id = 1
--                                          AND ROWNUM = 1
--                                  ))                        rate_id,
--                                  MAX(p.rate_value),*/
--                                  p.form_id                 form_id_imp
--                              FROM
--                                  iris_strv.form_gdi_details p
--                              WHERE
--                                      org_id = 1
--                                  AND form_id = p_form_id
--                              GROUP BY
--                                  replace(p.hs_code, '.', ''),
--                                  form_id
--                          ) imp ON ( pur.form_id_pur = imp.form_id_imp
--                                     AND pur.pur_hs_code = imp.imp_hs_code )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_cr,
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
--                                  replace(p.hs_code, '.', '')          diff_hs_code_cr,
--                                  MAX(p.measurement_code)              uom,
--                              --    MAX(p.rate_id)                       rate_id,
--                              --    MAX(d.rate_value)                    rate_value,
--                                  form_id                              form_id_cr
--                              FROM
--                                       iris_strv.form_dcn_details p
--                             --     INNER JOIN iris_strv.domestic_documents d ON ( p.ddoc_id = d.ddoc_id
--                             --                                                    AND p.form_id = d.form_id_purchase )
--                              WHERE
--                                      p.org_id = 1
--                                  AND p.doc_type_id = 10
--                                  AND p.annexure_id = 1
--                                  AND p.tax_type_id = 3
--                                  AND p.form_id = p_form_id
--                              GROUP BY
--                                  replace(p.hs_code, '.', ''),
--                                  form_id
--                          ) cdt_pur ON ( pur.form_id_pur = cdt_pur.form_id_cr
--                                         AND pur.pur_hs_code = cdt_pur.diff_hs_code_cr )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_dr,
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,
--                                  replace(p.hs_code, '.', '')          diff_hs_code_dbt,
--                                  MAX(p.measurement_code)              uom,
--                          --        MAX(p.rate_id)                       rate_id,
--                          --        MAX(d.rate_value)                    rate_value,
--                                  p.form_id                            form_id_dbt
--                              FROM
--                                       iris_strv.form_dcn_details p
--                            --      INNER JOIN iris_strv.domestic_documents d ON ( p.ddoc_id = d.ddoc_id
--                            --                                                     AND p.form_id = d.form_id_purchase )
--                              WHERE
--                                      p.org_id = 1
--                                  AND p.doc_type_id = 9
--                                  AND p.annexure_id = 1
--                                  AND p.tax_type_id = 1
--                                  AND p.form_id = p_form_id
--                              GROUP BY
--                                  replace(p.hs_code, '.', ''),
--                                  --d.item_desc_id,
--                                  p.form_id
--                          ) dbt_pur ON ( pur.form_id_pur = dbt_pur.form_id_dbt
--                                         AND pur.pur_hs_code = dbt_pur.diff_hs_code_dbt )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(s.quantity), 0)     sale_qty,
--                                  nvl(SUM(s.sale_value), 0)   sale_value,
--                                  replace(s.hs_code, '.', '') sl_excl_ex_hs_code,
--                                  MAX(s.measurement_code)     uom,
--                              --    MAX(s.rate_id)              rate_id,
--                              --    MAX(d.rate_value)           rate_value,
--                                  s.form_id                   form_id_sl_excl_ex
--                              FROM
--                                       iris_strv.form_sale_invoices s
--                              --    INNER JOIN iris_strv.domestic_documents d ON ( s.ddoc_id = d.ddoc_id
--                              --                                                   AND s.form_id = d.form_id_sale )
--                              WHERE
--                                      s.org_id = 1
--                                  AND s.doc_type_id = 4
--                                  AND s.form_id = p_form_id
--                                  AND s.rate_id NOT IN ( 21, 28, 131, 133, 266,
--                                                         269, 280, 308, 654, 727,
--                                                         1028 )
--                              GROUP BY
--                                  replace(s.hs_code, '.', ''),
--                                  s.form_id
--                          ) sl_excl_ex ON ( pur.form_id_pur = sl_excl_ex.form_id_sl_excl_ex
--                                            AND pur.pur_hs_code = sl_excl_ex.sl_excl_ex_hs_code )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(s.quantity), 0)     sale_qty,
--                                  nvl(SUM(s.sale_value), 0)   sale_value,
--                                  replace(s.hs_code, '.', '') sl_exmp_hs_code,
--                                  MAX(s.measurement_code)     uom,
--                          --        MAX(s.rate_id)              rate_id,
--                          --        MAX(d.rate_value)           rate_value,
--                                  s.form_id                   form_id_sl_exmp
--                              FROM
--                                       iris_strv.form_sale_invoices s
--                           --       INNER JOIN iris_strv.domestic_documents d ON ( s.ddoc_id = d.ddoc_id
--                           --                                                      AND s.form_id = d.form_id_sale )
--                              WHERE
--                                      s.org_id = 1
--                                  AND s.doc_type_id = 4
--                                  AND s.form_id = p_form_id
--                                  AND s.rate_id IN ( 28, 133 )
--                              GROUP BY
--                                  replace(s.hs_code, '.', ''),
--                                  s.form_id
--                          ) sl_exmp ON ( pur.form_id_pur = sl_exmp.form_id_sl_exmp
--                                         AND pur.pur_hs_code = sl_exmp.sl_exmp_hs_code )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(s.quantity), 0)     sale_qty,
--                                  nvl(SUM(s.sale_value), 0)   sale_value,
--                                  replace(s.hs_code, '.', '') sl_zero_hs_code,
--                                  MAX(s.measurement_code)     uom,
--                            --      MAX(s.rate_id)              rate_id,
--                            --      MAX(d.rate_value)           rate_value,
--                                  s.form_id                   form_id_sl_zero
--                              FROM
--                                       iris_strv.form_sale_invoices s
--                            --      INNER JOIN iris_strv.domestic_documents d ON ( s.ddoc_id = d.ddoc_id
--                            --                                                     AND s.form_id = d.form_id_sale )
--                              WHERE
--                                      s.org_id = 1
--                                  AND s.doc_type_id = 4
--                                  AND s.form_id = p_form_id
--                                  AND s.rate_id IN ( 21, 131, 266, 269, 280,
--                                                     308, 654, 727, 1028 )
--                              GROUP BY
--                                  replace(s.hs_code, '.', ''),
--                                  form_id
--                          ) sl_zero ON ( pur.form_id_pur = sl_zero.form_id_sl_zero
--                                         AND pur.pur_hs_code = sl_zero.sl_zero_hs_code )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_cr,
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
--                                  replace(p.hs_code, '.', '')          diff_hs_code_cr,
--                                  MAX(p.measurement_code)              uom,
--                               --   MAX(p.rate_id)                       rate_id,
--                               --   MAX(d.rate_value)                    rate_value,
--                                  p.form_id                            form_id_cr
--                              FROM
--                                       iris_strv.form_dcn_details p
--                              --    INNER JOIN iris_strv.domestic_documents d ON ( p.ddoc_id = d.ddoc_id
--                              --                                                   AND p.form_id = d.form_id_sale )
--                              WHERE
--                                      p.org_id = 1
--                                  AND p.doc_type_id = 10
--                                  AND p.annexure_id = 3
--                                  AND p.tax_type_id = 1
--                                  AND p.form_id = p_form_id
--                                  AND p.rate_id NOT IN ( 21, 28, 131, 133, 266,
--                                                         269, 280, 308, 654, 727,
--                                                         1028 )
--                              GROUP BY
--                                  replace(p.hs_code, '.', ''),
--                                  form_id
--                          ) cdt_sale_excl_ex ON ( sl_excl_ex.form_id_sl_excl_ex = cdt_sale_excl_ex.form_id_cr
--                                                  AND sl_excl_ex.sl_excl_ex_hs_code = cdt_sale_excl_ex.diff_hs_code_cr )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_cr,
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
--                                  replace(p.hs_code, '.', '')          diff_hs_code_cr,
--                                  MAX(p.measurement_code)              uom,
--                            --      MAX(p.rate_id)                       rate_id,
--                            --      MAX(d.rate_value)                    rate_value,
--                                  p.form_id                            form_id_cr
--                              FROM
--                                       iris_strv.form_dcn_details p
--                              --    INNER JOIN iris_strv.domestic_documents d ON ( p.ddoc_id = d.ddoc_id
--                                --                                                 AND p.form_id = d.form_id_sale )
--                              WHERE
--                                      p.org_id = 1
--                                  AND p.doc_type_id = 10
--                                  AND p.annexure_id = 3
--                                  AND p.tax_type_id = 1
--                                  AND p.form_id = p_form_id
--                                  AND p.rate_id IN ( 28, 133 )
--                              GROUP BY
--                                  replace(p.hs_code, '.', ''),
--                                  form_id
--                          ) cdt_sale_exmpt ON ( sl_exmp.form_id_sl_exmp = cdt_sale_exmpt.form_id_cr
--                                                AND sl_exmp.sl_exmp_hs_code = cdt_sale_exmpt.diff_hs_code_cr )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_cr,
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
--                                  replace(p.hs_code, '.', '')          diff_hs_code_cr,
--                                  MAX(p.measurement_code)              uom,
--                           --       MAX(p.rate_id)                       rate_id,
--                           --       MAX(d.rate_value)                    rate_value,
--                                  p.form_id                            form_id_cr
--                              FROM
--                                       iris_strv.form_dcn_details p
--                             --     INNER JOIN iris_strv.domestic_documents d ON ( p.ddoc_id = d.ddoc_id
--                             --                                                    AND p.form_id = d.form_id_sale )
--                              WHERE
--                                      p.org_id = 1
--                                  AND p.doc_type_id = 10
--                                  AND p.annexure_id = 3
--                                  AND p.tax_type_id = 1
--                                  AND p.form_id = p_form_id
--                                  AND p.rate_id IN ( 21, 131, 266, 269, 280,
--                                                     308, 654, 727, 1028 )
--                              GROUP BY
--                                  replace(p.hs_code, '.', ''),
--                                  form_id
--                          ) cdt_sale_zero ON ( sl_zero.form_id_sl_zero = cdt_sale_zero.form_id_cr
--                                               AND sl_zero.sl_zero_hs_code = cdt_sale_zero.diff_hs_code_cr )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_dr,
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,
--                                  replace(p.hs_code, '.', '')          diff_hs_code_dbt,
--                                  MAX(p.measurement_code)              uom,
--                              --    MAX(p.rate_id)                       rate_id,
--                              --    MAX(d.rate_value)                    rate_value,
--                                  form_id                              form_id_dbt
--                              FROM
--                                       iris_strv.form_dcn_details p
--                               --   INNER JOIN iris_strv.domestic_documents d ON ( p.ddoc_id = d.ddoc_id
--                               --                                                  AND p.form_id = d.form_id_sale )
--                              WHERE
--                                      p.org_id = 1
--                                  AND p.doc_type_id = 9
--                                  AND p.annexure_id = 3
--                                  AND p.tax_type_id = 3
--                                  AND p.form_id = p_form_id
--                                  AND p.rate_id NOT IN ( 21, 28, 131, 133, 266,
--                                                         269, 280, 308, 654, 727,
--                                                         1028 )
--                              GROUP BY
--                                  replace(p.hs_code, '.', ''),
--                                  p.form_id
--                          ) dbt_sale_excl_exmp ON ( sl_excl_ex.form_id_sl_excl_ex = dbt_sale_excl_exmp.form_id_dbt
--                                                    AND sl_excl_ex.sl_excl_ex_hs_code = dbt_sale_excl_exmp.diff_hs_code_dbt )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_dr,
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,
--                                  replace(p.hs_code, '.', '')          diff_hs_code_dbt,
--                                  MAX(p.measurement_code)              uom,
--                             --     MAX(p.rate_id)                       rate_id,
--                             --     MAX(d.rate_value)                    rate_value,
--                                  form_id                              form_id_dbt
--                              FROM
--                                       iris_strv.form_dcn_details p
--                             --     INNER JOIN iris_strv.domestic_documents d ON ( p.ddoc_id = d.ddoc_id
--                             --                                                    AND p.form_id = d.form_id_sale )
--                              WHERE
--                                      p.org_id = 1
--                                  AND p.doc_type_id = 9
--                                  AND p.annexure_id = 3
--                                  AND p.tax_type_id = 3
--                                  AND p.form_id = p_form_id
--                                  AND p.rate_id IN ( 28, 133 )
--                              GROUP BY
--                                  replace(p.hs_code, '.', ''),
--                                  p.form_id
--                          ) dbt_sale_exmp ON ( sl_exmp.form_id_sl_exmp = dbt_sale_exmp.form_id_dbt
--                                               AND sl_exmp.sl_exmp_hs_code = dbt_sale_exmp.diff_hs_code_dbt )
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_dr,
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,
--                                  replace(p.hs_code, '.', '')          diff_hs_code_dbt,
--                                  MAX(p.measurement_code)              uom,
--                               --   MAX(p.rate_id)                       rate_id,
--                               --   MAX(d.rate_value)                    rate_value,
--                                  form_id                              form_id_dbt
--                              FROM
--                                       iris_strv.form_dcn_details p
--                               --   INNER JOIN iris_strv.domestic_documents d ON ( p.ddoc_id = d.ddoc_id
--                               --                                                  AND p.form_id = d.form_id_sale )
--                              WHERE
--                                      p.org_id = 1
--                                  AND p.doc_type_id = 9
--                                  AND p.annexure_id = 3
--                                  AND p.tax_type_id = 3
--                                  AND p.form_id = p_form_id
--                                  AND p.rate_id IN ( 21, 131, 266, 269, 280,
--                                                     308, 654, 727, 1028 )
--                              GROUP BY
--                                  replace(p.hs_code, '.', ''),
--                                  p.form_id
--                          ) dbt_sale_zero ON ( sl_zero.form_id_sl_zero = dbt_sale_zero.form_id_dbt
--                                               AND sl_zero.sl_zero_hs_code = dbt_sale_zero.diff_hs_code_dbt )
--
--------------------------------------
--                          FULL OUTER JOIN (
--                              SELECT
--                                  nvl(SUM(s.qty), 0)        exp_qty,
--                                  nvl(SUM(s.gd_value), 0)   exp_value,
--                                  replace(hs_code, '.', '') exp_hs_code,
--                                  MAX((
--                                      SELECT
--                                          uom_id
--                                      FROM
--                                          iris_strv.sa_vat_uom u
--                                      WHERE
--                                              u.description = s.uom
--                                          AND u.category = 1
--                                          AND u.isactive = 1
--                                  ))                        uom,
--                               --   NULL                      rate_id,
--                               --   NULL                      rate_value,
--                                  form_id                   form_id_exp
--                              FROM
--                                  iris_strv.form_export_details s
--                              WHERE
--                                      1 = 1--org_id = 1
--
--                                  AND form_id = p_form_id
--                              GROUP BY
--                                  replace(hs_code, '.', ''),
--                                  form_id
--                          ) sl_export ON ( pur.form_id_pur = sl_export.form_id_exp
--                                           AND pur.pur_hs_code = sl_export.exp_hs_code )
--                      GROUP BY
--                          coalesce(pur.form_id_pur, imp.form_id_imp, cdt_pur.form_id_cr, dbt_pur.form_id_dbt, sl_excl_ex.form_id_sl_excl_ex,
--                                   sl_exmp.form_id_sl_exmp, sl_zero.form_id_sl_zero, sl_export.form_id_exp, cdt_sale_excl_ex.form_id_cr,
--                                   cdt_sale_exmpt.form_id_cr,
--                                   cdt_sale_zero.form_id_cr, dbt_sale_excl_exmp.form_id_dbt, dbt_sale_exmp.form_id_dbt, dbt_sale_zero.
--                                   form_id_dbt),
--                          coalesce(pur.pur_hs_code, imp.imp_hs_code, cdt_pur.diff_hs_code_cr, dbt_pur.diff_hs_code_dbt, sl_excl_ex.sl_excl_ex_hs_code,
--                                   sl_exmp.sl_exmp_hs_code, sl_zero.sl_zero_hs_code, sl_export.exp_hs_code, cdt_sale_excl_ex.diff_hs_code_cr,
--                                   cdt_sale_exmpt.diff_hs_code_cr,
--                                   cdt_sale_zero.diff_hs_code_cr, dbt_sale_excl_exmp.diff_hs_code_dbt, dbt_sale_exmp.diff_hs_code_dbt,
--                                   dbt_sale_zero.diff_hs_code_dbt)
----,Coalesce(PUR.UOM,IMP.UOM,CDT_PUR.UOM,DBT_PUR.UOM,sl_excl_ex.UOM,sl_exmp.UOM,sl_zero.UOM,sl_export.UOM,cdt_sale_excl_ex.UOM,cdt_sale_exmpt.UOM,cdt_sale_zero.UOM,dbt_sale_excl_exmp.UOM,dbt_sale_exmp.UOM,dbt_sale_zero.UOM)
--
--                  ) z
--                  INNER JOIN iris_strv.sa_vat_item_desc_code r ON ( replace(z.hs_code, '.', '') = replace(r.item_desc_code, '.', '')
--                                                                    AND r.end_date IS NULL
--                                                                    AND r.annexure_id = 3
--                                                                    AND r.org_id = 1
--                                                                    AND r.item_desc_code NOT LIKE '98%' )
--                  LEFT JOIN iris_strv.sa_uom_hscode         h ON ( h.item_desc_id = r.item_desc_id )
--              WHERE
--                      h.item_desc_code = r.item_desc_code
--                  AND h.isactive = 1
--                  AND h.annexure_id = 3
--          )
--    b ON ( a.form_id = b.form_id
--           AND a.hs_code = b.hs_code
--           AND a.item_type = b.item_desc_id
--           AND a.uom_id = b.uom_id )
--    WHEN MATCHED THEN UPDATE
--    SET a.purchase_quantity_period = b.pur_qty,
--        a.purchase_value_period = b.pur_value,
--        a.sale_value_ds_period = b.sl_excl_ex_value,
--        a.sale_quantity_ds_period = b.sl_excl_ex_qty,
--        a.sale_value_exm_period = b.sl_exmpt_value,
--        a.sale_quantity_exm_period = b.sl_exmpt_qty,
--        a.sale_value_dze_period = b.sl_zero_value,
--        a.sale_quantity_dze_period = b.sl_zero_qty,
----A.CLOSING_VALUE = ((nvl(Y.OPENING_VALUE,0) + nvl(Y.pur_value,0)) - (nvl(Y.sl_excl_ex_value,0) + nvl(Y.sl_exmpt_value,0) + nvl(Y.sl_zero_value,0))),
--        a.closing_quantity = ( ( nvl(a.opening_quantity, 0) + nvl(b.pur_qty, 0) ) - ( nvl(b.sl_excl_ex_qty, 0) + nvl(b.sl_exmpt_qty, 0) +
--        nvl(b.sl_zero_qty, 0) ) )
--    WHEN NOT MATCHED THEN
--    INSERT (
--        a.form_id,
--        a.hs_code,
--        a.item_code,
--        a.uom_id,
--        a.rate_id,
--        a.cat_id,
--        a.item_type,
--        a.item_desc,
--        a.rate_value,
--        a.case_status_code,
--        a.opening_value,
--        a.opening_quantity,
--        a.purchase_value_period,
--        a.purchase_quantity_period,
--        a.sale_value_ds_period,
--        a.sale_quantity_ds_period,
--        a.sale_value_exm_period,
--        a.sale_quantity_exm_period,
--        a.sale_value_dze_period,
--        a.sale_quantity_dze_period,
---- A.CLOSING_VALUE,
--        a.closing_quantity,
--        a.medium_code,
--        a.file_id,
--        a.isfromprevious,
--        a.inserted_by,
--        a.inserted_date,
--        a.updated_by,
--        a.updated_date,
--        a.case_stage_code,
--        a.isactive,
--        a.rec_status,
--        a.prev_prm_id,
--        a.remarks,
--        a.stock_source,
--        a.stock_status,
--        a.org_id )
--    VALUES
--        ( b.form_id,
--          b.hs_code,
--          b.hs_code,
--          b.uom_id,
--        NULL,
--        NULL,
--          b.item_desc_id,
--          b.item_desc,
--        NULL,
--        2,
--        NULL,
--        NULL,
--          b.pur_value,
--          b.pur_qty,
--          b.sl_excl_ex_value,
--          b.sl_excl_ex_qty,
--          b.sl_exmpt_value,
--          b.sl_exmpt_qty,
--          b.sl_zero_value,
--          b.sl_zero_qty,
---- NULL,
--        ( ( 0 + nvl(b.pur_qty, 0) ) - ( nvl(b.sl_excl_ex_qty, 0) + nvl(b.sl_exmpt_qty, 0) + nvl(b.sl_zero_qty, 0) ) ),
--        NULL,
--        NULL,
--        NULL,
--          v_registration_no,
--          sysdate,
--        NULL,
--        NULL,
--        1,
--        1,
--        0,
--        NULL,
--        'Stock Updated as per Input and output',
--        NULL,
--        NULL,
--        1 );
--
--commit;
--
--EXCEPTION WHEN OTHERS THEN
--IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.CALCULATE_ANNEX_H1');
--ROLLBACK;
--
--end CALCULATE_ANNEX_H1;       

--PROCEDURE calculate_annex_h1 (
--
--    p_form_id NUMBER
--
--) AS
--
--    v_prev_transaction_id NUMBER;
--    v_registration_no     VARCHAR2(20);
--    v_tax_period          VARCHAR2(6);
--    v_period_start_date date;
--
--BEGIN
--    ---Delete those records in current return which are newly inserted rec_status "0" with no sales,import,export available
--    
--    DELETE FROM iris_strv.form_prm1_details p
--    WHERE
--            form_id = p_form_id
--        AND NOT EXISTS (
--            SELECT
--                1
--            FROM
--                iris_strv.form_sale_invoices f
--            WHERE
--                    f.form_id = p.form_id
--                AND replace(f.hs_code, '.') = replace(p.hs_code, '.')
--
--            UNION
--
--            SELECT
--                1
--            FROM
--                iris_strv.form_purchase_invoices g
--            WHERE
--                    g.form_id = p.form_id
--                AND replace(g.hs_code, '.') = replace(p.hs_code, '.')
--
--            UNION
--
--            SELECT
--                1
--            FROM
--                iris_strv.form_gdi_details h
--            WHERE
--                    h.form_id = p.form_id
--                AND replace(h.hs_code, '.') = replace(p.hs_code, '.')
--
--            UNION
--
--            SELECT
--                1
--            FROM
--                iris_strv.form_export_details i
--            WHERE
--                    i.form_id = p.form_id
--                AND replace(i.hs_code, '.') = replace(p.hs_code, '.')
--
--            UNION
--
--            SELECT
--                1
--            FROM
--                iris_strv.form_dcn_details j
--            WHERE
--                    j.form_id = p.form_id
--                AND replace(j.hs_code, '.') = replace(p.hs_code, '.')
--        )
--        AND p.rec_status = 0;
--        
--    commit;
--
--SELECT registration_no,
--           period_start_date,
--           to_char(period_start_date, 'YYYYMM')
--      INTO v_registration_no, v_period_start_date, v_tax_period
--      FROM IRIS.workflow
--     WHERE transaction_id = p_form_id
--       AND case_stage_code = 1;
--
--     ---Get previous transaction_id 
--     select nvl(max(transaction_id),0)
--       into v_prev_transaction_id
--       from IRIS.workflow
--      where registration_no = v_registration_no
--        and task_code in (2171,2172,2192,2193,2175)
--        and period_start_date = add_months (v_period_start_date,-1)
--        and case_stage_code = 2;
--        
--    ----------UPDATE/INSERT OPENING BALANCE,OPENING QUANTITY IN NEW RETURN  
--         MERGE INTO IRIS_STRV.FORM_PRM1_DETAILS A
--        USING
--        (SELECT P_FORM_ID FORM_ID,
--               PR.HS_CODE,
--               PR.ITEM_TYPE,
--               PR.item_desc,
--               pr.UOM_ID,
--               pr.rate_id,
--               pr.cat_id,
--               pr.rate_value,
--               nvl(PR.CLOSING_QUANTITY,0) OPENING_QUANTITY,
--               nvl(PR.CLOSING_VALUE,0) OPENING_VALUE
--          FROM IRIS_STRV.FORM_PRM1_DETAILS PR
--         WHERE PR.FORM_ID = v_prev_transaction_id) B
--           ON (A.FORM_ID = B.FORM_ID
--               AND A.HS_CODE = B.HS_CODE
--               AND A.ITEM_TYPE = B.ITEM_TYPE
--               AND A.UOM_ID = B.UOM_ID)
--         WHEN MATCHED THEN UPDATE SET A.OPENING_VALUE = nvl(B.OPENING_VALUE,0),
--                                       A.OPENING_QUANTITY = nvl(B.OPENING_QUANTITY,0),
--                                      A.CLOSING_QUANTITY = NVL(B.OPENING_QUANTITY, 0),
--          A.REMARKS = 'Opening value and opening quantity imported from previous return having record already exists via Calculation.' 
--         WHEN NOT MATCHED THEN 
--       INSERT (
--        a.form_id,
--        a.hs_code,
--        a.item_code,
--        a.uom_id,
--        a.rate_id,
--        a.cat_id,
--        a.item_type,
--        a.item_desc,
--        a.rate_value,
--        a.case_status_code,
--        a.opening_value,
--        a.opening_quantity,
--        a.purchase_value_period,
--        a.purchase_quantity_period,
--        a.sale_value_ds_period,
--        a.sale_quantity_ds_period,
--        a.sale_value_exm_period,
--        a.sale_quantity_exm_period,
--        a.sale_value_dze_period,
--        a.sale_quantity_dze_period,
--        a.closing_quantity,
--        a.medium_code,
--        a.file_id,
--        a.isfromprevious,
--        a.inserted_by,
--        a.inserted_date,
--        a.updated_by,
--        a.updated_date,
--        a.case_stage_code,
--        a.isactive,
--        a.rec_status,
--        a.prev_prm_id,
--        a.remarks,
--        a.stock_source,
--        a.stock_status,
--        a.org_id )
--    VALUES
--        ( b.form_id,
--          b.hs_code,
--          b.hs_code,
--          b.uom_id,
--          b.rate_id,
--          b.cat_id,
--          b.item_type,
--          b.item_desc,
--          b.rate_value,
--          2,
--          nvl(b.opening_value,0),
--          nvl(b.opening_quantity,0),
--          null,
--          null,
--          null,
--          null,
--          null,
--          null,
--          null,
--          null,
--          nvl(b.opening_quantity,0),
--          NULL,
--          NULL,
--          NULL,
--          v_registration_no,
--          sysdate,
--          NULL,
--          NULL,
--          1,
--          1,
--          1,
--          NULL,
--          'Data inserted from previous return VIA Calculation.',
--          NULL,
--          NULL,
--          1);  
--
--commit;
--    
--
----Update sale,import,export,purchase of those records which are already exists also insert those records having sale,import,export,purchases exists in current return (not exists in previous return)
--
--MERGE INTO IRIS_STRV.form_prm1_details a
--
--    USING (
--            SELECT
--                  z.form_id,
--                  z.pur_qty,
--                  z.pur_value,
--                  z.sl_excl_ex_qty,
--                  z.sl_excl_ex_value,
--                  z.sl_exmpt_qty,
--                  z.sl_exmpt_value,
--                  z.sl_zero_qty,
--                  z.sl_zero_value,
--                  substr(z.hs_code, 1, 4)|| '.'|| substr(z.hs_code, 5) hs_code,
--                  z.uom_id,
--                  r.item_desc_id,
--                  r.item_desc
--
--              FROM
--
--                       (
--
--                      SELECT
--
--                          coalesce(pur.form_id_pur, imp.form_id_imp, cdt_pur.form_id_cr, dbt_pur.form_id_dbt, sl_excl_ex.form_id_sl_excl_ex,
--
--                                   sl_exmp.form_id_sl_exmp, sl_zero.form_id_sl_zero, sl_export.form_id_exp, cdt_sale_excl_ex.form_id_cr,
--
--                                   cdt_sale_exmpt.form_id_cr,
--
--                                   cdt_sale_zero.form_id_cr, dbt_sale_excl_exmp.form_id_dbt, dbt_sale_exmp.form_id_dbt, dbt_sale_zero.
--
--                                   form_id_dbt) form_id,
--
--                          SUM(nvl(imp.imp_qty, 0) +((nvl(pur.pur_qty, 0) + nvl(cdt_pur.diff_qty_cr, 0)) - nvl(dbt_pur.diff_qty_dr, 0)))                                 pur_qty,
--
--                          SUM(nvl(imp.imp_value, 0) +((nvl(pur.pur_value, 0) + nvl(cdt_pur.diff_value_cr, 0)) - nvl(dbt_pur.diff_value_dr,
--
--                          0)))                         pur_value,
--
--                          SUM((nvl(sl_excl_ex.sale_qty, 0) + nvl(dbt_sale_excl_exmp.diff_qty_dr, 0)) - nvl(cdt_sale_excl_ex.diff_qty_cr,
--
--                          0))                            sl_excl_ex_qty,
--
--                          SUM(((nvl(sl_excl_ex.sale_value, 0) + nvl(dbt_sale_excl_exmp.diff_value_dr, 0)) - nvl(cdt_sale_excl_ex.diff_value_cr,
--
--                          0)))                    sl_excl_ex_value,
--
--                          SUM((nvl(sl_exmp.sale_qty, 0) + nvl(dbt_sale_exmp.diff_qty_dr, 0)) - nvl(cdt_sale_exmpt.diff_qty_cr, 0))                                      sl_exmpt_qty,
--
--                          SUM(((nvl(sl_exmp.sale_value, 0) + nvl(dbt_sale_exmp.diff_value_dr, 0)) - nvl(cdt_sale_exmpt.diff_value_cr,
--
--                          0)))                              sl_exmpt_value,
--
--                          SUM(((nvl(sl_zero.sale_qty, 0) + nvl(dbt_sale_zero.diff_qty_dr, 0)) - nvl(cdt_sale_zero.diff_qty_cr, 0)) + nvl(
--
--                          sl_export.exp_qty, 0))         sl_zero_qty,
--
--                          SUM(((nvl(sl_zero.sale_value, 0) + nvl(dbt_sale_zero.diff_value_dr, 0)) - nvl(cdt_sale_zero.diff_value_cr, 0)) +
--
--                          nvl(sl_export.exp_value, 0)) sl_zero_value,
--
--                          coalesce(pur.pur_hs_code, imp.imp_hs_code, cdt_pur.diff_hs_code_cr, dbt_pur.diff_hs_code_dbt, sl_excl_ex.sl_excl_ex_hs_code,
--
--                                   sl_exmp.sl_exmp_hs_code, sl_zero.sl_zero_hs_code, sl_export.exp_hs_code, cdt_sale_excl_ex.diff_hs_code_cr,
--
--                                   cdt_sale_exmpt.diff_hs_code_cr,
--
--                                   cdt_sale_zero.diff_hs_code_cr, dbt_sale_excl_exmp.diff_hs_code_dbt, dbt_sale_exmp.diff_hs_code_dbt,
--
--                                   dbt_sale_zero.diff_hs_code_dbt)  hs_code,
--
--                          coalesce(pur.uom_id, imp.uom_id, cdt_pur.uom_id, dbt_pur.uom_id, sl_excl_ex.uom_id,
--
--                                   sl_exmp.uom_id, sl_zero.uom_id, sl_export.uom_id, cdt_sale_excl_ex.uom_id,
--
--                                   cdt_sale_exmpt.uom_id,
--
--                                   cdt_sale_zero.uom_id, dbt_sale_excl_exmp.uom_id, dbt_sale_exmp.uom_id,
--
--                                   dbt_sale_zero.uom_id) uom_id       
--
-- 
--
--                      FROM
--
--                          (
--
--                              SELECT
--
--                                  nvl(SUM(p.qty), 0)            pur_qty,
--
--                                  nvl(SUM(p.purchase_value), 0) pur_value,
--
--                                  replace(p.hs_code, '.', '')   pur_hs_code,
--
--                                  U.Uom_Id,
--
--                                  p.form_id                     form_id_pur
--
--                              FROM
--
--                                       IRIS_STRV.form_purchase_invoices p inner join IRIS_STRV.SA_VAT_UOM U ON P.MEASUREMENT_CODE = U.UOM_ID
--
--                              WHERE
--
--                                      p.org_id = 1
--
--                                  AND p.form_id = P_FORM_ID
--
--                                  AND p.doc_type_id = 1
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1
--
--                              GROUP BY
--
--                                  replace(p.hs_code, '.', ''),
--
--                                  U.Uom_Id,
--
--                                  p.form_id
--
--                          ) pur
--
--                          FULL OUTER JOIN (
--
--                             SELECT
--
--                                  nvl(SUM(imp_quantity), 0) imp_qty,
--
--                                  nvl(SUM(imp_value), 0)    imp_value,
--
--                                  replace(hs_code, '.', '') imp_hs_code,
--
--                                  U.Uom_Id,
--
--                                  p.form_id                 form_id_imp
--
--                              FROM
--
--                                  IRIS_STRV.form_gdi_details p INNER JOIN IRIS_STRV.SA_UOM_HSCODE H ON replace(p.hs_code,'.','') = replace(h.item_desc_code,'.','')
--
--                                  INNER JOIN IRIS_STRV.SA_VAT_UOM U ON U.UOM_ID = H.UOM_ID
--
--                                 
--
--                              WHERE
--
--                                      org_id = 1
--
--                                  AND form_id = P_FORM_ID
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1
--                                  AND NVL(U.IS_ALTERNATIVE, 0) = 0
--
--                              GROUP BY
--
--                                  replace(p.hs_code, '.', ''),U.Uom_Id,
--
--                                  form_id
--
--                          ) imp ON ( pur.form_id_pur = imp.form_id_imp AND pur.pur_hs_code = imp.imp_hs_code AND pur.uom_id = imp.uom_id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_cr,
--
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
--
--                                  replace(p.hs_code, '.', '')          diff_hs_code_cr,
--
--                                  u.uom_id,
--
--                                  form_id                              form_id_cr
--
--                              FROM
--
--                                       IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id
--
-- 
--
--                              WHERE
--
--                                      p.org_id = 1
--
--                                  AND p.doc_type_id = 10
--
--                                  AND p.annexure_id = 1
--
--                                  AND p.tax_type_id = 3
--
--                                  AND p.form_id = P_FORM_ID
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1
--
--                              GROUP BY
--
--                                  replace(p.hs_code, '.', ''),u.Uom_Id,
--
--                                  form_id
--
--                          ) cdt_pur ON ( pur.form_id_pur = cdt_pur.form_id_cr
--
--                                         AND pur.pur_hs_code = cdt_pur.diff_hs_code_cr
--
--                                          AND pur.uom_id = cdt_pur.uom_id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_dr,
--
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,
--
--                                  replace(p.hs_code, '.', '')          diff_hs_code_dbt,
--
--                                  u.uom_id,
--
--                                  p.form_id                            form_id_dbt
--
--                              FROM
--
--                                       IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id
--
-- 
--
--                              WHERE
--
--                                      p.org_id = 1
--
--                                  AND p.doc_type_id = 9
--
--                                  AND p.annexure_id = 1
--
--                                  AND p.tax_type_id = 1
--
--                                  AND p.form_id = P_FORM_ID
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1
--
--                              GROUP BY
--
--                                  replace(p.hs_code, '.', ''),u.Uom_Id,
--
--                                  p.form_id
--
--                          ) dbt_pur ON ( pur.form_id_pur = dbt_pur.form_id_dbt
--
--                                         AND pur.pur_hs_code = dbt_pur.diff_hs_code_dbt
--
--                                         AND pur.uom_id = cdt_pur.uom_id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(s.quantity), 0)     sale_qty,
--
--                                  nvl(SUM(s.sale_value), 0)   sale_value,
--
--                                  replace(s.hs_code, '.', '') sl_excl_ex_hs_code,
--
--                                  u.uom_id,
--
--                                  s.form_id                   form_id_sl_excl_ex
--
--                              FROM
--
--                                       IRIS_STRV.form_sale_invoices s inner join IRIS_STRV.sa_vat_uom u on s.measurement_code = u.uom_id
--
--                              WHERE
--
--                                      s.org_id = 1
--
--                                  AND s.doc_type_id = 4
--
--                                  AND s.form_id = P_FORM_ID
--
--                                  AND s.rate_id NOT IN ( 21, 28, 131, 133, 266,
--
--                                                         269, 280, 308, 654, 727,
--
--                                                         1028 )
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1
--
--                              GROUP BY
--
--                                  replace(s.hs_code, '.', ''),u.Uom_Id,
--
--                                  s.form_id
--
--                          ) sl_excl_ex ON ( pur.form_id_pur = sl_excl_ex.form_id_sl_excl_ex
--
--                                            AND pur.pur_hs_code = sl_excl_ex.sl_excl_ex_hs_code
--
--                                            AND pur.Uom_Id = sl_excl_ex.Uom_Id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(s.quantity), 0)     sale_qty,
--
--                                  nvl(SUM(s.sale_value), 0)   sale_value,
--
--                                  replace(s.hs_code, '.', '') sl_exmp_hs_code,
--
--                                  u.Uom_Id,
--
--                                  s.form_id                   form_id_sl_exmp
--
--                              FROM
--
--                                       IRIS_STRV.form_sale_invoices s inner join IRIS_STRV.sa_vat_uom u on s.measurement_code = u.uom_id
--
--                              WHERE
--
--                                      s.org_id = 1
--
--                                  AND s.doc_type_id = 4
--
--                                  AND s.form_id = P_FORM_ID
--
--                                  AND s.rate_id IN ( 28, 133 )
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1
--
--                              GROUP BY
--
--                                  replace(s.hs_code, '.', ''),u.Uom_Id,
--
--                                  s.form_id
--
--                          ) sl_exmp ON ( pur.form_id_pur = sl_exmp.form_id_sl_exmp
--
--                                         AND pur.pur_hs_code = sl_exmp.sl_exmp_hs_code
--
--                                         AND pur.Uom_Id = sl_exmp.Uom_Id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(s.quantity), 0)     sale_qty,
--
--                                  nvl(SUM(s.sale_value), 0)   sale_value,
--
--                                  replace(s.hs_code, '.', '') sl_zero_hs_code,
--
--                                  u.uom_id,
--
--                                  s.form_id                   form_id_sl_zero
--
--                              FROM
--
--                                       IRIS_STRV.form_sale_invoices s  inner join IRIS_STRV.sa_vat_uom u on s.measurement_code = u.uom_id
--
-- 
--
--                              WHERE
--
--                                      s.org_id = 1
--
--                                  AND s.doc_type_id = 4
--
--                                  AND s.form_id = P_FORM_ID
--
--                                  AND s.rate_id IN ( 21, 131, 266, 269, 280,
--
--                                                     308, 654, 727, 1028 )
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1                  
--
--                              GROUP BY
--
--                                  replace(s.hs_code, '.', ''),u.uom_id,
--
--                                  form_id
--
--                          ) sl_zero ON ( pur.form_id_pur = sl_zero.form_id_sl_zero
--
--                                         AND pur.pur_hs_code = sl_zero.sl_zero_hs_code
--
--                                         AND pur.uom_id = sl_zero.uom_id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_cr,
--
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
--
--                                  replace(p.hs_code, '.', '')          diff_hs_code_cr,
--
--                                  u.uom_id,
--
--                                  p.form_id                            form_id_cr
--
--                              FROM
--
--                                       IRIS_STRV.form_dcn_details p  inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id
--
--                              WHERE
--
--                                      p.org_id = 1
--
--                                  AND p.doc_type_id = 10
--
--                                  AND p.annexure_id = 3
--
--                                  AND p.tax_type_id = 1
--
--                                  AND p.form_id = P_FORM_ID
--
--                                  AND p.rate_id NOT IN ( 21, 28, 131, 133, 266,
--
--                                                         269, 280, 308, 654, 727,
--
--                                                         1028 )
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1                       
--
--                              GROUP BY
--
--                                  replace(p.hs_code, '.', ''),u.uom_id,
--
--                                  form_id
--
--                          ) cdt_sale_excl_ex ON ( sl_excl_ex.form_id_sl_excl_ex = cdt_sale_excl_ex.form_id_cr
--
--                                                  AND sl_excl_ex.sl_excl_ex_hs_code = cdt_sale_excl_ex.diff_hs_code_cr
--
--                                                  AND sl_excl_ex.uom_id = cdt_sale_excl_ex.uom_id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_cr,
--
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
--
--                                  replace(p.hs_code, '.', '')          diff_hs_code_cr,
--
--                                  u.uom_id,
--
--                                  p.form_id                            form_id_cr
--
--                              FROM
--
--                                       IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id
--
--                              WHERE
--
--                                      p.org_id = 1
--
--                                  AND p.doc_type_id = 10
--
--                                  AND p.annexure_id = 3
--
--                                  AND p.tax_type_id = 1
--
--                                  AND p.form_id = P_FORM_ID
--
--                                  AND p.rate_id IN ( 28, 133 )
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1
--
--                              GROUP BY
--
--                                  replace(p.hs_code, '.', ''),u.uom_id,
--
--                                  form_id
--
--                          ) cdt_sale_exmpt ON ( sl_exmp.form_id_sl_exmp = cdt_sale_exmpt.form_id_cr
--
--                                                AND sl_exmp.sl_exmp_hs_code = cdt_sale_exmpt.diff_hs_code_cr
--
--                                                AND sl_exmp.uom_id = cdt_sale_exmpt.uom_id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_cr,
--
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_cr,
--
--                                  replace(p.hs_code, '.', '')          diff_hs_code_cr,
--
--                                  u.uom_id,
--
--                                  p.form_id                            form_id_cr
--
--                              FROM
--
--                                       IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id
--
--                              WHERE
--
--                                      p.org_id = 1
--
--                                  AND p.doc_type_id = 10
--
--                                  AND p.annexure_id = 3
--
--                                  AND p.tax_type_id = 1
--
--                                  AND p.form_id = P_FORM_ID
--
--                                  AND p.rate_id IN ( 21, 131, 266, 269, 280,
--
--                                                     308, 654, 727, 1028 )
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1                   
--
--                              GROUP BY
--
--                                  replace(p.hs_code, '.', ''),u.uom_id,
--
--                                  form_id
--
--                          ) cdt_sale_zero ON ( sl_zero.form_id_sl_zero = cdt_sale_zero.form_id_cr
--
--                                               AND sl_zero.sl_zero_hs_code = cdt_sale_zero.diff_hs_code_cr
--
--                                               AND sl_zero.uom_id = cdt_sale_zero.uom_id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_dr,
--
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,
--
--                                  replace(p.hs_code, '.', '')          diff_hs_code_dbt,
--
--                                  u.uom_id,
--
--                                  form_id                              form_id_dbt
--
--                              FROM
--
--                                       IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id
--
--                              WHERE
--
--                                      p.org_id = 1
--
--                                  AND p.doc_type_id = 9
--
--                                  AND p.annexure_id = 3
--
--                                  AND p.tax_type_id = 3
--
--                                  AND p.form_id = P_FORM_ID
--
--                                  AND p.rate_id NOT IN ( 21, 28, 131, 133, 266,
--
--                                                         269, 280, 308, 654, 727,
--
--                                                         1028 )
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1                         
--
--                              GROUP BY
--
--                                  replace(p.hs_code, '.', ''),u.uom_id,
--
--                                  p.form_id
--
--                          ) dbt_sale_excl_exmp ON ( sl_excl_ex.form_id_sl_excl_ex = dbt_sale_excl_exmp.form_id_dbt
--
--                                                    AND sl_excl_ex.sl_excl_ex_hs_code = dbt_sale_excl_exmp.diff_hs_code_dbt
--
--                                                    AND sl_excl_ex.uom_id = dbt_sale_excl_exmp.uom_id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_dr,
--
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,
--
--                                  replace(p.hs_code, '.', '')          diff_hs_code_dbt,
--
--                                  u.uom_id,
--
--                                  form_id                              form_id_dbt
--
--                              FROM
--
--                                       IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id
--
--                              WHERE
--
--                                      p.org_id = 1
--
--                                  AND p.doc_type_id = 9
--
--                                  AND p.annexure_id = 3
--
--                                  AND p.tax_type_id = 3
--
--                                  AND p.form_id = P_FORM_ID
--
--                                  AND p.rate_id IN ( 28, 133 )
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1
--
--                              GROUP BY
--
--                                  replace(p.hs_code, '.', ''),u.uom_id,
--
--                                  p.form_id
--
--                          ) dbt_sale_exmp ON ( sl_exmp.form_id_sl_exmp = dbt_sale_exmp.form_id_dbt
--
--                                               AND sl_exmp.sl_exmp_hs_code = dbt_sale_exmp.diff_hs_code_dbt
--
--                                               AND sl_exmp.uom_id = dbt_sale_exmp.uom_id)
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(abs(p.diff_qty)), 0)         diff_qty_dr,
--
--                                  nvl(SUM(abs(p.diff_valueexstax)), 0) diff_value_dr,
--
--                                  replace(p.hs_code, '.', '')          diff_hs_code_dbt,
--
--                                  u.uom_id,
--
--                                  form_id                              form_id_dbt
--
--                              FROM
--
--                                       IRIS_STRV.form_dcn_details p inner join IRIS_STRV.sa_vat_uom u on p.measurement_code = u.uom_id
--
--                              WHERE
--
--                                      p.org_id = 1
--
--                                  AND p.doc_type_id = 9
--
--                                  AND p.annexure_id = 3
--
--                                  AND p.tax_type_id = 3
--
--                                 AND p.form_id = P_FORM_ID
--
--                                  AND p.rate_id IN ( 21, 131, 266, 269, 280,
--
--                                                     308, 654, 727, 1028 )
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1                  
--
--                              GROUP BY
--
--                                  replace(p.hs_code, '.', ''),u.uom_id,
--
--                                  p.form_id
--
--                          ) dbt_sale_zero ON ( sl_zero.form_id_sl_zero = dbt_sale_zero.form_id_dbt
--
--                                               AND sl_zero.sl_zero_hs_code = dbt_sale_zero.diff_hs_code_dbt
--
--                                               AND sl_zero.uom_id = dbt_sale_zero.uom_id)
--
-- 
--
--                          FULL OUTER JOIN (
--
--                              SELECT
--
--                                  nvl(SUM(s.qty), 0)        exp_qty,
--
--                                  nvl(SUM(s.gd_value), 0)   exp_value,
--
--                                  replace(hs_code, '.', '') exp_hs_code,
--
--                                  u.uom_id,
--
--                                  form_id                   form_id_exp
--
--                              FROM
--
--                                  IRIS_STRV.form_export_details s inner join IRIS_STRV.sa_uom_hscode h on replace(s.hs_code,'.','') = replace(h.item_desc_code,'.','')
--
--                                  inner join IRIS_STRV.sa_vat_uom u on u.uom_id = h.uom_id
--
--                              WHERE
--
--                                      1 = 1--org_id = 1
--
-- 
--
--                                  AND form_id = P_FORM_ID
--
--                                  AND U.CATEGORY = 3
--
--                                  AND U.ISACTIVE = 1 
--                                  AND NVL(U.IS_ALTERNATIVE, 0) = 0
--
--                              GROUP BY
--
--                                  replace(hs_code, '.', ''),u.uom_id,
--
--                                  form_id
--
--                          ) sl_export ON ( pur.form_id_pur = sl_export.form_id_exp
--
--                                           AND pur.pur_hs_code = sl_export.exp_hs_code
--
--                                           AND pur.uom_id = sl_export.uom_id )                            
--
--                      GROUP BY
--
--                          coalesce(pur.form_id_pur, imp.form_id_imp, cdt_pur.form_id_cr, dbt_pur.form_id_dbt, sl_excl_ex.form_id_sl_excl_ex,
--
--                                   sl_exmp.form_id_sl_exmp, sl_zero.form_id_sl_zero, sl_export.form_id_exp, cdt_sale_excl_ex.form_id_cr,
--
--                                   cdt_sale_exmpt.form_id_cr,
--
--                                  cdt_sale_zero.form_id_cr, dbt_sale_excl_exmp.form_id_dbt, dbt_sale_exmp.form_id_dbt, dbt_sale_zero.
--
--                                   form_id_dbt),
--
--                          coalesce(pur.pur_hs_code, imp.imp_hs_code, cdt_pur.diff_hs_code_cr, dbt_pur.diff_hs_code_dbt, sl_excl_ex.sl_excl_ex_hs_code,
--
--                                   sl_exmp.sl_exmp_hs_code, sl_zero.sl_zero_hs_code, sl_export.exp_hs_code, cdt_sale_excl_ex.diff_hs_code_cr,
--
--                                   cdt_sale_exmpt.diff_hs_code_cr,
--
--                                   cdt_sale_zero.diff_hs_code_cr, dbt_sale_excl_exmp.diff_hs_code_dbt, dbt_sale_exmp.diff_hs_code_dbt,
--
--                                   dbt_sale_zero.diff_hs_code_dbt),
--
--                          coalesce(pur.uom_id, imp.uom_id, cdt_pur.uom_id, dbt_pur.uom_id, sl_excl_ex.uom_id,
--
--                                   sl_exmp.uom_id, sl_zero.uom_id, sl_export.uom_id, cdt_sale_excl_ex.uom_id,
--
--                                   cdt_sale_exmpt.uom_id,
--
--                                   cdt_sale_zero.uom_id, dbt_sale_excl_exmp.uom_id, dbt_sale_exmp.uom_id,
--
--                                   dbt_sale_zero.uom_id)        
--
-- 
--
--                  ) z
--
--                  INNER JOIN IRIS_STRV.sa_vat_item_desc_code r ON ( replace(z.hs_code, '.', '') = replace(r.item_desc_code, '.', '')
--                                                                    AND r.end_date IS NULL
--                                                                    AND r.annexure_id = 3
--                                                                    AND r.org_id = 1
--                                                                    AND r.item_desc_code NOT LIKE '98%' )
--                  )
--
--    b ON ( a.form_id = b.form_id
--           AND a.hs_code = b.hs_code
--           AND a.item_type = b.item_desc_id
--           AND a.uom_id = b.uom_id )
--    
--    WHEN MATCHED THEN UPDATE
--    SET a.purchase_quantity_period = b.pur_qty,
--        a.purchase_value_period = b.pur_value,
--        a.sale_value_ds_period = b.sl_excl_ex_value,
--        a.sale_quantity_ds_period = b.sl_excl_ex_qty,
--        a.sale_value_exm_period = b.sl_exmpt_value,
--        a.sale_quantity_exm_period = b.sl_exmpt_qty,
--        a.sale_value_dze_period = b.sl_zero_value,
--        a.sale_quantity_dze_period = b.sl_zero_qty,
--        a.closing_quantity = ( ( nvl(a.opening_quantity, 0) + nvl(b.pur_qty, 0) ) - ( nvl(b.sl_excl_ex_qty, 0) + nvl(b.sl_exmpt_qty, 0) +
--        nvl(b.sl_zero_qty, 0) ) ),
--        a.remarks = 'Data updated as per sale, import, purchase and exports having records already exists.'
--
--    WHEN NOT MATCHED THEN
--    INSERT (
--
--        a.form_id,
--        a.hs_code,
--        a.item_code,
--        a.uom_id,
--        a.rate_id,
--        a.cat_id,
--        a.item_type,
--        a.item_desc,
--        a.rate_value,
--        a.case_status_code,
--        a.opening_value,
--        a.opening_quantity,
--        a.purchase_value_period,
--        a.purchase_quantity_period,
--        a.sale_value_ds_period,
--        a.sale_quantity_ds_period,
--        a.sale_value_exm_period,
--        a.sale_quantity_exm_period,
--        a.sale_value_dze_period,
--        a.sale_quantity_dze_period,
--        a.closing_quantity,
--        a.medium_code,
--        a.file_id,
--        a.isfromprevious,
--        a.inserted_by,
--        a.inserted_date,
--        a.updated_by,
--        a.updated_date,
--        a.case_stage_code,
--        a.isactive,
--        a.rec_status,
--        a.prev_prm_id,
--        a.remarks,
--        a.stock_source,
--        a.stock_status,
--        a.org_id )
--
--    VALUES
--
--        ( b.form_id,
--          b.hs_code,
--          b.hs_code,
--          b.uom_id,
--        NULL,
--        NULL,
--          b.item_desc_id,
--          b.item_desc,
--        NULL,
--        2,
--        NULL,
--        NULL,
--          b.pur_value,
--          b.pur_qty,
--          b.sl_excl_ex_value,
--          b.sl_excl_ex_qty,
--          b.sl_exmpt_value,
--          b.sl_exmpt_qty,
--          b.sl_zero_value,
--          b.sl_zero_qty,
--        ( ( 0 + nvl(b.pur_qty, 0) ) - ( nvl(b.sl_excl_ex_qty, 0) + nvl(b.sl_exmpt_qty, 0) + nvl(b.sl_zero_qty, 0) ) ),
--        NULL,
--        NULL,
--        NULL,
--          v_registration_no,
--          sysdate,
--        NULL,
--        NULL,
--        1,
--        1,
--        0,
--        NULL,
--        'Data inserted as per sale, import, purchase and exports having records not already exists.',
--        NULL,
--        NULL,
--        1 );                                                                   
--
--commit;
--
--EXCEPTION WHEN OTHERS THEN
--
--IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.CALCULATE_ANNEX_H1');
--
--ROLLBACK;
--
-- 
--
--end CALCULATE_ANNEX_H1;                            

--PROCEDURE POS_INOVICE_FEE_COUNT (p_form_id in Number) As
-- 
--  V_INV NUMBER;
--  V_REG_NO VARCHAR2(25);
--  V_PERIOD_START_DATE DATE;
--  V_PERIOD_END_DATE DATE;
--  Begin
--  
--  SELECT REGISTRATION_NO, PERIOD_START_DATE, PERIOD_END_DATE INTO V_REG_NO,  V_PERIOD_START_DATE, V_PERIOD_END_DATE
--  FROM IRIS.WORKFLOW 
--  WHERE transaction_id = p_form_id;
--  
--  IF V_PERIOD_START_DATE>='01-MAR-22' THEN
--      
--      IF V_PERIOD_START_DATE<='01-MAR-22' THEN
--          
--          SELECT SUM(INVOICES) INTO V_INV 
--          FROM IMSDB.POS_INVOICE_COUNT@ods
--          WHERE REGISTRATION_NO =V_REG_NO 
--          AND TAX_PERIOD<=202203;
--          
--      ELSE
--      
--      SELECT SUM(INVOICES) INTO V_INV FROM IMSDB.POS_INVOICE_COUNT@ods
--      WHERE REGISTRATION_NO =V_REG_NO AND TO_DATE(TAX_PERIOD,'YYYYMM') BETWEEN V_PERIOD_START_DATE AND V_PERIOD_END_DATE;
--      
--      END IF;
--      
--      MERGE INTO IRIS.WF_DATA A
--      USING ( SELECT V_INV COL_C, p_form_id TRANSACTION_ID, '100402' AMOUNT_CODE FROM DUAL) B
--      ON (A.TRANSACTION_ID=B.TRANSACTION_ID AND A.AMOUNT_CODE=B.AMOUNT_CODE )
--      WHEN MATCHED THEN UPDATE SET A.COL_C=B.COL_C
--      WHEN NOT MATCHED THEN INSERT  (A.TRANSACTION_ID,A.AMOUNT_CODE,A.COL_C,A.SOURCE_REGISTRATION_NO_A,A.SOURCE_REGISTRATION_NO_B)
--        VALUES (B.TRANSACTION_ID,B.AMOUNT_CODE,B.COL_C,0,0);
--      
--     Commit;
--     
-- END IF;
-- 
-- EXCEPTION WHEN OTHERS THEN
--  IRIS.APP_OPTIONS.LOG_BUG( 'Form ID = '||p_Form_ID||', ERROR-'||SQLERRM,'SYSTEM','ST_RTN_CALCULATION.POS_INOVICE_FEE_COUNT');
--          ROLLBACK;     
--  End POS_INOVICE_FEE_COUNT;
   
/* Procedure Update_WF_Data(p_form_id in Number) As
  vCrDisallowed Number;
  Begin
              
            ST_RTN_CALCULATION.Form_7ABC_Calculation(p_form_id);
            --
            ST_RTN_CALCULATION.credit_disallowed_input(p_form_id,vCrDisallowed);
            --
            ST_RTN_CALCULATION.Update_Form_Purchases(p_form_id);
            ST_RTN_CALCULATION.Update_Form_Import(p_form_id);
            ST_RTN_CALCULATION.Update_Form_Sales(p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100219 (p_form_id);
            ST_RTN_CALCULATION.Update_Form_Export(p_form_id);
            ST_RTN_CALCULATION.Update_Annex_P(p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100104 (p_form_id);
            
            ST_RTN_CALCULATION.Update_Amount_code_100105(p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100226(p_form_id);
            ST_RTN_CALCULATION.Update_CBF_FROM_PREV_TAXPERIOD(p_form_id);
            --ST_RTN_CALCULATION.Update_DCN_PI(p_form_id);
            --ST_RTN_CALCULATION.Update_DCN_SI(p_form_id);
            ST_RTN_CALCULATION.Update_Amount_Code_100109 (p_form_id);
          --  ST_RTN_CALCULATION.Calculate_7ABC (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100108 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100205 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100211 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100401 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100302 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100303 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100305 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100309 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100404 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100406 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_200101 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_200201 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_200301 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_200302 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100501 (p_form_id);
           -- ST_RTN_CALCULATION.POS_INOVICE_FEE_COUNT (p_form_id);
            
            Commit;
  End Update_WF_Data;*/
 Procedure Update_WF_Data(p_form_id in Number) As
  vCrDisallowed Number;
  v_task_code varchar2(10);
  v_org_id_csv varchar2(50);
  v_eligible_for_h1 number;
  v_eligible_for_j number;
  
  Begin
           BEGIN
           select task_code into v_task_code from iris.workflow where transaction_id = p_form_id and case_stage_code = 1;
            exception when others then
             v_task_code := '0';
             return;
             end;
             
             select  nvl(r.org_id_csv,1) into v_org_id_csv
             from iris.workflow w join iris.registration r on (W.REGISTRATION_NO = r.registration_no)
             where w.transaction_id = p_form_id;
             
--ADD in begin
    select count(*)
      into v_eligible_for_h1
      from iris.registration r
      join iris.workflow w
        on (r.registration_no = w.registration_no)
     where w.transaction_id = p_form_id
       and (r.bus_act_iris Not like '%1%'
       and (r.bus_act_iris like '%2%' OR r.bus_act_iris like '%4%' OR r.bus_act_iris like '%5%'));
       
select count(*) into v_eligible_for_j
from iris.registration r join iris.workflow w on (r.registration_no = w.registration_no)
where w.transaction_id = p_form_id
and r.bus_act_iris like '%1%';


            
            if v_task_code  in ( '2171','2172','2174','2192','2193','2194') then
            ST_RTN_CALCULATION.Form_7ABC_Calculation(p_form_id);
            end if;
            ST_RTN_CALCULATION.Update_Amount_Code_100206(p_form_id);
            --
            ST_RTN_CALCULATION.credit_disallowed_input(p_form_id,vCrDisallowed);
            --
            ST_RTN_CALCULATION.Update_Form_Purchases(p_form_id);
            ST_RTN_CALCULATION.Update_Form_Import(p_form_id);
            ST_RTN_CALCULATION.Update_Form_Sales(p_form_id);
            ST_RTN_CALCULATION.Annex_G_Calculation_Discos (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100219 (p_form_id);
            ST_RTN_CALCULATION.Update_Form_Export(p_form_id);
            ST_RTN_CALCULATION.Update_Annex_P(p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100104 (p_form_id);
            ST_RTN_CALCULATION.Update_Annex_I_Data  (p_form_id);   
            ST_RTN_CALCULATION.Update_Amount_code_100105(p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100226(p_form_id);
            

            ST_RTN_CALCULATION.Update_CBF_FROM_PREV_TAXPERIOD(p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100107 (p_form_id);

            --ST_RTN_CALCULATION.Update_DCN_PI(p_form_id);
            --ST_RTN_CALCULATION.Update_DCN_SI(p_form_id);
            ST_RTN_CALCULATION.Update_Amount_Code_100109 (p_form_id);
          --  ST_RTN_CALCULATION.Calculate_7ABC (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100108 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100205 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100211 (p_form_id);
            --ST_RTN_CALCULATION.Update_Amount_code_100401 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100302 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100303 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100305 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100401 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100309 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100404 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_100406 (p_form_id);
       --    if v_task_code = '2171' then
            ST_RTN_CALCULATION.Update_Amount_code_200101 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_200201 (p_form_id);
            ST_RTN_CALCULATION.Update_Amount_code_200301 (p_form_id);
            ST_RTN_CALCULATION.POS_INOVICE_FEE_COUNT (p_form_id);
       --    end if;
            ST_RTN_CALCULATION.Update_Amount_code_200302 (p_form_id);
            -- ST_RTN_CALCULATION.Calculate_Annex_J (p_form_id);
            if v_eligible_for_j > 0 then

ST_RTN_CALCULATION.Calculate_Annex_J (p_form_id);

end if;
             if v_eligible_for_h1 > 0 then
ST_RTN_CALCULATION.CALCULATE_ANNEX_H1 (P_FORM_ID);
end if;
            ST_RTN_CALCULATION.Update_Amount_code_100501 (p_form_id);
            
            if v_org_id_csv <> '1' then 
            ST_RTN_CALCULATION_PRA.update_WF_DATA(p_form_id);
            ST_RTN_CALCULATION_KPRA.update_WF_DATA(p_form_id);
            ST_RTN_CALCULATION_BRA.update_WF_DATA(p_form_id);
            ST_RTN_CALCULATION_SRB.update_WF_DATA(p_form_id);
            end if;
           
            
            Commit;
  End Update_WF_Data; 

END ST_RTN_CALCULATION;