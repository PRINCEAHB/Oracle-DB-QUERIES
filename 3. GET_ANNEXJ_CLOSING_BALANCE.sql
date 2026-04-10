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
  V_PREV_REC_EXISTS NUMBER;

BEGIN

  /* Default outputs */
    P_Closing_qty := 0;
    P_closing_value := 0;
    P_QTY_FLAG    := 0;  --Enable
    P_VALUE_FLAG  := 0;  --Enable
    P_MSG         := 'Success';
	
  --------------Get ST_TAX_PERIOD -----------------------------
  BEGIN
  Select to_char(period_start_date, 'YYYYMM'), registration_no
    into v_tax_period, v_registration_no
    from IRIS.WORKFLOW
   where transaction_id = P_Transaction_Id;
   
   EXCEPTION
        WHEN NO_DATA_FOUND THEN
        P_MSG := 'Failure';
        RETURN;
    END;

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
      
    /* Check previous record */
    SELECT COUNT(*)
    INTO   V_PREV_REC_EXISTS
    FROM   IRIS_STRV.FORM_PRM1_DETAILS
    WHERE  form_id = V_PREV_TRANSACTION_ID
    AND    hs_code = P_HSCODE
    AND    uom_id  = P_UOM_ID;

    /* Fetch opening values if record exists */
    IF V_PREV_REC_EXISTS > 0 THEN
	
        SELECT NVL(closing_quantity,0),
               NVL(closing_value,0)
        INTO   P_Closing_qty,
               P_Closing_value
        FROM   IRIS_STRV.FORM_PRM1_DETAILS
        WHERE  form_id = V_PREV_TRANSACTION_ID
        AND    hs_code = P_HSCODE
        AND    uom_id  = P_UOM_ID;
		
    END IF;


     /* Value flag logic */
    IF TO_NUMBER(DEV_IRIS.app_options.get_option('ANNEX_J_H1_OPENING')) <= TO_NUMBER(V_TAX_PERIOD)
       AND P_Closing_value > 0 THEN
        P_VALUE_FLAG := 1;  --Disable
		P_MSG := 'Success';
    ELSE
        P_VALUE_FLAG := 0;	--Enable
		P_MSG := 'Success';
    END IF;

    /* Quantity flag logic */
    IF P_Closing_qty > 0 OR V_PREV_REC_EXISTS > 0 THEN
        P_QTY_FLAG := 1; --Disable
		P_MSG := 'Success';
	ELSE
        P_QTY_FLAG := 0; --Enable
        P_MSG := 'Success';		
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
      P_QTY_FLAG          := 1;  --Disable
      P_VALUE_FLAG        := 1;  --Disable

  END;

END GET_ANNEXJ_CLOSING_BALANCE;
