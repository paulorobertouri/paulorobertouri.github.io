> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Para a nossa primeira funcionalidade da série de artigos sobre SQL CLR, vamos tratar das Stored Procedure (procedimento armazenado), que podem ser utilizadas basicamente para retornar valores, várias consultas e/ou manipular dados.</p>
<p>Depois de criado o projeto SQL CLR, para criarmos uma Stored Procedure com CLR, nós precisaremos adicionar um novo item (“New Item…” ou “Stored Procedure…”) no projeto, determinando também as características básicas deste item, como o nome do arquivo e o template, no casso “Stored Procedure”.</p>
<p><img loading="lazy" src="/blog/archive-media/d00f12f0e5104daed6d4.png" alt="" width="500" height="302" /></p>
<p>Já com a Stored Procedure adicionada no projeto, partimos para o código da nossa primeira funcionalidade, que é basicamente imprimir um texto qualquer nas mensagens de notificação (como uma chamada ao comando PRINT do SQL).</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

public partial class StoredProcedures
{
    [SqlProcedure]
    public static void Primeiro()
    {
        SqlContext.Pipe.Send("SQL From Hell!!!");
    }
};
</pre>
<p>E adicionamos o seguinte comando SQL no arquivo script de teste do projeto para executar nossa Stored Procedure.</p>
<pre class="brush: sql; notranslate">
EXEC Primeiro
</pre>
<p>Mais informações sobre DEBUG de projetos SQL CLR:<br />
<a href="https://sqlfromhell.wordpress.com/2009/10/03/debug-clr" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/10/03/debug-clr</a></p>
<p>Após o Debug (F5), podemos validar o resultado na caixa de Output do Visual Studio.</p>
<p><img loading="lazy" src="/blog/archive-media/ab164a15eee3dac4bafe.png" alt="" width="500" height="188" /></p>
<p>O segundo passo para desenvolver nosso procedimento armazenado é a criação de parâmetros, que basicamente consiste na criação de novos parâmetros no método.</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data;
using System;
using System.Data;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

public partial class StoredProcedures
{
    [SqlProcedure]
    public static void Primeiro(SqlString texto)
    {
        SqlContext.Pipe.Send(texto.ToString());
    }
};
</pre>
<pre class="brush: sql; notranslate">
EXEC Primeiro 'SQL From Hell!!!'
</pre>
<p>E após o deploy deste procedimento armazenado, percebemos que o nome do método (ex.: “Primeiro”) também será o nome do procedimento armazenado no banco de dados, assim como os argumentos.</p>
<p><img loading="lazy" src="/blog/archive-media/96661f4a49df39cb9648.png" alt="" width="462" height="269" /></p>
<p>A possibilidade de criarmos sobrecargas uma procedure (dois ou mais métodos com mesmo nome, mas como parâmetros distintos) não é permitida pelo SQL Server, mesmo que seja possível gerar um assembly compilável. Desta forma é recomendado definir nomes adequados para os nomes dos métodos para que não se repitam.</p>
<p>Mas para não ser necessário alterar os nomes dos métodos podemos determinar os nomes das procedures, simplesmente pela customização do atributo SqlProcedure, conforme o exemplo:</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

public partial class StoredProcedures
{
    [SqlProcedure(Name = "USP_Primeiro")]
    public static void Primeiro(SqlString texto)
    {
        SqlContext.Pipe.Send(texto.ToString());
    }
};
</pre>
<pre class="brush: sql; notranslate">
EXEC USP_Primeiro 'SQL From Hell!!!'
</pre>
<p>Que se refletirá no banco de dados, sem necessidade de customização do script SQL de deploy do projeto CLR, conforme demonstrado abaixo:</p>
<p><img loading="lazy" src="/blog/archive-media/50ba485f8624c26d4a1f.png" alt="" width="462" height="269" /></p>
<p>Mais informações sobre Deploy de projetos SQL CLR:<br />
<a href="https://sqlfromhell.wordpress.com/2010/05/15/publicando-assemblies-clr-no-sql-server-pelo-visual-studio/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/05/15/publicando-assemblies-clr-no-sql-server-pelo-visual-studio/</a></p>
<p>Assim como podemos customizar o nome dos procedimentos armazenados, também é possível customizar algumas características dos parâmetros do método por meio de atributos (ex.: SqlFacet), conforme demonstrada abaixo a definição da quantidade máxima de 40 caracteres do parâmetro “texto”:</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

public partial class StoredProcedures
{
    [SqlProcedure(Name = "USP_Primeiro")]
    public static void Primeiro
        ([SqlFacet(MaxSize = 40)]SqlString texto)
    {
        SqlContext.Pipe.Send(texto.ToString());
    }
};
</pre>
<pre class="brush: sql; notranslate">
EXEC USP_Primeiro 'SQL From Hell!!!'
</pre>
<p>E como resultado, novamente sem qualquer customização no script SQL de deploy:</p>
<p><img loading="lazy" src="/blog/archive-media/597fb974c7c7e96dbf29.png" alt="" width="462" height="269" /></p>
<p>Desta forma, também será possível tratar as características dos tipos decimais (ou numéricos), como no exemplo que determinamos um parâmetro decimal de tamanho 10 (precisão), tendo duas casas após a vírgula (escala).</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

public partial class StoredProcedures
{
    [SqlProcedure(Name = "USP_Primeiro")]
    public static void Primeiro
        ([SqlFacet(Precision = 10, Scale = 2)]SqlDecimal valor)
    {
        SqlContext.Pipe.Send(valor.ToString());
    }
};
</pre>
<pre class="brush: sql; notranslate">
EXEC USP_Primeiro 12345678.90
</pre>
<p>Após o deploy, os valores determinados pelos atributos estarão refletidos no banco de dados, sem qualquer intervenção direta do desenvolvedor no script SQL:</p>
<p><img loading="lazy" src="/blog/archive-media/1984db51a27d62e46370.png" alt="" width="462" height="269" /></p>
<p>Outras características também podem ser trabalhadas com os atributos, como atributos que recebem valores do procedimento armazenado (OUTPUT):</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

public partial class StoredProcedures
{
    [SqlProcedure(Name = "USP_Primeiro")]
    public static void Primeiro
        (out SqlString texto)
    {
        texto = new SqlString("Executado");
    }
};
</pre>
<pre class="brush: sql; notranslate">
DECLARE @VAR NVARCHAR(4000)
EXEC USP_Primeiro @VAR OUT
PRINT @VAR
</pre>
<p><img loading="lazy" src="/blog/archive-media/dd941f1e12f0f35afba8.png" alt="" width="500" height="196" /></p>
<p>Ou parâmetros que têm seus valores alterados durante a execução de procedimentos armazenados (INPUT/OUTPUT):</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

public partial class StoredProcedures
{
    [SqlProcedure(Name = "USP_Primeiro")]
    public static void Primeiro
        (ref SqlString texto)
    {
        SqlContext.Pipe.Send(texto.ToString());
        texto = new SqlString("VALOR 2");
    }
};
</pre>
<pre class="brush: sql; notranslate">
DECLARE @VAR NVARCHAR(4000)
SET @VAR = N'VALOR 1'
EXEC USP_Primeiro @VAR OUT
PRINT @VAR
</pre>
<p><img loading="lazy" src="/blog/archive-media/8c0836a2f8de8af0be23.png" alt="" width="500" height="196" /></p>
<p>Para as duas situações demonstradas anteriormente, o deploy se encarregará de criar estruturas adequadas para os procedimentos armazenados.</p>
<p><img loading="lazy" src="/blog/archive-media/8967aa994c93b0f29c7a.png" alt="" width="500" height="267" /></p>
<p>Com os procedimentos armazenados também é possível retornar valores inteiros, como detalhado abaixo.</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

public partial class StoredProcedures
{
    [SqlProcedure(Name = "USP_Primeiro")]
    public static SqlInt32 Primeiro()
    {
        return 333;
    }
};
</pre>
<pre class="brush: sql; notranslate">
DECLARE @VAR INT
EXEC @VAR = USP_Primeiro
PRINT @VAR
</pre>
<p><img loading="lazy" src="/blog/archive-media/18c9989cf14cf7b23308.png" alt="" width="500" height="196" /></p>
<p>Concluindo este artigo, espero que tenham gostado esta primeira demonstração dos procedimentos armazenados, onde podemos identificar conceitos básicos de como o deploy se comporta com a customização do CLR, e a facilidade de customizar características dos procedimentos armazenados, sem a necessidade de envolvimento direto com o script de deploy.</p>
<p>No próximo artigo, estarei trabalhando as três principais formas de trabalhar com Stored Procedures desenvolvidas em CLR para retornar resultados de consultas ou simplesmente criar um resultado qualquer.</p>