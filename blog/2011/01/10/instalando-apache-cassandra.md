> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Depois de uma breve explicação sobre o outro lado da moeda, vamos instalar e configurar o Apache Cassandra.</p>
<p>Primero passo, baixar uma versão binária estável:<br />
<a href="http://cassandra.apache.org/download" target="_blank" rel="noopener noreferrer">http://cassandra.apache.org/download</a><br />
(ex.: apache-cassandra-0.6.8-bin.tar.gz)</p>
<p>Descompactar:</p>
<p><img src="/blog/archive-media/312a59c19af3c062a1cb.png" alt="" /></p>
<p>Se você tentar executar o “cassandra.bat” na pasta bin:</p>
<p><img src="/blog/archive-media/f38168c28b333e9cab7b.png" alt="" /></p>
<p>Teremos o primeiro erro:</p>
<p><img src="/blog/archive-media/8b0749dfe969e7f57a67.png" alt="" /></p>
<p>Então, antes verifique se você tem o Java 6 instalado em seu equipamento, se não tive instale:</p>
<p><img src="/blog/archive-media/5ce41f2ef1a3a9503054.png" alt="" /></p>
<p>Depois de instalar, verifique se dentre as variáveis de sistema existe JAVA_HOME definido.</p>
<p>1. Propriedades do computador:</p>
<p><img src="/blog/archive-media/76151dd0d87d29b06266.png" alt="" /></p>
<p>2. Verifique se existe a variável JAVA_HOME configurada ou adicione uma nova:</p>
<p><img src="/blog/archive-media/bbc8b15127c534f89c05.png" alt="" /></p>
<p>3. Informe o nome da variável apontando para a pasta raiz do Java:</p>
<p><img src="/blog/archive-media/52dc1af6e2f6ce903c27.png" alt="" /></p>
<p>Com o Java instalado e configurado, vamos configurar os paths do Cassandra no arquivo storage-conf.xml da pasta conf:</p>
<p><img src="/blog/archive-media/b1292bb6f15db39ae81e.png" alt="" /></p>
<p>Procure as seguintes linhas:</p>
<p><img src="/blog/archive-media/baf297c4d1960a08e566.png" alt="" /></p>
<p>Onde estiver escrito “/var/lib/cassandra”, altere para o caminho da aplicação no Windows, exemplo “C:/Cassandra”:</p>
<p><img src="/blog/archive-media/3f4b679433fc5dd51d7c.png" alt="" /></p>
<p>Agora execute o cassandra.bat da pasta bin, e se tudo estiver ok, você terá a seguinte resposta:</p>
<p><em>INFO 22:42:28,061 Binding thrift service to localhost/127.0.0.1:9160<br />
INFO 22:42:28,066 Cassandra starting up…<br />
</em></p>
<p><img src="/blog/archive-media/0fda712c6793eabd48a8.png" alt="" /></p>
<p>Pronto, servidor Apache Cassandra funcionando!</p>
<p><strong>Referência:<br />
<a href="http://support.qualityunit.com/knowledgebase/developers/cassandra/cassandra-installation-on-windows-7.html"></a></strong><a href="http://support.qualityunit.com/knowledgebase/developers/cassandra/cassandra-installation-on-windows-7.html" target="_blank" rel="noopener noreferrer">http://support.qualityunit.com/knowledgebase/developers/cassandra/cassandra-installation-on-windows-7.html</a></p>