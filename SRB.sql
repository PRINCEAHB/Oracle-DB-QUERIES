select * from Commercial_ReverseCharge_NTN where NTN='0912725-9'

INSERT INTO SRB.dbo.Commercial_ReverseCharge_NTN (NTN, Remarks,IsActive,StartDate)
values ('6711734-5', 'Added as per CRM # FBR-3706895-S2Q1K9',1,'2020-01-01')



SELECT s.name AS SchemaName,
       t.name AS TableName
FROM sys.tables t
JOIN sys.schemas s ON t.schema_id = s.schema_id
ORDER BY s.name, t.name;


Added as per CRM FBR-3461037-H4Q7N3

