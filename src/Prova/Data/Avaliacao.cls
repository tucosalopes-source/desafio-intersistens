Class Prova.Data.Avaliacao Extends %Persistent
{

Property CodigoCandidato As %Integer;

Property NomeDisciplina As %String;

Property Tipo As %String;

Property Nota As %Integer;

Relationship Candidato As Prova.Data.Candidato [ Cardinality = one, Inverse = Avaliacoes ];

Storage Default
{
<Data name="AvaliacaoDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>CodigoCandidato</Value>
</Value>
<Value name="3">
<Value>NomeDisciplina</Value>
</Value>
<Value name="4">
<Value>Tipo</Value>
</Value>
<Value name="5">
<Value>Nota</Value>
</Value>
<Value name="6">
<Value>Candidato</Value>
</Value>
</Data>
<DataLocation>^Prova.Data.AvaliacaoD</DataLocation>
<DefaultData>AvaliacaoDefaultData</DefaultData>
<IdLocation>^Prova.Data.AvaliacaoD</IdLocation>
<IndexLocation>^Prova.Data.AvaliacaoI</IndexLocation>
<StreamLocation>^Prova.Data.AvaliacaoS</StreamLocation>
<Type>%Storage.Persistent</Type>
</Storage>

}
