> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Neste último artigo do ano, trataremos o desenvolvimento de trigger em CLR, que basicamente são gatilhos disparados quando há alguma inserção, atualização ou exclusão de dados de uma tabela.</p>
<p>Assim como qualquer implementação CLR, triggers em CLR também têm que ser justificáveis, pois assim como as tradicionais triggers em T-SQL, elas também fazem uso das estruturas INSERTED e DELETED para identificar o que foi realizado, isso quer dizer que são necessárias consultas ao banco de dados para recuperar estas informações, e consultas ao banco de dados é um processo que as triggers tradicionais fazem melhor que as desenvolvidas em CLR, já que não dependem de uma estrutura de conexão.</p>
<p>Recomendações feitas, vamos ao desenvolvimento da nossa trigger, o primeiro passo é criar uma tabela para os testes, no caso a tabela “Modelo”.</p>
<pre class="brush: sql; notranslate">
CREATE TABLE Modelo (
	Codigo INT IDENTITY PRIMARY KEY,
	Nome VARCHAR(40)
)
</pre>
<p>Criada a tabela, utilizamos o template de trigger do Visual Studio, definindo como Target a nossa tabela de teste, para responder os eventos de INSERT, UPDATE e DELETE.</p>
<p>Através da classe SqlContext é possível recuperar informações do contexto da trigger (TriggerContext) e descobrir qual é o tipo de ação/evento que a trigger esta respondendo (TriggerAction), e nesta implementação simples retornamos esta informação pelo já conhecido método Pipe.Send:</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data;
using System.Data.SqlClient;
using Microsoft.SqlServer.Server;

public partial class Triggers
{
    [SqlTrigger(Name = "TRG_Quinto"
        , Target = "Modelo"
        , Event = "FOR INSERT, UPDATE, DELETE")]
    public static void Quinto()
    {
        var action = SqlContext.TriggerContext
            .TriggerAction
            .ToString()
            .ToUpper();

        SqlContext.Pipe.Send(action);
    }
}
</pre>
<p>Após feito o deploy da trigger, basta testar:</p>
<pre class="brush: sql; notranslate">
INSERT INTO Modelo
SELECT Nome FROM dbo.Cliente

UPDATE Modelo
SET Nome = UPPER(Nome)

DELETE FROM Modelo
</pre>
<p><img src="/blog/archive-media/7f114c9f9ddf70231b14.png" alt="" /></p>
<p>Para o segundo exemplo, desenvolveremos uma trigger que gravará em arquivos as alterações realizadas.</p>
<p>Visto que é necessário acesso a um recurso externo ao SQL Server, alteramos o Assembly para ter permissão a este recurso:</p>
<p><img src="/blog/archive-media/880029f48b71df16507b.png" alt="" /></p>
<p>E também alteramos o banco de dados para permitir isso:</p>
<pre class="brush: sql; notranslate">
ALTER DATABASE MeuBancoDeDados SET TRUSTWORTHY ON
</pre>
<p>Assim nesta implementação, recuperaremos informações das estruturas INSERTED e DELETED em formato XML, em seguida salvamos estas informações em arquivos na pasta “C:\TEMP”:</p>
<pre class="brush: csharp; notranslate">
using System;
using System.IO;
using System.Data;
using System.Data.SqlClient;
using Microsoft.SqlServer.Server;

public partial class Triggers
{
    [SqlTrigger(Name = "TRG_Quinto"
        , Target = "Modelo"
        , Event = "FOR INSERT, UPDATE, DELETE")]
    public static void Quinto()
    {
        string result;

        var action = SqlContext.TriggerContext.TriggerAction;
        var guid = Guid.NewGuid();
        var date = DateTime.Today.ToString("yy_MM_dd");

        var pathFolder = string.Format(@"C:\TEMP\{0}", date);
        var path = string.Format(@"{0}\{1}_{2}.txt", pathFolder, action, guid);

        var query =
@"SELECT
  ISNULL(I.Codigo, D.Codigo) AS Codigo
, D.Nome AS Antes
, I.Nome AS Depois
, SUSER_NAME() AS Usuario
FROM INSERTED I
FULL OUTER JOIN DELETED D
ON I.Codigo = D.Codigo
FOR XML AUTO";

        using (var conn = new SqlConnection("Context Connection = True"))
        {
            conn.Open();

            var cmd = new SqlCommand(query, conn);

            result = (string)cmd.ExecuteScalar();
        }

        if (!Directory.Exists(pathFolder))
            Directory.CreateDirectory(pathFolder);

        File.WriteAllText(path, result);
    }
}
</pre>
<p>Após feito o deploy da trigger, testamos novamente:</p>
<pre class="brush: sql; notranslate">
INSERT INTO Modelo
SELECT Nome FROM dbo.UDF_Segundo()

UPDATE Modelo
SET Nome = UPPER(Nome)

DELETE FROM Modelo
</pre>
<p>E o resultado esperado:</p>
<p><img src="/blog/archive-media/86c9219e1da5a23e97c9.png" alt="" /></p>
<p>Então pessoas, este foi o ultimo arquivo que eu preparei desta série sobre a integração CLR do SQL Server, permitindo uma visão geral desta integração. Agora fica por parte de vocês a criativadade para novas implementações.</p>
<p>Ainda não tive novas ideias para novos artigos sobre CLR SQL, mas se você tiver alguma dúvida ou sugestão, fique a vontade em comentar!</p>
<p>Feliz Ano Novo!!</p>