builder.CreateFile("docx");
var oDocument = Api.GetDocument();
var oParagraph = oDocument.GetElement(0);
oParagraph.AddText("Two pdf outputs");
builder.SaveFile("pdf", "SignDocumentFirst.pdf");
builder.SaveFile("pdf", "SignDocumentSecond.pdf");
builder.CloseFile();
