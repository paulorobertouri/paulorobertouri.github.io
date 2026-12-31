> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Logo vão lançar mais uma versão do Visual Studio (possível 2012), e eu ainda não tinha nada escrito sobre o Schema Compare e Data Compare.</p>
<p>Então, vamos conhecer esta ferramenta! As versões Premium e Ultimate do Visual Studio 2010 tem duas ferramentas para comparar bancos de dados, uma em questão estrutural, outra em questão de dados, bem úteis para acompanhar as mudanças dos bancos de dados em ambientes de desenvolvimento e produção, além de outras atividades do dia-a-dia dos DBAs.</p>
<p>Se você esta trabalhando com o Visual Studio 2008 Team System, é possível utilizar o Schema/Data Compara com a instalação do “Visual Studio Team System 2008 Database Edition GDR R2”:<br />
<a href="http://www.microsoft.com/downloads/en/details.aspx?FamilyID=bb3ad767-5f69-4db9-b1c9-8f55759846ed">http://www.microsoft.com/downloads/en/details.aspx?FamilyID=bb3ad767-5f69-4db9-b1c9-8f55759846ed</a></p>
<p>Neste primeiro artigo, vamos conhecer o Schema Compare, que compara dois bancos de dados a nível estrutural.</p>
<p>No menu Data, temos a opção New Schema Comparison:</p>
<p><img src="/blog/archive-media/d7ebd055a576ed90d10b.png" alt="" /></p>
<p>Na tela seguinte, informaremos os bancos de dados a serem comparados, e também será possível definir alguns critérios para comparação (Options):</p>
<p><img src="/blog/archive-media/0ea4ddc0b13185b623b3.png" alt="" /></p>
<p>Configure ou escolha os bancos de dados a serem comparados:</p>
<p><img src="/blog/archive-media/f01a24661f4d26d4d44c.png" alt="" /></p>
<p>E do lado esquerdo (Source) deixe o banco de dados cuja estrutura será aplicada sobre o banco de dados informado ao lado direito (Target):</p>
<p><img src="/blog/archive-media/e09d37d5f3ecae0f0f9a.png" alt="" /></p>
<p>Após prosseguir com as configurações, teremos como resultado uma tela que mostra as semelhanças e diferenças dentre estes os dois bancos de dados:</p>
<p><img src="/blog/archive-media/c978e1082bae6991b852.png" alt="" /></p>
<p>Onde tiver Update Action como “Skip”, serão estruturas que não podem ser alteradas ou que já estão de acordo com o banco de dados Source.</p>
<p>No caso da Update Action “Create”, as estruturas a serem criadas, e “Drop”, as estruturas a serem excluídas.</p>
<p><img src="/blog/archive-media/4eb507fe61624fc8ab92.png" alt="" /></p>
<p>Clicando sobre a Update Action entre as comprarações, será possível ignorar a comparação informando “Skip”.</p>
<p><img src="/blog/archive-media/1050afad4b83d8c55a6a.png" alt="" /></p>
<p>Também é possível filtrar para somente as estruturas com Update Action diferentes, iguais ou que não serão ignoradas (Non Skip) sejam exibidas:</p>
<p><img src="/blog/archive-media/cd422d744301c02164d3.png" alt="" /></p>
<p>Repare que até mesmo SQL Files são comparados, então para evitar conflitos ou problemas por causa desta comparação, marque os SQL Files como “Skip”:</p>
<p><img src="/blog/archive-media/d2e626eb6bd5a8b5bd59.png" alt="" /></p>
<p>Por fim, aplique as alterações sobre o banco de dados Target:</p>
<p><img src="/blog/archive-media/1ff3f827eb86ae468e8f.png" alt="" /></p>
<p>Alterações aplicadas, ainda tem estruturas diferentes aparecendo?</p>
<p><img src="/blog/archive-media/7a076ec63d87ea476374.png" alt="" /></p>
<p>Clique em Refresh, para o Visual Studio realizar uma nova comparação entre as estruturas:</p>
<p><img src="/blog/archive-media/5940e3bc3ec923785241.png" alt="" /></p>
<p>Simples, prático e com pouca complexidade, Schema Compare agora é mais um ótimo recurso para o dia-a-dia dos DBAs!</p>
<p>Para operações de comparação mais complexas, recomendo utilizar a opção “Export To Editor” e ajustar o script de comparação, evitando conflitos.</p>