> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p><a title="Introdução ao SQL Server – Aula 1.1" href="https://sqlfromhell.wordpress.com/2013/01/23/introducao-ao-sql-server-aula-1-1/" target="_blank" rel="noopener noreferrer">Depois de definido quais as colunas que a tabela terá</a>, se faz necessário definir os tipos de dados que serão utilizados para cada coluna, ex.:</p>
<p>1. Nome do cliente, precisar ser armazenado como “Texto”,<br />
2. Número da rua como “Numérico”,<br />
3. Preço da gasolina como “Numérico”,<br />
4. Data de validade como “Data”…</p>
<p>Para isso, no SQL Server tem tipos de dados para cada uma destas situações:</p>
<p>1. Inteiro (-1, 0, 1, 2, 3, 4, …),<br />
2. Decimal (149.99),<br />
3. Flutuantes (π, 0.12515481…),<br />
4. Monetário ($ 149.99),<br />
5. Data/Hora (01/12/1987),<br />
6. Booleano (Verdadeiro/Falso),<br />
7. Texto</p>
<p>Obs.: Também existem outros tipos com finalidades bem específicas e complexas, como os tipos binários, XML, hierárquicos e geométricos, que não requerem atenção no momento.</p>
<h2>Inteiros</h2>
<p>Para o primeiro tipo numérico do SQL Server, se tem os tipos inteiros (bigint, int, smallint, tinyint), que possuem capacidade de armazenar números sem casas decimais, de diferentes intervalos.</p>
<p>O <b>tinyint</b> é capaz de armazenar números inteiros de 0 a 255, utilizando um 1 byte. Sendo suficientemente capaz de salvar o DDD de um telefone ou a idade de uma pessoa.</p>
<p>O <b>smallint</b> é capaz de armazenar números inteiros de -32,768 a 32,767, utilizando um 2 byte. Sendo suficientemente capaz de salvar a temperatura em ºC de uma cidade.</p>
<p>O <b>int</b> é capaz de armazenar números inteiros de -2,147,483,648 a 2,147,483,647, utilizando um 4 byte. Sendo suficientemente capaz de salvar um CEP sem os “-”.</p>
<p>O <b>bigint</b> é capaz de armazenar números inteiros de -9,223,372,036,854,775,808 a 9,223,372,036,854,775,807, utilizando um 8 byte. Sendo suficientemente capaz de salvar um CNPJ ou CPF.</p>
<h2>Decimais</h2>
<p>Para o segundo tipo numérico do SQL Server, se tem os tipos decimais (Decimal ou Numeric), que permitem armazenar números com casas decimais precisas, ou seja, o preço de uma casa 190.000,00, tem 8 dígitos, sendo 2 dígitos após a virgula, que será representado pelo tipo Decimal(8,2), segundo a sintaxe: Decimal(quantidade de dígitos, quantidade de dígitos após a virgula)</p>
<p>Esta precisão requer a utilização de um número um pouco maior de bytes em comparação aos outros tipos numéricos, conforme a relação:</p>
<p>1 a 9 dígitos, 5 bytes.<br />
10-19 dígitos, 9 bytes.<br />
20 a 28 dígitos, 13 bytes.<br />
29 a 38 dígitos, 17 bytes.</p>
<h2>Flutuantes</h2>
<p>Para o terceiro tipo numérico do SQL Server, os tipos flutuantes (real e float) não requerem da mesma precisão dos tipos decimais, por consequência utilizam menos bytes (de 4 a 8 bytes), e podem armazenar números maiores que os decimais e inteiros, como dízimas periódicas e o valor de π, mas devido a sua falta de precisão, não são adequados para dados monetários.</p>
<h2>Monetários</h2>
<p>O quarto tipo numérico, existe especificamente para armazenar dados monetários utilizando menos bytes do que os tipos numéricos, conforme abaixo:</p>
<p><strong>Money</strong>, para armazenar -922,337,203,685,477.5808 a 922,337,203,685,477.5807 em 8 bytes<br />
<strong>SmallMoney</strong>, para armazenar – 214,748.3648 a 214,748.3647 em 4 bytes</p>
<h2>Booleano</h2>
<p>Um “quinto tipo numérico”, existe especificamente para armazenar dados do tipo 1:verdadeiro/0:falso denominado “<strong>bit</strong>” , utilizando 1 byte para cada 8 colunas deste tipo, ou seja, 1 coluna bit ocupa 1 byte na tabela, assim como 8 colunas bit ocupam também ocupam 1 byte, e 9 a 16 colunas ocupam 2 bytes, assim por diante.</p>