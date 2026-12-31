> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Para uma demonstração simples de como desenvolver um EndPoint de get/set com o Cassandra em .NET, utilizei a biblioteca Aquiles v0.6.4.2 (<a href="http://aquiles.codeplex.com/" target="_blank" rel="noopener noreferrer">http://aquiles.codeplex.com/</a>), que mesmo com pouca documentação, permite uma implementação fácil e bem intuitiva.</p>
<p>Por que criarei um EndPoint/WebService? Pois WebServices permitem facil interação com qualquer aplicação independente de plataforma.</p>
<p>O primeiro passo foi adicionar e referenciar as DLLs da biblioteca em um projeto Web Service:</p>
<p><img src="/blog/archive-media/1c65a900a8d5887ed60c.png" alt="" /></p>
<p>Configurei o web.config, de acordo com meu cenário (onde o Cassandra esta no ‘localhost’, porta 9160):</p>
<pre class="brush: xml; notranslate">
  &lt;configSections&gt;
    ...
    &lt;section name="aquilesConfiguration" type="Aquiles.Configuration.AquilesConfigurationSection,Aquiles"/&gt;
  &lt;/configSections&gt;

  &lt;aquilesConfiguration&gt;
    &lt;clusters&gt;
      &lt;add friendlyName="LocalCassandra"&gt;
        &lt;connection poolType="SIZECONTROLLEDPOOL" factoryType="BUFFERED"/&gt;
        &lt;endpointManager type="ROUNDROBIN" defaultTimeout="6000"&gt;
          &lt;cassandraEndpoints&gt;
            &lt;add address="localhost" port="9160"/&gt;
          &lt;/cassandraEndpoints&gt;
        &lt;/endpointManager&gt;
      &lt;/add&gt;
    &lt;/clusters&gt;
  &lt;/aquilesConfiguration&gt;
</pre>
<p><img src="/blog/archive-media/6c3d1fbc6323179722ab.png" alt="" /></p>
<p>E criei um WebService bem simples utilizando o keyspace ToyStore do artigo anterior:</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Web.Services;

namespace CassandraEndPoint
{
    using Aquiles.Command;
    using Aquiles;
    using Aquiles.Helpers.Encoders;

    [WebService]
    public class wsToyStore : WebService
    {
        const string cassandraConn = "LocalCassandra";
        const string columnFamily = "Toys";
        const string keyspace = "ToyStore";

        [WebMethod]
        public string GetToyColumn(string key, string columnName)
        {
            AquilesHelper.Initialize();

            var cmd = new GetCommand
            {
                KeySpace = keyspace,
                ColumnFamily = columnFamily,
                Key = key
            };

            cmd.ColumnName = ByteEncoderHelper.UTF8Encoder.ToByteArray(columnName);

            using (var connection = AquilesHelper.RetrieveConnection(cassandraConn))
            {
                connection.Open();
                connection.Execute(cmd);
                connection.Close();
            }

            if (cmd.Output == null)
                return string.Empty;

            var bytes = cmd.Output.Column.Value;

            var value = ByteEncoderHelper.UTF8Encoder.FromByteArray(bytes);

            return value;
        }

        [WebMethod]
        public void SetToyColumn(string key, string columnName, string value)
        {
            AquilesHelper.Initialize();

            var cmd = new InsertCommand
            {
                KeySpace = keyspace,
                ColumnFamily = columnFamily,
                Key = key
            };

            cmd.Column =
                new Aquiles.Model.AquilesColumn()
                {
                    ColumnName = ByteEncoderHelper.UTF8Encoder.ToByteArray(columnName),
                    Value = ByteEncoderHelper.UTF8Encoder.ToByteArray(value),
                    Timestamp = DateTime.Now.Ticks
                };

            using (var connection = AquilesHelper.RetrieveConnection(cassandraConn))
            {
                connection.Open();
                connection.Execute(cmd);
                connection.Close();
            }
        }
    }
}
</pre>
<p>E como resultado, o método SetToyColumn para inserir ou alterar o valor de uma coluna.</p>
<p><img src="/blog/archive-media/1f0a057680b267cab7ae.png" alt="" /></p>
<p>E o método GetToyColumn, para recuperar estes valores:</p>
<p><img src="/blog/archive-media/ece341f5ed5cce9efc63.png" alt="" /></p>
<p>A biblioteca mais low-level que pode ser encontrada para trabalhar com Apache Cassandra e C# é a Thrift, mas podem ser encontradas outras mais high-level que até têm suporte á LINQ, como a Cassandraemon.</p>
<p>Abaixo a relação de bibliotecas:</p>
<p><strong>Thrift:<br />
<a href="http://incubator.apache.org/thrift"></a></strong><a href="http://incubator.apache.org/thrift" target="_blank" rel="noopener noreferrer">http://incubator.apache.org/thrift</a></p>
<p><strong>Aquiles:<br />
<a href="http://aquiles.codeplex.com"></a></strong><a href="http://aquiles.codeplex.com" target="_blank" rel="noopener noreferrer">http://aquiles.codeplex.com</a></p>
<p><strong>Hector Sharp:<br />
<a href="http://www.hectorsharp.com"></a></strong><a href="http://www.hectorsharp.com" target="_blank" rel="noopener noreferrer">http://www.hectorsharp.com</a></p>
<p><strong>Fluent Cassandra:<br />
<a href="http://github.com/managedfusion/fluentcassandra"></a></strong><a href="http://github.com/managedfusion/fluentcassandra" target="_blank" rel="noopener noreferrer">http://github.com/managedfusion/fluentcassandra</a></p>
<p><strong>Cassandraemon:<br />
<a href="http://cassandraemon.codeplex.com"></a></strong><a href="http://cassandraemon.codeplex.com">http://cassandraemon.codeplex.com</a></p>