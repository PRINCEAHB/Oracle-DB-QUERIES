select * from Customs_Import_Main WHERE TRACKING_ID IN (25383576)

select sum(duty_amount)
from GD_ITEM_SECUIRTY_DETAILS where tracking_id IN (26745715) and DUTY_ID in (9,10,11) --group by DUTY_ID

select SALES_TAX, GENERAL_SALES_TAX, ADDITIONAL_SALES_TAX
from IMPORT_header_ALL_NEW  where tracking_id IN (26745715)

select  sum(SALES_TAX),sum(GENSALETAX),sum(ADDSALETAX) 
from IMPORT_DETAIL_ALL_NEW  WHERE TRACKING_ID IN (26745715) 


select 243555 - 9241557





