> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Quando vi no “Books Online” as funções IIF e CHOOSE para o SQL Server Denali CTP3, pensei de imediato que finalmente será possível substituir alguns “CASE WHEN THEN END” para algo mais limpo!</p>
<p>Mas antes de pensar em IIF() e CHOOSE(), um lembrete extremamente importante: <em>ISNULL(), NULLIF() e CASE WHEN não morreram no SQL Server Denali, Amen!</em></p>
<p><strong>Função IIF</strong></p>
<p>Para mostrar como o código ficou mais limpo com IIF, abaixo exemplos da utilização do CASE e a mesma lógica com IIF:</p>
<p><img src="/blog/archive-media/e144473d8ad367ef88f8.png" alt="" /></p>
<p>Mas isso não quer dizer que as expressões ficaram restritas com IIF, exemplo:</p>
<p><img src="/blog/archive-media/7893df52d13b1eac5e72.png" alt="" /></p>
<p><em>(Os exemplos com EXISTS e COLLATE ficaram bizarros…)</em></p>
<p><strong>Função CHOOSE</strong></p>
<p>Também temos exemplos de código mais limpo com o uso de CHOOSE ao invés do tradicional CASE:</p>
<p><img src="/blog/archive-media/5b39151247dfbac0843e.png" alt="" /></p>
<p>Note que assim como na utilização do CASE, o CHOOSE retorna NULL quando não existe uma alternativa válida como resultado:</p>
<p><img src="/blog/archive-media/213bbdf0878a3cd9e3e9.png" alt="" /></p>
<p>Mas como não contamos com um ELSE na função CHOOSE, temos que utilizar um ISNULL para retornar um valor padrão nas situações que não possuem alternativa válida:</p>
<p><img src="/blog/archive-media/2f7bf10cb5e36e4407ef.png" alt="" /></p>
<p><strong>Recomendação</strong></p>
<p>Por fim, <em>não comece a substituir CASE e as funções ISNULL, NULLIF por CHOOSE e IIF só porque “fica mais bonito”.</em></p>
<p><img src="/blog/archive-media/e16c9419d388735ce9d0.png" alt="" /></p>