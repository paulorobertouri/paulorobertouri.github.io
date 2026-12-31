> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p><em>Olá pessoas, faz um bom tempo que não escrevo nada no blog, mas achei interessante disponibilizar alguns assuntos que estou trabalhando em um treinamento de SQL realizado na <a title="EuroIT Tecnologia - Sistema para Locadora de Veículos" href="http://www.euroit.com.br" target="_blank" rel="noopener noreferrer">EuroIT</a>, sendo o primeiro deles um passo-a-passo sobre como criar/normalizar tabelas no SQL Server, que achei interessante compartilhar no blog, devido à abordagem mais prática adotada.</em></p>
<p>Para criar uma tabela em qualquer banco de dados, é necessário pensar como organizar os registros que serão inseridos nela, para não termos situações onde temos um monte de dados sem uma ordem adequada ou que permita identificar o que esta salvo lá, ex.:</p>
<p><i>João Batista Queiroz, Travessa da Lapa 5034, Joãozinho, 83792-000, 39382872A, 56877848454-54, 012.216.549-12, M, I, 2006-12-12, 1985-01-01</i></p>
<p>Para isso requer o uso de colunas para organizar estes dados, ex.:</p>
<table border="1" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td>Nome</td>
<td>Endereço</td>
<td>Apelido</td>
<td>…</td>
</tr>
<tr>
<td>João Batista Queiroz</td>
<td>Travessa da Lapa 5034</td>
<td>Joãozinho</td>
<td>…</td>
</tr>
</tbody>
</table>
<p>Também é importante utilizar nomes que realmente especifiquem que dado esta armazenado em cada coluna e nas tabelas, ex.: Coluna Nome da tabela Cliente, para armazenar o nome do cliente.</p>
<p>Obs. 1: Em algumas empresas também se adotam nomenclaturas para as tabelas e as colunas, ex.: <em>T0001_CLIENTE, C0001_NOME, N0001_DDD, N0001_TELEFONE …</em></p>
<p>Ao criar as colunas, se deve pensar também no trabalho que será necessário para organizar estes dados nestas colunas, como no caso os “endereços”.:</p>
<p>1. Que se pode não ser dividido, tendo toda a informação em uma coluna “endereço”</p>
<p>2. Que se pode dividir nas colunas: logradouro, número, bairro, complemento, CEP, cidade, estado, país…</p>
<p>3. Que se pode dividir em uma forma mais detalhada: tipo de logradouro (rua, avenida, praça…), prefixo do logradouro (coronel, marechal, tenente, presidente, são, santa, santo, novo…), logradouro (Teixeira Martins, José, Maria), sufixo do logradouro (I, II, III…)…</p>
<p>O problema do detalhamento para deixar os dados bem organizados, é o trabalho que será necessário para organizar estes dados em muitos colunas ao ponto de ficar muito complexo e requerer um esforço demasiado em comparação à forma que estes dados serão utilizados pelos usuário.</p>
<p>Obs. 2: Também se frisar a existência de limites de colunas para as tabelas, como 1024 colunas no SQL Server (ref. <a href="http://msdn.microsoft.com/en-US/library/ms143432.aspx">http://msdn.microsoft.com/en-US/library/ms143432.aspx</a>)</p>