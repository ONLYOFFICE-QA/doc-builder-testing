builder.CreateFile("docx");
var oDocument = Api.GetDocument();
var oParagraph = oDocument.GetElement(0);
oParagraph.AddText(Argument["text"]);
builder.SaveFile("docx", "FromFileArgument.docx");
builder.CloseFile();
