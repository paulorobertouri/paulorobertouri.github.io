> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Pessoalmente considero o Excel a segunda melhor ferramentas para trabalhar com banco de dados (depois do conjunto de ferramentas do SQL Server – <a href="http://en.wikipedia.org/wiki/SQL_Server_Reporting_Services">SSRS</a>, SSAS, SSAS e Management Studio). O maior diferencial do Excel esta na facilidade de criar uma interface amigável e flexível para com o usuário final, uma atividade que é um pouco mais complexa com o Report Builder do SQL Server (SSRS).</p>
<p>Neste meu primeiro tópico trabalhando com o Excel, estarei demonstrando a flexibilidade da ferramenta para tratar dados de data por meio de uma tabela dinâmica. Mesmo que para DBAs e para alguns desenvolvedores familiarizados com SQL esta tarefa seja muito fácil, nem se pode auxiliar usuário final trabalhar com os dados direto do banco de dados, desta forma ferramentas como Excel e Report Builder se fazem necessárias.</p>
<p>Agrupar valores por Dia, Mês e Ano em SQL pode ser resolvido por queries simples como:</p>
<div><code>SELECT YEAR(dataPla) AS Ano<br />
, MONTH(dataPla) AS Mes<br />
, DAY(dataPla) AS Dia<br />
, SUM(valorPla) AS Total<br />
FROM Planilha<br />
GROUP BY YEAR(dataPla)<br />
, MONTH(dataPla)<br />
, DAY(dataPla)</code></div>
<p>Ainda assim é um desafio ensinar o usuário final fazer suas próprias queries. Então vamos ao Excel! Tendo a massa de dados no Excel, que pode ser conseguida exportando os resultados de uma consulta SQL pelo Management Studio ou importada pelo próprio Excel ou gerada de alguma outra ferramenta, vamos analisar os dados.</p>
<p>No exemplo, tenho uma coluna Data e outra de Valor, uma estrutura bem simples para ser utilizada como modelo para outras situações.</p>
<p><img src="/blog/archive-media/9a376f937510d182157d.png" alt="" /></p>
<p>Selecione algum campo de sua massa de dados, de preferência a primeira linha da primeira coluna.</p>
<p><img src="/blog/archive-media/ee451dec3a440bfcd7b9.png" alt="" /></p>
<p>Formate como uma tabela, utilizando a opção “Formatar como Tabela” do menu “Início”:</p>
<p><img src="/blog/archive-media/62bd9d36acfb3d1d459f.png" alt="" /></p>
<p>Informe a seleção e marque a opção “Minha tabela tem cabeçalhos” se for válida.</p>
<p><img src="/blog/archive-media/33d555229944e6a82d3e.png" alt="" /></p>
<p>Pronto, o primeiro passo resultará numa tabela onde estão identificadas as colunas e linhas (estas colunas permitem filtros e ordenação dos dados de forma simples).</p>
<p><img src="/blog/archive-media/a8d30e268e63b4a62665.png" alt="" /></p>
<p>Como segundo passo, no menu Design, selecione a opção “Resumir com Tabela Dinâmica”.</p>
<p><img src="/blog/archive-media/ea0a7e9d2776d6fa08fc.png" alt="" /></p>
<p>Defina a tabela ou intervalo a ser analisado.</p>
<p><img src="/blog/archive-media/a0b0893672279ee1af35.png" alt="" /></p>
<p>Após prosseguir, o segundo passo terá como resultado a estrutura para a manipulação da tabela dinâmica.</p>
<p><img src="/blog/archive-media/b345de875b135c8424c7.png" alt="" /></p>
<p>No terceiro passo, arraste o campo de data para a área “Rótulos de Linha” e o campo de valores para a área “Valores”, tendo o seguinte resultado.</p>
<p><img src="/blog/archive-media/06b1cae8b2fe219dda70.png" alt="" /></p>
<p>Selecione a coluna de “Rotulo de Linha” da tabela dinâmica e verifique se os tipos de dados são do tipo Data.</p>
<p><img src="/blog/archive-media/bac1f93132e8738fb004.png" alt="" /></p>
<p>Conforme o menu “Início”:</p>
<p><img src="/blog/archive-media/2f061a641f9991a6f3a8.png" alt="" /></p>
<p>Neste quarto passo, selecione no menu Opções, a opção “Agrupar Seleção”:</p>
<p><img src="/blog/archive-media/06c640e0f1636ccc75e3.png" alt="" /></p>
<p>Será exibida a seguinte janela, nela informe os agrupamentos que você deseja utilizar.</p>
<p><img src="/blog/archive-media/112ce1e06cb84018ca79.png" alt="" /></p>
<p>Pronto, o resultado deste tutorial é uma tabela dinâmica agrupando os valores por data (ano, trimestre, mês, dia).</p>
<p><img src="/blog/archive-media/ccbb886d0c769e7c5674.png" alt="" /></p>
<p>Espero que as informações deste post venham a auxiliar em futuras necessidades.</p>
<p>Esqueci de um detalhe, para gerar os totais pelos grupos (ano, trimestre, mes), é possivel pela opção “Mostrar Todos os Subtotais no Início do Grupo” no menu “Design\Subtotais”.</p>
<p><img src="/blog/archive-media/c78d2aea654e72ca6ef7.png" alt="" /> </p>
<p>E o resultado será a soma dos valores por Mês, Trimestre e Ano!</p>
<p><img src="/blog/archive-media/c5f4676edf5d17ed92af.png" alt="" /></p>
<p>Se quiserem saber mais informações sobre trabalhar com Excel para tratamento de dados, me deixo à disposição a desenvolver novos temas que forem sugeridos e esclarecer dúvidas sobre este e outros assuntos.</p>
<p>Agradecimentos a <strong>Ísis Sayuri</strong> pelo desafio que me motivou a escrever este post.</p>