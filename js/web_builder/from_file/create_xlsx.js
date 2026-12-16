builder.CreateFile("xlsx");
var oWorksheet = Api.GetActiveSheet();
oWorksheet.GetRange("A1").SetValue("from-file");
builder.SaveFile("xlsx", "FromFile.xlsx");
builder.CloseFile();
