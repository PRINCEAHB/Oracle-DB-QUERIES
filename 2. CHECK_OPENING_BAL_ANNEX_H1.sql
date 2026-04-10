CREATE OR REPLACE PROCEDURE IRIS_STRV.CHECK_OPENING_BAL_ANNEX_H1
(
    P_FORM_ID      NUMBER,
    P_HSCODE       VARCHAR2,
    P_UOM_ID       NUMBER,
    P_OPENING_QTY  OUT NUMBER,
    P_OPENING_BAL  OUT NUMBER,
    P_MSG          OUT VARCHAR2,
    P_QTY_FLAG     OUT NUMBER,
    P_VALUE_FLAG   OUT NUMBER
) AS
    V_PREV_TRANSACTION_ID NUMBER := 0;
    V_REGISTRATION_NO     VARCHAR2(20);
    V_TAX_PERIOD          VARCHAR2(6);
    V_PREV_REC_EXISTS     NUMBER := 0;
BEGIN
    /* Default outputs */
    P_OPENING_QTY := 0;
    P_OPENING_BAL := 0;
    P_QTY_FLAG    := 0;
    P_VALUE_FLAG  := 0;
    P_MSG         := 'Success';

    /* Get registration & period */
    BEGIN
        SELECT registration_no,
               TO_CHAR(period_start_date,'YYYYMM')
        INTO   V_REGISTRATION_NO,
               V_TAX_PERIOD
        FROM   IRIS.WORKFLOW
        WHERE  transaction_id = P_FORM_ID
        AND    case_stage_code = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_MSG := 'Failure';
            RETURN;
    END;

    /* Get previous transaction */
    SELECT NVL(MAX(w.transaction_id),0)
    INTO   V_PREV_TRANSACTION_ID
    FROM   IRIS.workflow w
    WHERE  w.case_stage_code  = 2
    AND    w.case_status_code = 2
    AND    w.registration_no = V_REGISTRATION_NO
    AND    TO_CHAR(w.period_start_date,'YYYYMM') =
           TO_CHAR(ADD_MONTHS(TO_DATE(V_TAX_PERIOD,'YYYYMM'),-1),'YYYYMM');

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
        INTO   P_OPENING_QTY,
               P_OPENING_BAL
        FROM   IRIS_STRV.FORM_PRM1_DETAILS
        WHERE  form_id = V_PREV_TRANSACTION_ID
        AND    hs_code = P_HSCODE
        AND    uom_id  = P_UOM_ID;
    END IF;

    /* Value flag logic */
    IF TO_NUMBER(IRIS.app_options.get_option('ANNEX_J_H1_OPENING')) < TO_NUMBER(V_TAX_PERIOD)
       AND P_OPENING_BAL > 0 THEN
        P_VALUE_FLAG := 1;
    END IF;

    /* Quantity flag logic */
    IF P_OPENING_QTY > 0 OR V_PREV_REC_EXISTS > 0 THEN
        P_QTY_FLAG := 1;
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        IRIS.APP_OPTIONS.LOG_BUG(
            'Form ID=' || P_FORM_ID ||
            ', ERROR=' || SQLERRM,
            'SYSTEM',
            'CHECK_OPENING_BAL_ANNEX_H1'
        );

        P_OPENING_QTY := 0;
        P_OPENING_BAL := 0;
        P_QTY_FLAG    := 0;
        P_VALUE_FLAG  := 0;
        P_MSG         := 'Failure';
END;
/
