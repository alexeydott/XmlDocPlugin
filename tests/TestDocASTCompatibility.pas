unit TestDocASTCompatibility;
interface
uses DUnitX.TestFramework;
type
  [TestFixture] TTestDocASTCompatibility = class
  public
    [Test] procedure GenericMethodAndParameterNames;
    [Test] procedure ImplementationMethodScope;
    [Test] procedure FieldsAndConstructors;
    [Test] procedure DirectiveAfterUnterminatedAssignment;
    [Test] procedure RealLiteralWithoutFractionDigits;
    [Test] procedure PhysicalMethodRanges;
  end;
implementation
uses System.SysUtils, XmlDoc.Parser, XmlDoc.Consts;
procedure TTestDocASTCompatibility.GenericMethodAndParameterNames;
var P:TDocParser;E:TCodeElementInfo;
begin
  P:=TDocParser.Create;
  try
    P.ParseSource('unit Modern;'+sLineBreak+'interface'+sLineBreak+
      'type TBox<T> = class'+sLineBreak+
      'class function Convert<U>(const Value:U):U; static;'+sLineBreak+
      'end;'+sLineBreak+'implementation'+sLineBreak+'end.');
    E:=P.GetElementAtLine(4);
    Assert.AreEqual('Convert',E.Name);Assert.AreEqual('TBox<T>',E.QualifiedParent);
    Assert.AreEqual<NativeInt>(1,Length(E.GenericParams));Assert.AreEqual('U',E.GenericParams[0]);
    Assert.AreEqual<NativeInt>(1,Length(E.Params));Assert.AreEqual('Value',E.Params[0].Name);
    Assert.IsTrue(E.Params[0].IsConst);Assert.AreEqual('U',E.ReturnType);
  finally P.Free;end;
end;
procedure TTestDocASTCompatibility.ImplementationMethodScope;
var P:TDocParser;E:TCodeElementInfo;
begin
  P:=TDocParser.Create;
  try
    P.ParseSource('unit Modern;'+sLineBreak+'interface'+sLineBreak+
      'type TBox = class procedure Run; end;'+sLineBreak+'implementation'+sLineBreak+
      'procedure TBox.Run;'+sLineBreak+'begin end;'+sLineBreak+'end.');
    E:=P.GetElementAtLine(5);Assert.AreEqual('Run',E.Name);
    Assert.AreEqual('TBox',E.QualifiedParent);Assert.AreEqual('TBox.Run',E.FullName);
  finally P.Free;end;
end;
procedure TTestDocASTCompatibility.FieldsAndConstructors;
var P:TDocParser;E:TCodeElementInfo;
begin
  P:=TDocParser.Create;
  try
    P.ParseSource('unit Modern;'+sLineBreak+'interface'+sLineBreak+'type TBox = class'+sLineBreak+
      'Value:Integer;'+sLineBreak+'constructor Create;'+sLineBreak+'end;'+sLineBreak+
      'implementation'+sLineBreak+'constructor TBox.Create;'+sLineBreak+'begin end;'+sLineBreak+'end.');
    E:=P.GetElementAtLine(4);Assert.AreEqual('Value',E.Name);Assert.AreEqual('TBox.Value',E.FullName);
    E:=P.GetElementAtLine(5);Assert.AreEqual('Create',E.Name);Assert.AreEqual('constructor',E.MethodKind);
    E:=P.GetElementAtLine(8);Assert.AreEqual('Create',E.Name);Assert.AreEqual('TBox.Create',E.FullName);
  finally P.Free;end;
end;
procedure TTestDocASTCompatibility.DirectiveAfterUnterminatedAssignment;
var P:TDocParser;Source,Code,Reason:string;Count:Integer;
begin
 P:=TDocParser.Create;
 try
  Source:='unit ExpressionCase; interface procedure Run; implementation '+
   'procedure Run; begin {$region ''calculation''} R:=TRect.Create(TPoint.Create(X,Y),W,H) {$endregion} end; end.';
  P.ParseSource(Source,'ExpressionCase.pas');Count:=0;
  for var Element in P.GetAllElements do if (Element.Name='Run') and (Element.SourceSection='interface') then begin
   Inc(Count);Assert.IsTrue(P.MethodSource(Element,Code,Reason),Reason);
   Assert.AreEqual('procedure Run; begin {$region ''calculation''} R:=TRect.Create(TPoint.Create(X,Y),W,H) {$endregion} end;',Code);
  end;
  Assert.AreEqual(1,Count);
 finally P.Free;end;
end;
procedure TTestDocASTCompatibility.RealLiteralWithoutFractionDigits;
var P:TDocParser;Count:Integer;
begin
 P:=TDocParser.Create;
 try
  P.ParseSource('unit DecimalCase; interface function Tolerance:Single; implementation '+
   'function Tolerance:Single; begin Result:=5. end; end.','DecimalCase.pas');Count:=0;
  for var Element in P.GetAllElements do if Element.Name='Tolerance' then Inc(Count);
  Assert.AreEqual(2,Count);
 finally P.Free;end;
end;
procedure TTestDocASTCompatibility.PhysicalMethodRanges;
var P:TDocParser;Expected,Code,Reason,Source,BreakText:string;Count,Style:Integer;
begin
 P:=TDocParser.Create;
 try
  for Style:=0 to 2 do begin
   case Style of 0:BreakText:=#13#10;1:BreakText:=#10;else BreakText:=#13;end;
   Expected:='procedure Run;'+BreakText+'begin'+BreakText+
    '  WriteLn(''Unicode '+#$D83D+#$DE00+''');'+BreakText+'end;';
   Source:='unit RangeCase;'+BreakText+'interface procedure Run;'+BreakText+
    'implementation'+BreakText+Expected+BreakText+'end.';
   P.ParseSource(Source,'RangeCase.pas');Count:=0;
   for var E in P.GetAllElements do if (E.Name='Run') and (E.SourceSection='interface') then begin
    Inc(Count);Assert.IsTrue(P.MethodSource(E,Code,Reason),Reason);
    Assert.AreEqual(Expected,Code);
   end;
   Assert.AreEqual(1,Count);
  end;
 finally P.Free;end;
end;
initialization
 TDUnitX.RegisterTestFixture(TTestDocASTCompatibility);
end.
