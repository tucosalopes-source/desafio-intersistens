Class Prova.Data.CandidatoCurso Extends %Persistent
{

Property DataInscricao As %Date;

Relationship Candidato As Prova.Data.Candidato [ Cardinality = one, Inverse = Cursos ];

Relationship Curso As Prova.Data.Curso [ Cardinality = one, Inverse = Inscricoes ];

Storage Default
{
<Data name="CandidatoCursoDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>DataInscricao</Value>
</Value>
<Value name="3">
<Value>Candidato</Value>
</Value>
<Value name="4">
<Value>Curso</Value>
</Value>
</Data>
<DataLocation>^Prova.Data.CandidatoCursoD</DataLocation>
<DefaultData>CandidatoCursoDefaultData</DefaultData>
<IdLocation>^Prova.Data.CandidatoCursoD</IdLocation>
<IndexLocation>^Prova.Data.CandidatoCursoI</IndexLocation>
<StreamLocation>^Prova.Data.CandidatoCursoS</StreamLocation>
<Type>%Storage.Persistent</Type>
</Storage>

}
