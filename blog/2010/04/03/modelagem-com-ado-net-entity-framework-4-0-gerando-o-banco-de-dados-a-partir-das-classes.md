> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoal!</p>
<p>Para quem já me conhece, sabe que sou fã de bancos de dados Orientados a Objetos (ex.: Caché), pelo simples fato de trabalhar diretamente com classe no banco de dados (e a forma de trabalhar com SQL do Caché é muito legal). Mesmo que a maioria dos bancos de dados são relacionais e outros hierárquicos, vale a pena pensar na Orientação a Objetos como uma forma de abstrair as entidades do banco.</p>
<p>Um dos melhores conceitos de abstração de banco de dados com a utilização de classes que tenho trabalhado é o <strong>ADO.NET Entity Framework</strong>, que teve uma evolução considerável na plataforma .NET 4.0.</p>
<p>Acho que falei muito, então vamos ver como utilizar o <strong>Visual Studio 2010</strong>, como uma ferramenta de abstração do banco de dados (pensando aqui em orientação a objetos) com o <strong>Entity Data Model</strong>!</p>
<p>First, eu criei um projeto “Console Application” bem simples, só para efeitos de demonstração:</p>
<p><img loading="lazy" src="/blog/archive-media/411f791cb825ae92d852.jpg" alt="" width="286" height="247" /></p>
<p>Adiciono um “ADO.NET Entity Data Model” ao projeto:</p>
<p><img loading="lazy" src="/blog/archive-media/d0be664c5be3325ca95a.jpg" alt="" width="500" height="346" /></p>
<p>Visto que estamos pensando em começar a modelagem do ZERO, vamos partir de um Empty Model:</p>
<p><img loading="lazy" src="/blog/archive-media/80cbadc0836f5c09f4b6.jpg" alt="" width="500" height="445" /></p>
<p>Criado o modelo, podemos utilizar a Toolbox para acionar entidades, relacionamentos e heranças:</p>
<p><img loading="lazy" src="/blog/archive-media/1119f0d8b0bcc98f3ab1.jpg" alt="" width="493" height="346" /></p>
<p>Assim, adicionei uma entidade (ou classe) e a nomeei na abstração de “Cliente”, que será para o meu banco de dados a entidade “Clientes”:</p>
<p><img loading="lazy" src="/blog/archive-media/26c585fcdbd7c77f3a10.jpg" alt="" width="310" height="274" /></p>
<p>Adicionei também a propriedade Nome do tipo String:</p>
<p><img loading="lazy" src="/blog/archive-media/1da50855498c7b9320e8.jpg" alt="" width="500" height="351" /></p>
<p>Feito isso, vamos gerar o banco de dados! Então botão direito sobre o modelo e “Generate Database from Model”:</p>
<p><img loading="lazy" src="/blog/archive-media/28769c951ea60f14720c.jpg" alt="" width="341" height="330" /></p>
<p>Na próxima tela, é necessário definir uma conexão válida, escolher ou dar um nome ao banco de dados:</p>
<p><img loading="lazy" src="/blog/archive-media/b338dbc6b90d11c604f6.jpg" alt="" width="350" height="511" /></p>
<p>No caso, informei o nome de banco de dados que não existe ainda, assim a aplicação vai perguntar se desejo criá-lo:</p>
<p><img loading="lazy" src="/blog/archive-media/c6edf717d024671cc51d.jpg" alt="" width="492" height="199" /></p>
<p>Nice! Agora você pode ver a string de conexão do Entity Framework que será gravada no arquivo “.Config” da aplicação:</p>
<p><img loading="lazy" src="/blog/archive-media/c5764e26049ef8e29a18.jpg" alt="" width="500" height="482" /></p>
<p>Em seguida, o script de criação das tabelas no banco de dados. Informando um caminho válido na aplicação para salvar o script:</p>
<p><img loading="lazy" src="/blog/archive-media/6e2545938a2b0c70f120.jpg" alt="" width="500" height="482" /></p>
<p>Se você der uma olhada no mapeamento da entidade que foi criada, verá que a partir de agora ela referencia uma tabela no banco de dados:</p>
<p><img loading="lazy" src="/blog/archive-media/526e53d7adee91e533e8.jpg" alt="" width="500" height="213" /></p>
<p>Para gerar a tabela no banco de dados, abrirei o arquivo de criação das tabelas:</p>
<p><img loading="lazy" src="/blog/archive-media/642dedb1d08014b79044.jpg" alt="" width="286" height="241" /></p>
<p>Conectarei ao meu SQL Server:</p>
<p><img loading="lazy" src="/blog/archive-media/a3fbf6361cc8a2d3d911.jpg" alt="" width="443" height="346" /></p>
<p>Escolherei o banco de dados onde serão geradas as minhas tabelas:</p>
<p><img loading="lazy" src="/blog/archive-media/e376db87c50682db194f.jpg" alt="" width="500" height="397" /></p>
<p>Enfim, executar o script:</p>
<p><img loading="lazy" src="/blog/archive-media/ce8b7080191b3a3c8ca8.jpg" alt="" width="304" height="338" /></p>
<p>Se quiser conferir, no SQL Server Management Studio esta lá o banco de dados com toda a estrutura de tabelas que abstraí no modelo no Visual Studio 2010:</p>
<p><img loading="lazy" src="/blog/archive-media/caad037d8c8726113695.jpg" alt="" width="341" height="341" /></p>
<p>Então pessoal, agora temos uma ótima ferramenta para modelar as classe das aplicações .NET, que pode facilitar muito a modelagem do banco de dados. Não sei se vou escrever muita coisa sobre ADO.NET nas próximas semanas, mas sempre que possível vou dar uma palhinha do que existe para os desenvolvedores no mundo mais back-end.</p>