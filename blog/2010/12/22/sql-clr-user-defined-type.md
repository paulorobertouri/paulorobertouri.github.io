> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Já imaginaram criar seus próprios tipos para colunas, variáveis e parâmetros ou manipular objetos dentro do SQL Server? Com o suporte CLR do SQL Server isso é possível! Nativamente no SQL Server 2008 já encontramos muitos tipos desenvolvidos em CLR, como os spatial types (geometry, geography) e os tipos hierárquicos (hierarchyid), mas por onde começar?</p>
<p>O primeiro passo antes de desenvolver um tipo em CLR é justificar a utilização do mesmo, pois se não há interação com objetos COM, necessidade de comunicação com a rede ou realização de cálculos complexos, a necessidade de desenvolver seus próprios tipos CLR pode ser descartada em virtude dos tipos binários, que podem prover a necessidade de armazenar objetos serializados da aplicação, ou dos tipos XML, que podem prover necessidades de utilizar objetos serializados em XML e que permitem consultas com xquery e indexação.</p>
<p>Os tipos CLR são estruturas (ou struct), e tem as mesmas limitações das funções de agregação desenvolvidas em CLR para trabalhar com tipos por referência (exemplo: string e vetores), mas isso não limita sua utilização, somente pode deixar um pouco mais complexo o desenvolvimento.</p>
<p>Uma das vantágens destes tipos CLR é possibilidade de criar e acessar pelo SQL Server, atributos, propriedades, métodos e métodos estáticos customizados, estas estruturas podem ser desconhecidas para DBAs, mas são muito importantes para os desenvolvedores.</p>
<p>Abaixo um exemplo bem simples de um tipo CLR:</p>
<pre class="brush: sql; notranslate">
using System;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

[Serializable]
[SqlUserDefinedType(Format.Native)]
public struct UDT_Point3D : INullable
{
    // Atributo
    private bool isNull;

    // Propriedade
    public double X { get; set; }

    public double Y { get; set; }

    public double Z { get; set; }

    public bool IsNull { get { return isNull; } }

    // Métodos
    public static UDT_Point3D Null
    {
        get { return new UDT_Point3D() { isNull = true }; }
    }

    public override string ToString()
    {
        return string.Format("{0};{1};{2}", X, Y, Z);
    }

    public static UDT_Point3D Parse(SqlString str)
    {
        var quarto = new UDT_Point3D();

        if (str.IsNull) return Null;

        var spt = str.ToString().Split(';');

        double aux;
        quarto.X = double.TryParse(spt[0], out aux) ? aux : 0;
        if (spt.Length &gt; 1)
            quarto.Y = double.TryParse(spt[1], out aux) ? aux : 0;
        if (spt.Length &gt; 2)
            quarto.Z = double.TryParse(spt[2], out aux) ? aux : 0;

        return quarto;
    }

    public static UDT_Point3D New() { return new UDT_Point3D(); }
}
</pre>
<p><img src="/blog/archive-media/c7022f992aaa0a2729ea.png" alt="" /></p>
<p><em>Não se assustem com o método Parse ou com o método ToString, pois estes métodos são basicamente responsáveis para transformar um texto em no seu tipo CLR e o tipo CLR em um texto, sendo muito útil quando sua aplicação não é uma solução desenvolvida em .NET.</em></p>
<p>Existem duas formas comuns de utilizar estes tipos CLR no SQL Server, primeiramente a forma mais simples, trabalhando com texto (utilizando de forma transparente o método Parse):</p>
<pre class="brush: sql; notranslate">
DECLARE @Pnt UDT_Point3D
SET @Pnt = '1.01;21.2;21.7'

SELECT @Pnt.ToString() AS String
, @Pnt.X AS X
, @Pnt.Y AS Y
, @Pnt.Z AS Z
, @Pnt AS Bin
, CAST(@Pnt AS VARCHAR) AS String2
</pre>
<p><img src="/blog/archive-media/9cefc4662b06bfaee7ea.png" alt="" /></p>
<p>Ou criando seus próprios métodos estáticos para gerar uma instância de um objeto, como no caso do método “New”:</p>
<pre class="brush: sql; notranslate">
DECLARE @Pnt UDT_Point3D
SET @Pnt = UDT_Point3D::New()
SET @Pnt.X = 1.01
SET @Pnt.Y = 21.2
SET @Pnt.Z = 21.7

SELECT @Pnt.ToString() AS String
, @Pnt.X AS X
, @Pnt.Y AS Y
, @Pnt.Z AS Z
, @Pnt AS Bin
, CAST(@Pnt AS VARCHAR) AS String2
</pre>
<p><img src="/blog/archive-media/483ff76718da35d92d4e.png" alt="" /></p>
<p>E quando houver necessidade de recuperar este tipo CLR em uma aplicação, basta adicionar a referência do projeto SQL CLR a esta aplicação, e da mesma forma que se trabalha com os outros tipos, podemos recuperar os tipos CLR com uma simples conversão, exemplo:</p>
<pre class="brush: csharp; notranslate">
using (var conn = new SqlConnection(connectionString))
{
    conn.Open();
    var cmd = conn.CreateCommand();
    cmd.CommandText = "SELECT CAST('1.01;21.2;21.7' AS UDT_Point3D)";
    var point = (UDT_Point3D)cmd.ExecuteScalar();
}
</pre>
<p>A partir de agora é questão de utilizar a criatividade ao identificar situações onde a utilização de tipos CLR é justificável no SQL Server.</p>