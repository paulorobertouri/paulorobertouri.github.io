> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Caminhando mais um pouco com o Apache Cassandra após a instalação, vamos nos conectar ao servidor e realizar algumas operações, como criar uma “tabela”, inserir, alterar, consultar e remover registros.</p>
<p>Para isso, esteja com o “cassandra.bat” (servidor) rodando e utilize o arquivo “cassandra-cli.bat” (cliente) como prompt de comando para se conectar ao Cassandra, executando as seguintes linhas:</p>
<pre class="brush: powershell; notranslate">connect localhost/9160</pre>
<p><img src="/blog/archive-media/d3b16c9e38f0ccf2a2e6.png" alt="" /></p>
<p>Com o comando abaixo você irá listar as “tabelas” (keyspaces) que você tem em seu servidor:</p>
<pre class="brush: powershell; notranslate">show keyspaces</pre>
<p><img src="/blog/archive-media/177910ade9d311317dd9.png" alt="" /></p>
<p>Para adicionar um novo keyspace, você terá que parar a aplicação fechando o prompt do “cassandra.bat”, em seguida, ir ao arquivo “conf\storage-conf.xml” e encontrar a tag “Keyspaces”:</p>
<p><img src="/blog/archive-media/742b90aa77c2213507c0.png" alt="" /></p>
<p>Mesmo que poderíamos utilizar o Keyspace1 na demonstração, iremos adicionar uma segunda tag chamada Toys mais simples, que será nossa “tabela” de exemplo:</p>
<pre class="brush: xml; notranslate">
    &lt;Keyspace Name="ToyStore"&gt;
      &lt;ColumnFamily Name="Toys" CompareWith="UTF8Type" /&gt;
&lt;ReplicaPlacementStrategy&gt;org.apache.cassandra.locator.RackUnawareStrategy&lt;/ReplicaPlacementStrategy&gt;
      &lt;ReplicationFactor&gt;1&lt;/ReplicationFactor&gt;
      &lt;EndPointSnitch&gt;org.apache.cassandra.locator.EndPointSnitch&lt;/EndPointSnitch&gt;
    &lt;/Keyspace&gt;
</pre>
<p><img src="/blog/archive-media/160ff313c26957e9538d.png" alt="" /></p>
<p>Iniciando o “cassandra.bat”, conectando-se novamente com o prompt cliente teremos mais um keyspace:</p>
<p><img src="/blog/archive-media/0b5f9de8be6fa05b9e6d.png" alt="" /></p>
<p>Agora nosso primeiro “insert”, definimos que o registro com chave “Bola” terá “Azul” como valor para a coluna “Cor”:</p>
<pre class="brush: powershell; notranslate">set ToyStore.Toys['Bola']['Cor'] = 'Azul'</pre>
<p><img src="/blog/archive-media/609fcad9656e3a94047a.png" alt="" /></p>
<p>Agora atualizamos a “Cor” para “Vermelho” e adicionamos a coluna “Tamanho” com valor 3 (veja que teremos um erro com o valor 3, visto que definimos que trabalharíamos somente com UTF8Type (ou texto) na definição da ‘tabela’):</p>
<pre class="brush: powershell; notranslate">
set ToyStore.Toys['Bola']['Cor'] = 'Vermelho'
set ToyStore.Toys['Bola']['Tamanho'] = 3
</pre>
<p><img src="/blog/archive-media/9924d81f6889a155f38f.png" alt="" /></p>
<p>Para recuperar estes valores, utilizamos o comando get informando a chave do registro:</p>
<pre class="brush: powershell; notranslate">get ToyStore.Toys['Bola']</pre>
<p><img src="/blog/archive-media/f015442559cdee77706b.png" alt="" /></p>
<p>Ou também informando a coluna desejada:</p>
<pre class="brush: powershell; notranslate">get ToyStore.Toys['Bola']['Cor']</pre>
<p><img src="/blog/archive-media/7d38649bdc089f785709.png" alt="" /></p>
<p>Por fim, um count:</p>
<pre class="brush: powershell; notranslate">count ToyStore.Toys['Bola']</pre>
<p><img src="/blog/archive-media/34752b8e1da78979f4c6.png" alt="" /></p>
<p>E excluindo o registro:</p>
<pre class="brush: powershell; notranslate">del ToyStore.Toys['Bola']</pre>
<p><img src="/blog/archive-media/bff87bfe972f4e31db10.png" alt="" /></p>
<p><strong>Referência:</strong><br />
<a href="http://www.divconq.com/2010/how-to-add-and-retrieve-data-from-a-cassandra-database" target="_blank" rel="noopener noreferrer">http://www.divconq.com/2010/how-to-add-and-retrieve-data-from-a-cassandra-database</a></p>