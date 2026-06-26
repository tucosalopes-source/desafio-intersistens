Class Prova.Data.Log Extends %Persistent
{

Property Servico As %String;

Property Sistema As %String;

Property Status As %String;

Property HorarioExecucao As %TimeStamp;

Property Mensagem As %String(MAXLEN = 2000);

/// Item 12 - Cria entrada de log, atualiza status e finaliza com sucesso
ClassMethod CriarLogMensagem(pServico As %String = "ProvaService", pSistema As %String = "IRIS")
{
    set log = ..%New()
    set log.Servico = pServico
    set log.Sistema = pSistema
    set log.Status = "Iniciando processo..."
    set log.HorarioExecucao = $zdatetime($horolog, 3, 1)
    set log.Mensagem = "Log de execucao criado"
    set sc = log.%Save()
    if $$$ISERR(sc) {
        write "Erro ao salvar log inicial: "_$system.Status.GetErrorText(sc),!
        quit
    }
    write "Log criado com ID: "_log.%Id(),!

    set log.Status = "Processo realizado com sucesso!"
    set log.Mensagem = "Processo finalizado com status 1"
    set sc = log.%Save()
    if $$$ISERR(sc) {
        write "Erro ao atualizar log: "_$system.Status.GetErrorText(sc),!
        quit
    }
    write "Status final: "_log.Status,!
    write "Log ID "_log.%Id()_" finalizado com sucesso.",!
}

/// Item 13 - Consulta logs com filtros de Status, DataInicio e DataFim
ClassMethod ConsultaLog(pStatus As %String = "", pDataInicio As %String = "", pDataFim As %String = "")
{
    set sql = "SELECT %ID AS ID, Servico, Sistema, Status, HorarioExecucao, Mensagem FROM Prova_Data.Log WHERE 1=1"
    if pStatus '= "" {
        set sql = sql_" AND Status = '"_pStatus_"'"
    }
    if pDataInicio '= "" {
        set sql = sql_" AND HorarioExecucao >= '"_pDataInicio_"'"
    }
    if pDataFim '= "" {
        set sql = sql_" AND HorarioExecucao <= '"_pDataFim_"'"
    }
    set sql = sql_" ORDER BY %ID"

    set rs = ##class(%SQL.Statement).%ExecDirect(, sql)
    set found = 0
    while rs.%Next() {
        set found = 1
        write "ID: "_rs.%Get("ID")_" | Servico: "_rs.%Get("Servico")_" | Sistema: "_rs.%Get("Sistema"),!
        write "Status: "_rs.%Get("Status")_" | Horario: "_rs.%Get("HorarioExecucao"),!
        write "Mensagem: "_rs.%Get("Mensagem"),!
        write "---",!
    }
    if 'found {
        write "Nenhum log encontrado com os filtros informados.",!
    }
}

/// Item 14 - Consulta logs com paginacao cursor-based e retorna JSON
ClassMethod ConsultaLogPaginacaoJSON(pStatus As %String = "", pLastId As %Integer = 0, pPageSize As %Integer = 10, pDataFim As %String = "") As %DynamicObject
{
    set result = {}
    set lista = []
    set total = 0
    set proximoLastId = 0
    set fetchSize = pPageSize + 1

    set sql = "SELECT TOP "_fetchSize_" %ID AS ID, Servico, Sistema, Status, HorarioExecucao, Mensagem FROM Prova_Data.Log WHERE %ID > "_pLastId
    if pStatus '= "" {
        set sql = sql_" AND Status = '"_pStatus_"'"
    }
    if pDataFim '= "" {
        set sql = sql_" AND HorarioExecucao <= '"_pDataFim_"'"
    }
    set sql = sql_" ORDER BY %ID"

    set rs = ##class(%SQL.Statement).%ExecDirect(, sql)
    set count = 0
    while rs.%Next() {
        set count = count + 1
        set lid = rs.%Get("ID")
        if count > pPageSize {
            set proximoLastId = lid
            quit
        }
        set total = total + 1
        set logObj = {}
        set logObj.Id = lid
        set logObj.Servico = rs.%Get("Servico")
        set logObj.Sistema = rs.%Get("Sistema")
        set logObj.Status = rs.%Get("Status")
        set logObj.HorarioExecucao = rs.%Get("HorarioExecucao")
        set logObj.Mensagem = rs.%Get("Mensagem")
        do lista.%Push(logObj)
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
<Data name="LogDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>Servico</Value>
</Value>
<Value name="3">
<Value>Sistema</Value>
</Value>
<Value name="4">
<Value>Status</Value>
</Value>
<Value name="5">
<Value>HorarioExecucao</Value>
</Value>
<Value name="6">
<Value>Mensagem</Value>
</Value>
</Data>
<DataLocation>^Prova.Data.LogD</DataLocation>
<DefaultData>LogDefaultData</DefaultData>
<IdLocation>^Prova.Data.LogD</IdLocation>
<IndexLocation>^Prova.Data.LogI</IndexLocation>
<StreamLocation>^Prova.Data.LogS</StreamLocation>
<Type>%Storage.Persistent</Type>
</Storage>

}
