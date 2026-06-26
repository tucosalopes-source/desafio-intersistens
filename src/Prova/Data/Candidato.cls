Class Prova.Data.Candidato Extends %Persistent
{

Property Nome As %String;

Property Idade As %Integer;

Property Sexo As %String;

Property CodigoCandidato As %Integer;

Relationship Avaliacoes As Prova.Data.Avaliacao [ Cardinality = many, Inverse = Candidato ];

Relationship Cursos As Prova.Data.CandidatoCurso [ Cardinality = many, Inverse = Candidato ];

/// Item 6 - Consulta candidato por CodigoCandidato e exibe resultados de aprovacao
ClassMethod ConsultaCandidato(pCodigoCandidato As %Integer)
{
    &sql(SELECT %ID INTO :id FROM Prova_Data.Candidato WHERE CodigoCandidato = :pCodigoCandidato)
    if SQLCODE '= 0 {
        write "Candidato com CodigoCandidato "_pCodigoCandidato_" nao encontrado.",!
        quit
    }
    set cand = ..%OpenId(id)
    write "=== Candidato: "_cand.Nome_" ===",!

    set rel = cand.Avaliacoes
    set key = ""
    for {
        set av = rel.GetNext(.key)
        quit:key=""
        if av.Tipo = "Teorica" {
            set resultado = $select(av.Nota >= 6: "APROVADO", 1: "REPROVADO")
        } else {
            set resultado = $select(av.Nota >= 7: "APROVADO", 1: "REPROVADO")
        }
        write av.NomeDisciplina_" - "_resultado,!
    }
}

/// Item 7 - Metodo de instancia: percorre as avaliacoes do proprio candidato e retorna string com resultados
Method VerificaAprovacao() As %String
{
    set result = ""
    set rel = ..Avaliacoes
    set key = ""
    for {
        set av = rel.GetNext(.key)
        quit:key=""
        if av.Tipo = "Teorica" {
            set res = $select(av.Nota >= 6: "APROVADO", 1: "REPROVADO")
        } else {
            set res = $select(av.Nota >= 7: "APROVADO", 1: "REPROVADO")
        }
        set result = result_av.NomeDisciplina_": "_res_$char(10)
    }
    quit result
}

/// Item 8 - Analisa nome: exibe quantidade de caracteres sem espacos e nome com | no lugar dos espacos
ClassMethod AnalisaNome(pNome As %String)
{
    set semEspacos = $translate(pNome, " ", "")
    set qtd = $length(semEspacos)
    set comBarra = $translate(pNome, " ", "|")
    write "Quantidade de caracteres (sem espacos): "_qtd,!
    write "Nome com |: "_comBarra,!
}

/// Item 9 - Analisa data de nascimento no formato europeu DD/MM/AAAA
ClassMethod AnalisaDataNascimento(pData As %String)
{
    set horolog = $zdateh(pData, 4)
    write "Formato $Horolog: "_horolog,!

    set islamico = $zdate(horolog, 18)
    write "Data Islamica Tabular (tipo 18): "_islamico,!

    set mesNum = +$piece(islamico, "/", 2)
    set meses = $listbuild("Muharram","Safar","Rabi al-Awwal","Rabi al-Thani","Jumada al-Ula","Jumada al-Akhira","Rajab","Shaban","Ramadan","Shawwal","Dhu al-Qidah","Dhu al-Hijjah")
    set nomeMes = $listget(meses, mesNum)
    write "Mes islamico: "_nomeMes,!
}

/// Item 10 - Retorna dados do candidato e suas avaliacoes em formato JSON (%DynamicObject)
ClassMethod BuscarCandidatoPorIdJSON(pId As %Integer) As %DynamicObject
{
    set cand = ..%OpenId(pId)
    if cand = "" {
        quit ""
    }

    set obj = {}
    set obj.Id = pId
    set obj.Nome = cand.Nome
    set obj.Idade = cand.Idade
    set obj.Sexo = cand.Sexo
    set obj.CodigoCandidato = cand.CodigoCandidato

    set avaliacoes = []
    set rel = cand.Avaliacoes
    set key = ""
    for {
        set av = rel.GetNext(.key)
        quit:key=""
        set avObj = {}
        set avObj.NomeDisciplina = av.NomeDisciplina
        set avObj.Tipo = av.Tipo
        set avObj.Nota = av.Nota
        if av.Tipo = "Teorica" {
            set avObj.Resultado = $select(av.Nota >= 6: "APROVADO", 1: "REPROVADO")
        } else {
            set avObj.Resultado = $select(av.Nota >= 7: "APROVADO", 1: "REPROVADO")
        }
        do avaliacoes.%Push(avObj)
    }
    set obj.Avaliacoes = avaliacoes
    quit obj
}

/// Item 11 - Consulta candidatos com paginacao cursor-based e retorna JSON
ClassMethod ConsultaCandidatoPaginacaoJSON(pNomeCandidato As %String = "", pLastId As %Integer = 0, pPageSize As %Integer = 10, pSexo As %String = "") As %DynamicObject
{
    set result = {}
    set lista = []
    set total = 0
    set proximoLastId = 0
    set fetchSize = pPageSize + 1

    set sql = "SELECT TOP "_fetchSize_" %ID AS ID, Nome, Idade, Sexo, CodigoCandidato FROM Prova_Data.Candidato WHERE %ID > "_pLastId
    if pNomeCandidato '= "" {
        set sql = sql_" AND Nome LIKE '%"_pNomeCandidato_"%'"
    }
    if pSexo '= "" {
        set sql = sql_" AND Sexo = '"_pSexo_"'"
    }
    set sql = sql_" ORDER BY %ID"

    set rs = ##class(%SQL.Statement).%ExecDirect(, sql)
    set count = 0
    while rs.%Next() {
        set count = count + 1
        set cid = rs.%Get("ID")
        if count > pPageSize {
            set proximoLastId = cid
            quit
        }
        set total = total + 1
        set candidatoObj = {}
        set candidatoObj.Id = cid
        set candidatoObj.Nome = rs.%Get("Nome")
        set candidatoObj.Idade = rs.%Get("Idade")
        set candidatoObj.Sexo = rs.%Get("Sexo")
        set candidatoObj.CodigoCandidato = rs.%Get("CodigoCandidato")

        set cand = ..%OpenId(cid)
        set avaliacoes = []
        set rel = cand.Avaliacoes
        set key = ""
        for {
            set av = rel.GetNext(.key)
            quit:key=""
            set avObj = {}
            set avObj.NomeDisciplina = av.NomeDisciplina
            set avObj.Tipo = av.Tipo
            set avObj.Nota = av.Nota
            if av.Tipo = "Teorica" {
                set avObj.Resultado = $select(av.Nota >= 6: "APROVADO", 1: "REPROVADO")
            } else {
                set avObj.Resultado = $select(av.Nota >= 7: "APROVADO", 1: "REPROVADO")
            }
            do avaliacoes.%Push(avObj)
        }
        set candidatoObj.Avaliacoes = avaliacoes
        do lista.%Push(candidatoObj)
    }

    if count <= pPageSize {
        set proximoLastId = 0
    }

    set result.Lista = lista
    set result.Total = total
    set result.ProximoLastId = proximoLastId
    quit result
}

Storage Default
{
<Data name="CandidatoDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>Nome</Value>
</Value>
<Value name="3">
<Value>Idade</Value>
</Value>
<Value name="4">
<Value>Sexo</Value>
</Value>
<Value name="5">
<Value>CodigoCandidato</Value>
</Value>
</Data>
<DataLocation>^Prova.Data.CandidatoD</DataLocation>
<DefaultData>CandidatoDefaultData</DefaultData>
<IdLocation>^Prova.Data.CandidatoD</IdLocation>
<IndexLocation>^Prova.Data.CandidatoI</IndexLocation>
<StreamLocation>^Prova.Data.CandidatoS</StreamLocation>
<Type>%Storage.Persistent</Type>
</Storage>

}
