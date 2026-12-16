builder.CreateFile("docx");
var oDocument = Api.GetDocument();
var oParagraph = oDocument.GetElement(0);
oParagraph.AddText("Created by docbuilder from-file");
builder.SaveFile("docx", "FromFile.docx");
builder.CloseFile();
