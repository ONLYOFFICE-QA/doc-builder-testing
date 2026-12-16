builder.CreateFile("docx");
var oDocument = Api.GetDocument();
var oParagraph = oDocument.GetElement(0);
oParagraph.AddText("Not a pdf output");
builder.SaveFile("docx", "SignDocument.docx");
builder.CloseFile();
