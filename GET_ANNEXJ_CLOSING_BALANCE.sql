CREATE OR REPLACE PROCEDURE IRIS_STRV.GET_ANNEXJ_CLOSING_BALANCE(P_Transaction_Id IN NUMBER,
                                                                     P_HS_CODE        IN VARCHAR2,
                                                                     P_UOM_ID         IN NUMBER,
                                                                     P_Closing_qty    OUT NUMBER,
                                                                     P_closing_value  OUT NUMBER,
                                                                     p_msg            OUT VARCHAR2,
                                                                     p_qty_flag       OUT NUMBER,
                                                                     p_value_flag     OUT NUMBER) AS

  v_tax_period      VARCHAR2(8);
  v_prev_transaction_id  NUMBER := 0;
  v_registration_no VARCHAR2(13);

BEGIN
  --------------Get ST_TAX_PERIOD -----------------------------

  Select to_char(period_start_date, 'YYYYMM'), registration_no
    into v_tax_period, v_registration_no
    from IRIS.WORKFLOW
   where transaction_id = P_Transaction_Id;

  BEGIN
    Select nvl(max(w.transaction_id), 0)
      into v_prev_transaction_id
      From IRIS.Workflow W
     WHERE W.Case_Stage_Code = 2
       and W.Case_Status_Code = 2
       AND W.registration_no = v_registration_no
       and task_code in (2171, 2172, 2192, 2193, 2175)
       and to_char(period_start_date, 'YYYYMM') =
           to_char(add_months(to_Date(to_char(v_tax_period), 'YYYYMM'), -1),
                   'YYYYMM');
                   
   EXCEPTION WHEN NO_DATA_FOUND THEN
      IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || 
                                   ',V_PREV_TRANSACTION_ID = '||V_PREV_TRANSACTION_ID ||
                                   ', ERROR-' ||SQLERRM,
                                   'SYSTEM',
                                   'GET_ANNEXJ_CLOSING_BALANCE');
     v_prev_transaction_id := 0;
     
    END;                
    
    begin
      
    select nvl(sum(NVL(QTY_IN_CLOSING_BALANCE, 0)), 0),
           nvl(SUM(NVL(VALUE_CLOSING_STOCK, 0)), 0)
      Into P_Closing_qty, P_closing_value
      From IRIS_STRV.form_srps_details
     where form_id = v_prev_transaction_id
       AND REPLACE(HS_CODE, '.') = REPLACE(P_HS_CODE, '.')
       AND UOM_ID=P_UOM_ID;
       
     EXCEPTION WHEN NO_DATA_FOUND THEN
      IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || 
                                   ',P_Closing_qty = '||P_Closing_qty ||
                                   ',P_closing_value = '||P_closing_value ||
                                   ', ERROR-' ||SQLERRM,
                                   'SYSTEM',
                                   'GET_ANNEXJ_CLOSING_BALANCE');
     P_Closing_qty := 0;
     P_closing_value : 0;
     
    END;           


    IF to_number(IRIS.app_options.get_option('ANNEX_J_H1_OPENING')) >= to_number(v_tax_period) then

      p_value_flag := 0;
      P_MSG  := 'Success';

    ELSE
      
      if P_Closing_value > 0 then

         p_value_flag := 1;
         P_MSG  := 'Success';

    END IF;
    
    END IF;
    
    IF P_Closing_qty > 0 THEN
      
         p_qty_flag := 1;
         P_MSG  := 'Success';
         
     ELSE
       
         p_qty_flag := 0;
         P_MSG  := 'Success';
       
    END IF;
    
      

  EXCEPTION
    WHEN OTHERS THEN
      IRIS.APP_OPTIONS.LOG_BUG('Form ID = ' || p_Form_ID || 
                                   ',P_Closing_qty = '||P_Closing_qty ||
                                   ',P_closing_value = '||P_closing_value ||
                                   ',P_MSG = '||'Failure' ||
                                   ', ERROR-' ||SQLERRM,
                                   'SYSTEM',
                                   'GET_ANNEXJ_CLOSING_BALANCE');
                                   
      P_Closing_qty   := 0;
      P_closing_value := 0;
      P_MSG           := 'Failure';
      P_QTY_FLAG          := 1;
      P_VALUE_FLAG        := 1;

  END;

END GET_ANNEXJ_CLOSING_BALANCE;
