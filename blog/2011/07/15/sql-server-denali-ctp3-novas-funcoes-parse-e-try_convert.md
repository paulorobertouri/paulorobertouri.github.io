> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Dentre as funções que foram lançadas com este novo CTP do SQL Server Denali, temos algumas que realmente facilitam e muito o dia-a-dia dos DBAs e desenvolvedores, sendo as principais: PARSE, TRY_PARSE e TRY_CONVERT.</p>
<p><strong>Função TRY_CONVERT</strong></p>
<p>A partir de agora, ao invés de receber mensagens de erro como “The conversion of a varchar data type to a datetime data type resulted in an out-of-range value” ou ter que desenvolver suas próprias funções de CONVERT para situações que podem gerar erros, temos o TRY_CONVERT. O TRY_CONVERT permite converter valores da mesma forma que a função CONVERT, com o diferencial de não gerar erro quando não é possível recuperar um valor, exemplo:</p>
<p><img src="/blog/archive-media/a551f380aa2aa348637a.png" alt="" /></p>
<p><strong>Função PARSE</strong></p>
<p>Também foram inseridas neste CTP as funções de PARSE, que permitem conversão de textos para algum tipo escolhido, também com a possibilidade de informar qual a cultura a ser utilizada, exemplo “pt-BR” (Brasil) e “en-US” (Inglês USA), utilizando nativamente CLR:</p>
<p><img src="/blog/archive-media/1a59bdd9004219b042cd.png" alt="" /></p>
<p><strong>Função TRY_PARSE</strong></p>
<p>Também o método PARSE possui sua variação TRY_PARSE, que retorna NULL quando não for possível a conversão:</p>
<p><img src="/blog/archive-media/c6e9f25143b550e4ad76.png" alt="" /></p>
<p>Próxima semana, também apresentarei novas funcionalidades que estão disponíveis neste CTP!</p>