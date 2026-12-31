> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Neste artigo vou tratar do Mongo DB, um sistema de banco de dados orientado á documentos, isso quer dizer que ele também é um NoSQL, mas diferente do Cassandra, ele é mais flexível em termos de consultas (query) e gerenciamento, além de possuir uma ótima documentação para o pessoal de desenvolvimento (PHP, C++, C#, Java, Ruby, Python…).</p>
<p>Para um primeiro passo, vamos à instalação no Windows, começando pelo download:<br />
<a href="http://www.mongodb.org/downloads">http://www.mongodb.org/downloads</a></p>
<p>Após extrair os arquivos, crie as pastas “data” e “logs”:</p>
<p><img src="/blog/archive-media/7e0805fef3e68ca4da53.png" alt="" /></p>
<p>Para instalação, é interessante utilizar o prompt do DOS para acompanhar mensagens de erro que venham aparecer. Por questões de acessos, executar o prompt do DOS como Administrador também poderá ajudar, pois será criado um serviço do Windows durante o processo de instalação.</p>
<p>Na pasta “bin” execute o seguinte comando, informando o caminho para um arquivo de logs e a pasta onde ficarão os arquivos de dados.</p>
<pre class="brush: powershell; notranslate">
mongod --bind_ip 127.0.0.1 --logpath c:\mongodb\logs\mongo.log --logappend --dbpath c:\mongodb\data --directoryperdb --install
</pre>
<p><img src="/blog/archive-media/c6d9f9f73920d9abe1ed.png" alt="" /></p>
<p>Se tudo funcionar corretamente, haverá entre os serviços do Windows o Mongo DB, agora basta iniciá-lo:</p>
<p><img src="/blog/archive-media/bc42313a8f2f25c73355.png" alt="" /></p>
<p>Para desinstalação, também bem simples, utilize o comando:</p>
<pre class="brush: powershell; notranslate">
mongod --remove
</pre>
<p><img src="/blog/archive-media/33b2afd931404a973378.png" alt="" /></p>
<p>O Mongo DB também possui seu prompt de comando (mongo.exe), que por padrão já se conecta ao servidor local:</p>
<p><img src="/blog/archive-media/a2e105e75c7428be3d2c.png" alt="" /></p>
<p>Alguns comandos como o help poderão ajudar a entender como “navegar” com o prompt, não chega aos pés do help do “PowerShell”, mas ajuda.</p>
<p>Para demonstrar a criação de um banco de dados e “tabelas”, vamos primeiro relacionar os bancos de dados existentes:</p>
<pre class="brush: powershell; notranslate">
show dbs
</pre>
<p><img src="/blog/archive-media/bc537f6c56a1570de543.png" alt="" /></p>
<p>Definir qual banco será utilizado (detalhe, ele ainda não precisa existir para ser utilizado) e para “materializá-lo” basta fazer um insert em uma “tabela” que também não precisa existir ainda, que o Mongo DB se encarregará de criar toda a estrutura para salvar seus dados:</p>
<pre class="brush: powershell; notranslate">
use nomeDoBanco

db.coluna.insert({id: 1, nome: 'Paulo'})
</pre>
<p><img src="/blog/archive-media/f7a27a7270f4ecc922f8.png" alt="" /></p>
<p>Para uma primeira consulta, criaremos um registro com o comando insert e recuperaremos este valor com comando find. Por fim removendo os registros com o comando remove, sob o critério que os registros a serem apagados tenham a “coluna” id com o valor ‘1’:</p>
<pre class="brush: powershell; notranslate">
db.coluna.insert({id: 1, nome: 'valor'})

db.coluna.find()

db.coluna.remove({id: 1})

db.coluna.find()
</pre>
<p><img src="/blog/archive-media/8c9e87ae55e5a3ef9a7b.png" alt="" /></p>
<p>Removendo todos os dados com o comando remove sem estabelecer critério, vamos ao “UPDATE”, onde com uma variável será possível capturar o registro e realizar as alterações. Para que as alterações tenham efeito, usaremos o comando update segundo um determinado critério (como um WHERE no SQL) e a variável com os valores a serem alterados (como um SET no SQL).</p>
<pre class="brush: powershell; notranslate">
db.coluna.remove()

db.coluna.insert({id: 1, nome: 'valor'})

var variavel = db.coluna.findOne({id: 1})

variavel

variavel.nome = 'novo valor'

variavel

db.coluna.update({id: 1}, variavel}

db.coluna.findOne({id: 1})
</pre>
<p><img src="/blog/archive-media/145b12e51153d104478b.png" alt="" /></p>
<p>Apresentado o Mongo DB, amanhã vou utilizar o “driver” que a própria Mongo DB desenvolve e dá suporte, demonstrando como criar um GET/SET simples com C#.</p>
<p>Antes de eu ter terminado este artigo, nosso amigo Márcio F. Althmann (<a href="http://twitter.com/mfalthmann">@mfalthmann</a>) escreveu sobre a experiência dele com o MongoDB e o ASP.NET MVC 3, vale a pena conferir:<br />
<a href="http://www.marcioalthmann.net/2011/01/brincando-com-o-mongodb" target="_blank" rel="noopener noreferrer">http://www.marcioalthmann.net/2011/01/brincando-com-o-mongodb</a></p>