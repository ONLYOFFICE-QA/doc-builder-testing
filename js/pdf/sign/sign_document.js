builder.CreateFile("docx");
var oDocument = Api.GetDocument();
var oParagraph = oDocument.GetElement(0);
oParagraph.AddText("Signed by server certificate");
builder.SaveFile("pdf", "SignDocument.pdf");
builder.CloseFile();
