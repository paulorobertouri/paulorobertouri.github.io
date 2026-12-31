> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas! Estou sobrevivendo a minha terceira semana doente, totalmente dopado!</p>
<p>Mudando de assunto… dias atrás, estive revendo alguns artigos e percebi que não mostrei como fazer de forma “rápida e prática” a publicação (deployment/instalação) de Assemblies CLR no SQL Server pelo Visual Studio… Então vamos à demonstração, mas antes algumas dicas:</p>
<ol>
<li>Se possível, execute o Visual Studio como Administrador (Causa de 1/3 dos problemas que já me relataram sobre este procedimento).</li>
<li>Se você estiver acessando <strong>Web Services</strong> dentro do seu assembly, não se esqueça de determinar um <strong>Permission Level</strong> adequado nas propriedades do projeto (no mínimo: <strong>External</strong>), e após o deploy, será necessário criar manualmente os assemblies dos “<strong>XmlSerializers</strong>”.<br />
(at.: <a href="https://sqlfromhell.wordpress.com/2010/03/07/webservice-e-funes-clr-no-sql-server/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2010/03/07/webservice-e-funes-clr-no-sql-server/</a> )</li>
<li><strong>Habilite o suporte a CLR</strong> no servidor. E se necessário, <strong>TRUSTWORTHY</strong> do banco de dados.<br />
(at.: <a href="https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/09/19/habilitando-clr/</a> )</li>
<li>Verifique se o usuário possui <strong>permissões adequadas</strong> para a criação dos assemblies e objetos.</li>
</ol>
<p>Agora vamos à publicação!</p>
<p>Primeiramente, será necessário alterar o build do Visual Studio para “Release”.</p>
<p><img loading="lazy" src="/blog/archive-media/3222a3363a1f2981ab9f.jpg" alt="" width="399" height="97" /></p>
<p>Nas propriedades do projeto, defina corretamente a Connection String do banco de dados onde será realizada a publicação.</p>
<p><img loading="lazy" src="/blog/archive-media/6e15493a79a41b33d2d7.jpg" alt="" width="458" height="346" /></p>
<p>E por fim, botão direito sobre o projeto e <strong>Deploy</strong>!</p>
<p><img loading="lazy" src="/blog/archive-media/1ae8d0015f5a1c830575.jpg" alt="clip_image006[4]" width="330" height="193" /></p>
<p>Se tudo ocorrer corretamente, você terá uma mensagem de sucesso do Visual Studio.</p>
<p><img loading="lazy" src="/blog/archive-media/7e0d05ad1b2c968085cb.jpg" alt="" width="500" height="195" /></p>
<p>E no banco de dados, será possível encontrar o assembly do seu projeto e os objetos que foram desenvolvidos (funções, procedimentos armazenados, gatilhos, tipos), exemplo:</p>
<p><img loading="lazy" src="/blog/archive-media/e6220b4aea71a143e895.jpg" alt="" width="374" height="319" /></p>
<p>Agora que concluímos a série de introdução sobre CLR no SQL Server, vamos poder nos aprofundar um pouco mais nos próximos artigos, aguardem!</p>
<p><strong>Artigos relacionados:</strong></p>
<p>Trabalhando com CLR<br />
<a href="https://sqlfromhell.wordpress.com/category/trabalhando-com-clr/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/category/trabalhando-com-clr/</a><a href="https://sqlfromhell.wordpress.com/2009/10/17/fsharp/" target="_blank" rel="noopener noreferrer"></a></p>