> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p><em>[UPDATE: 2011-08-07] Se você se deparou com este artigo e não sabe o que é SQL CLR ou Spatial Data, dê uma olhada antes nos links abaixo:</em></p>
<p><em><a title="Trabalhando com SQL CLR – Resumo" href="https://sqlfromhell.wordpress.com/2011/01/03/trabalhando-com-sql-clr/" target="_blank" rel="noopener noreferrer">Trabalhando com SQL CLR – Resumo (Introdução, Stored Procedures, Funções, Tipos, WebService)</a></em></p>
<p><em><a title="Spatial Data: Introdução aos tipos geométricos" href="https://sqlfromhell.wordpress.com/2009/12/06/spatial-data-introducao-aos-tipos-geometricos/" target="_blank" rel="noopener noreferrer">Spatial Data: Introdução aos tipos geométricos</a></em></p>
<p><em><a title="Spatial Data: STGeomFromText" href="https://sqlfromhell.wordpress.com/2009/12/13/spatial-data-stgeomfromtext/" target="_blank" rel="noopener noreferrer">Spatial Data: STGeomFromText – Árvore de Natal</a></em></p>
<p><em><a title="Spatial Data: Envolvendo e cercando polígonos" href="https://sqlfromhell.wordpress.com/2010/12/07/spatial-data-2/" target="_blank" rel="noopener noreferrer">Spatial Data: Envolvendo e cercando polígonos</a></em></p>
<p><em><a title="Spatial Data: Desmembrando Polígonos!?" href="https://sqlfromhell.wordpress.com/2010/12/14/desmembrando-poligonos/" target="_blank" rel="noopener noreferrer">Spatial Data: Desmembrando Polígonos!?</a></em></p>
<p><em><a title="Spatial Data: Uniões e Intersecções" href="https://sqlfromhell.wordpress.com/2010/12/29/spatial-data/" target="_blank" rel="noopener noreferrer">Spatial Data: Uniões e Intersecções</a></em></p>
<p><em>[/UPDATE]</em></p>
<p>Foi me apresentado um cenário com a utilização de Spatial Data do SQL Server 2008, só que com um pequeno problema… Havia algumas funções e procedure com cálculos complexos que demoravam muito para retornar os dados que o cenário precisava. Assim, propus a utilização de funções CLR para fazer estes cálculos (e alguns acessos a webservices que eles precisavam), dai surgiu outro problema… Como utilizar SQL CLR com Spatial Data?</p>
<p>O primeiro passo foi adicionar o Assembly “Microsoft.SqlServer.Types” ao projeto CLR:</p>
<p><img src="/blog/archive-media/b5b2c0d187c5249d7cba.png" alt="" /></p>
<p>Desta forma, se tornou praticável a utilização de Spatial Data (SQL CLR nativo) no projeto SQL CLR de forma bem transparente, ex.:</p>
<pre class="brush: csharp; notranslate">[SqlFunction]
public static SqlGeometry Buffer5(SqlGeometry geo)
{
    return geo.STBuffer(5);
}</pre>
<p>Mas ai outro problema surgiu, como criar pontos, linhas e linhas com Spatial Data no CLR? Assim começou a busca por entender o funcionamento da classe SqlGeometryBuilder:</p>
<p>Gerando um ponto:</p>
<pre class="brush: csharp; notranslate">[SqlFunction]
public static SqlGeometry GetPoint()
{
    // -- Instanciando o objeto
    var g = new SqlGeometryBuilder();

    // -- Definido o SRID
    g.SetSrid(0);

    // -- Iniciando o geométrico do tipo Ponto
    g.BeginGeometry(OpenGisGeometryType.Point);

    // -- Ponto inicial da figura
    g.BeginFigure(1, 1);

    // -- Término da figura
    g.EndFigure();

    // -- Término do tipo geométrico
    g.EndGeometry();

    // -- Recuperando o tipo geométrico gerado
    return g.ConstructedGeometry;
}

// -- OU

[SqlFunction]
public static SqlGeometry GetPointSimple()
{
    return SqlGeometry.Point(1, 1, 0);
}</pre>
<p>Gerando uma linha:</p>
<pre class="brush: csharp; notranslate">[SqlFunction]
public static SqlGeometry GetLine()
{
    var g = new SqlGeometryBuilder();

    g.SetSrid(0);

    g.BeginGeometry(OpenGisGeometryType.LineString);

    // -- Ponto inicial da figura
    g.BeginFigure(1, 1);

    // -- Adicionando ponto seguinte da figura
    g.AddLine(50, 50);

    g.EndFigure();

    g.EndGeometry();

    return g.ConstructedGeometry;
}</pre>
<p>Gerando um polígono:</p>
<pre class="brush: csharp; notranslate">[SqlFunction]
public static SqlGeometry GetSquare()
{
    var g = new SqlGeometryBuilder();

    g.SetSrid(0);

    g.BeginGeometry(OpenGisGeometryType.Polygon);

    // -- Ponto inicial da figura
    g.BeginFigure(0, 0);

    // -- Adicionando pontos seguintes da figura
    g.AddLine(0, 10);
    g.AddLine(10, 10);
    g.AddLine(10, 0);

    // -- Adicionando ponto inicial para fechar o polígono
    g.AddLine(0, 0);

    g.EndFigure();

    g.EndGeometry();

    return g.ConstructedGeometry;
}</pre>
<p>Gerando um multiponto:</p>
<pre class="brush: csharp; notranslate">[SqlFunction]
public static SqlGeometry GetPoint2()
{
    var g = new SqlGeometryBuilder();

    g.SetSrid(0);

    // -- Iniciando o geométrico do tipo Multiponto
    g.BeginGeometry(OpenGisGeometryType.MultiPoint);

    // -- Iniciando o primeiro ponto
    {
        g.BeginGeometry(OpenGisGeometryType.Point);

        g.BeginFigure(1, 1);

        g.EndFigure();

        g.EndGeometry();
    }

    // -- Iniciando o segundo ponto
    {
        g.BeginGeometry(OpenGisGeometryType.Point);

        g.BeginFigure(2, 1);

        g.EndFigure();

        g.EndGeometry();
    }

    g.EndGeometry();

    // -- Recuperando o tipo geométrico gerado
    return g.ConstructedGeometry;
}</pre>
<p>Por fim o resultado de cada função:</p>
<p><img src="/blog/archive-media/b71f5c167a281e82532c.png" alt="" /></p>