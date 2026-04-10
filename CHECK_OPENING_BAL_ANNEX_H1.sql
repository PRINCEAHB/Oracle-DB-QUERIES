CREATE OR REPLACE PROCEDURE IRIS_STRV.CHECK_OPENING_BAL_ANNEX_H1
            (P_FORM_ID          NUMBER,
            P_HSCODE            VARCHAR2,
            P_Uom_ID            NUMBER,
            P_OPENING_QTY       OUT NUMBER,
            P_OPENING_BAL       OUT NUMBER,          
            p_msg               OUT VARCHAR2,
            p_qty_flag          OUT NUMBER,
            p_Value_flag        OUT NUMBER) AS
           
V_PREV_TRANSACTION_ID NUMBER;
V_OPENING_QTY number;
V_OPENING_BAL number;
v_registration_no VARCHAR2(20);
v_tax_period VARCHAR2(6);

BEGIN
 
BEGIN

Select registration_no,to_char(period_start_date,'YYYYMM') into v_registration_no,v_tax_period
      from IRIS.WORKFLOW
     where transaction_id = P_FORM_ID AND CASE_STAGE_CODE=1;

BEGIN
Select  nvl(max(w.transaction_id),0)
  Into V_PREV_TRANSACTION_ID
  From IRIS.Workflow W
 WHERE W.Case_Stage_Code =2
   and W.Case_Status_Code=2
   and w.registration_no = v_registration_no
   and to_char(w.period_start_date,'YYYYMM') = to_char(add_months(to_Date(to_char(v_tax_period),'YYYYMM'),-1),'YYYYMM');
     
    EXCEPTION WHEN NO_DATA_FOUND THEN
      IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || 
                                   ',V_PREV_TRANSACTION_ID = '||V_PREV_TRANSACTION_ID ||
                                   ', ERROR-' ||SQLERRM,
                                   'SYSTEM',
                                   'CHECK_OPENING_BAL_ANNEX_H1');
     V_PREV_TRANSACTION_ID := 0;
END;

BEGIN
SELECT NVL(CLOSING_QUANTITY, 0), NVL(CLOSING_VALUE, 0)
    INTO P_OPENING_QTY, P_OPENING_BAL
    FROM IRIS_STRV.FORM_PRM1_DETAILS
    WHERE FORM_ID = V_PREV_TRANSACTION_ID
    AND HS_CODE = P_HSCODE
    AND UOM_ID=P_Uom_ID;
   
EXCEPTION WHEN NO_DATA_FOUND THEN
  IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || 
                               ',P_OPENING_QTY = '|| P_OPENING_QTY ||
                               ', P_OPENING_BAL = '|| P_OPENING_BAL ||
                               ', ERROR-' || SQLERRM,
                               'SYSTEM',
                               'CHECK_OPENING_BAL_ANNEX_H1');
   P_OPENING_QTY := 0;
   P_OPENING_BAL := 0;
END;      
   
    IF to_number(IRIS.app_options.get_option('ANNEX_J_H1_OPENING')) >= to_number(v_tax_period) then

      p_value_flag := 0;
      P_MSG  := 'Success';

    ELSE
     
      if P_OPENING_BAL > 0 then

         p_value_flag := 1;
         P_MSG  := 'Success';

    END IF;
   
    END IF;
   
    IF P_OPENING_QTY > 0 THEN
     
         p_qty_flag := 1;
         P_MSG  := 'Success';
         
     ELSE
       
         p_qty_flag := 0;
         P_MSG  := 'Success';
       
    END IF;
     

  EXCEPTION
    WHEN OTHERS THEN
      
      IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || 
                                   ',P_OPENING_QTY = '|| P_OPENING_QTY ||
                                   ', P_OPENING_BAL = '|| P_OPENING_BAL || 
                                   ',P_MSG = '||'Failure' ||
                                   ', ERROR-' || SQLERRM,
                                   'SYSTEM',
                                   'CHECK_OPENING_BAL_ANNEX_H1');
                               
      P_OPENING_BAL   := 0;
      P_OPENING_QTY := 0;
      P_MSG           := 'Failure';
      P_QTY_FLAG          := 1;
      P_VALUE_FLAG        := 1;

  END;



end;
