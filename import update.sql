UPDATE Customs_Import_Main SET  Declaration_Type_ID = 47, Tracking_ID =16554699, Declaration_Type_Description = 'Home Consumption'
  WHERE GD_ID = 261782560 AND NTN = 'A054121' AND GD_No = 17872

  UPDATE Customs_Import_Main SET  Declaration_Type_ID = 47, Tracking_ID =16725799, Declaration_Type_Description = 'Home Consumption'
  WHERE GD_ID = 261782632 AND NTN = 'A054121' AND GD_No = 22049

  UPDATE Customs_Import_Main SET  Declaration_Type_ID = 47, Tracking_ID =15959891, Declaration_Type_Description = 'Home Consumption'
  WHERE GD_ID = 261782541 AND NTN = 'A054121' AND GD_No = 3899




  SELECT * FROM [LINK_ECOMMERCE_185].ExternalDBs.dbo.Customs_Import_Main_returns 
WHERE NTN = 'A054121' and GD_No in (165461,22049,17872 ,3899)	
AND CONVERT(DATE,cim.GD_Date, 112) >= '2022-06-17' ORDER BY cim.GD_Date DESC