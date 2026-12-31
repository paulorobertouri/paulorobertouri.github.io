> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Boa noite pessoas!</p>
<p>Como prometi na semana passada, hoje estarei demonstrando algumas formas de formatar valores numéricos e aplicar máscaras para dados como CNPJ e CPF. Antes de tudo, quero que vocês levem em consideração algumas recomendações importantes (do Gustavo Maia Aguiar):</p>
<p><em>“Não acho muito prudente que isso seja feito no banco de dados. Normalmente a aplicação possui diversas funções de formatação muito mais poderosas do que qualquer SGBD será. Isso é natural, pois, o SGBD tem como premissas básicas gravar e recuperar dados. A formatação fica por conta da apresentação e não por conta do banco.</em></p>
<p><em>Vejamos a simples conversão de um INT (4 bytes) para um número com 5 casas decimais. Um número como 1000 (INT – 4bytes) passará para um CHAR de 10 posições 1000.00000. Isso significa mais ciclos de CPU para fazer a conversão, mais memória para armazenar e mais rede para trafegar (6 bytes a mais).</em></p>
<p><em>Parece bobo e inocente, mas multiplique a utilização da formatação no banco de dados para todas as consultas e sistemas e aí sim as coisas começam a ficar mais perceptíveis.</em></p>
<p><em>Por essas e outras, se possível eu colocaria a formatação na aplicação e não no banco de dados.”</em></p>
<p><em><strong>(Gustavo Maia Aguiar, </strong></em><em><strong><a href="http://social.msdn.microsoft.com/Forums/pt-BR/520/thread/243f12e7-75c8-483e-b3b3-afe898d32ef0" target="_blank" rel="noopener noreferrer">http://social.msdn.microsoft.com/Forums/pt-BR/520/thread/243f12e7-75c8-483e-b3b3-afe898d32ef0</a></strong></em><em><strong>)</strong></em></p>
<p>Infelizmente não é recomendado criar rotinas de conversão e máscaras no banco de dado quando há a possibilidade de realizá-las na aplicação, mas sabemos que nem sempre podemos seguir estas recomendações, principalmente quando o banco de dados não possui entre a aplicação uma camada (WebService ou DLL) para aplicar questões de máscara, validações, conversões de dados e regras de negócio, tornando necessário centralizar estas rotinas dentro do banco de dados.</p>
<p>Feitas as recomendações, uma forma para aplicar um número específico de casas decimais para valores numéricos é a conversão para DECIMAL, definindo a escala e a precisão utilizada, exemplo:</p>
<div><code>-- Duas casas após a vírgula<br />
SELECT CAST(89 AS DECIMAL(4, 2))<br />
-- Três casas após a vírgula<br />
SELECT CAST(89 AS DECIMAL(5, 3))</code></div>
<div><code>-- Duas casas após a vírgula, já no formato de texto<br />
SELECT CAST(CAST(89 AS DECIMAL(4, 2)) AS CHAR)<br />
-- Três casas após a vírgula, já no formato de texto<br />
SELECT CAST(CAST(89 AS DECIMAL(5, 3)) AS CHAR)</code></div>
<p>Não se esqueça de definir a escala e a precisão do tipo decimal utilizado de acordo com o valor esperado, mesmo que um tipo “DECIMAL(9,2)” já dê conta de boa parte das situações, mais detalhes: <a href="http://msdn.microsoft.com/en-us/library/ms187746.aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/en-us/library/ms187746.aspx</a></p>
<p>Antes de tratar sobre como formatar CPF e CNPJ, vamos falar um pouco sobre a modelagem. Uma boa recomendação é o uso informações de CNPJ e CPF em formato numérico no banco de dados e sem máscara e se possível em um tipo de dado numérico, para evita utilizar memória desnecessária no armazenamento, no processamento e na comunicação com a aplicação. Para seguir esta recomendação, já vi sistemas utilizarem de tipos decimais (com precisão e escala para definir o tamanho do campo) e flutuantes (float, real), mas para estes tipos têm respectivamente as seguintes desvantagens utilizam espaço desnecessário e não permitem consistência adequada deste tipo de informação, desta forma para campos de CPF e CNPJ recomendo o uso de inteiros (bigint), assim como para outros códigos numéricos, mas sempre verifique o range dos tipos que você irá utilizar (<a href="http://msdn.microsoft.com/pt-br/library/ms187745.aspx" target="_blank" rel="noopener noreferrer">http://msdn.microsoft.com/pt-br/library/ms187745.aspx</a>).</p>
<p><em>Para armazenar CPF e CNPJ em um único campo, dois tipos de modelagem eu já tive a oportunidade de ver ser utilizada, a primeira com um campo adicional (boleando, bit) para identificar pessoa jurídica/física, que também era utilizado para questões de validar os campos de RG ou IE/IM. Em outra situação observei o uso de CPF com range negativo e CNPJ com range positivo.</em></p>
<p><em>Mas independente da modelagem que você utilize, sempre deixe estas definições bem claras aos outros profissionais envolvidos.</em></p>
<p>Quando utilizamos tipos inteiros para CPF e CNPJ, teremos o problema dos dados que começam com 0 (ex.: 000.094.093-84, que será salvo como 9409384), o que não permite utilizar uma formatação mais simples como:</p>
<div><code><span>DECLARE @CPF CHAR(11)<br />
SET @CPF = 9409384<br />
SELECT SUBSTRING(@CPF,1,3) + '.' + SUBSTRING(@CPF,4,3) + '.' + SUBSTRING(@CPF,7,3) + '-' + SUBSTRING(@CPF,10,2) -- #ERRO</span></code></div>
<p>A melhor forma seria enviar para a camada de aplicação tratar este valor, mas como algumas vezes não é possível, uma rotina que já supri esta necessidade é:</p>
<div><code>-- Para formatar CPF:<br />
DECLARE @CPF VARCHAR(11)<br />
SET @CPF = 9409384<br />
SET @CPF = REPLICATE(0, 11 - LEN(@CPF)) + @CPF<br />
SELECT SUBSTRING(@CPF,1,3) + '.'<br />
+ SUBSTRING(@CPF,4,3) + '.'<br />
+ SUBSTRING(@CPF,7,3) + '-'<br />
+ SUBSTRING(@CPF,10,2)</code></div>
<div><code>-- Para formatar CNPJ:<br />
DECLARE @CNPJ VARCHAR(14)<br />
SET @CNPJ = 9409310084<br />
SET @CNPJ = REPLICATE(0, 14 - LEN(@CNPJ)) + @CNPJ<br />
SELECT SUBSTRING(@CNPJ,1,2) + '.'<br />
+ SUBSTRING(@CNPJ,3,3) + '.'<br />
+ SUBSTRING(@CNPJ,6,3) + '/'<br />
+ SUBSTRING(@CNPJ,9,4) + '-'<br />
+ SUBSTRING(@CNPJ,13,2)</code></div>
<p>Também desenvolvi uma rotina genérica que pode aplicar mascaras em valores numéricos, conforme abaixo:</p>
<div><code>DECLARE @VALOR BIGINT<br />
, @MASCARA VARCHAR(40)<br />
, @RESULTADO VARCHAR(40)<br />
, @VALOR_TMP VARCHAR(40)</code></div>
<div><code>SELECT @VALOR = 9409384,<br />
@MASCARA = '999.999.999-99',<br />
@VALOR_TMP = @VALOR</code></div>
<div><code>;WITH SPLIT_MASCARA AS<br />
(<br />
SELECT 1 AS ID, SUBSTRING(@MASCARA, 1, 1) AS LETRA<br />
UNION ALL<br />
SELECT ID + 1, SUBSTRING(@MASCARA, ID + 1, 1)<br />
FROM SPLIT_MASCARA<br />
WHERE ID &lt; LEN(@MASCARA)<br />
)</code></div>
<div><code>, SPLIT_VALOR AS<br />
</code><code>(<br />
SELECT 1 AS ID, SUBSTRING(@VALOR_TMP, 1, 1) AS LETRA<br />
UNION ALL<br />
SELECT ID + 1, SUBSTRING(@VALOR_TMP, ID + 1, 1)<br />
FROM SPLIT_VALOR<br />
WHERE ID &lt; LEN(@VALOR_TMP)<br />
)</code></div>
<div><code>, TRATAMENTO_MASCARA AS<br />
(<br />
SELECT<br />
ID,<br />
CASE WHEN LETRA = '9'<br />
THEN '0'<br />
ELSE LETRA<br />
END AS LETRA,<br />
CASE WHEN LETRA = '9'<br />
THEN ROW_NUMBER() OVER (PARTITION BY LETRA ORDER BY ID)<br />
ELSE 0<br />
END AS ID_TMP<br />
FROM SPLIT_MASCARA<br />
)</code></div>
<div><code>, TRATAMENTO_VALOR AS<br />
(<br />
SELECT<br />
(SELECT COUNT(*) FROM SPLIT_MASCARA WHERE LETRA = '9')<br />
- (SELECT COUNT(*) FROM SPLIT_VALOR)<br />
+ ID<br />
AS ID_TMP,<br />
LETRA<br />
FROM SPLIT_VALOR<br />
)</code></div>
<div><code>, RESULTADO AS<br />
(<br />
SELECT ID, ISNULL(V.LETRA, M.LETRA) AS LETRA<br />
FROM TRATAMENTO_MASCARA M<br />
LEFT JOIN TRATAMENTO_VALOR V<br />
ON V.ID_TMP = M.ID_TMP<br />
)</code></div>
<div><code>SELECT @RESULTADO = (SELECT LETRA + '' FROM RESULTADO ORDER BY ID FOR XML PATH(''))<br />
PRINT @RESULTADO</code></div>
<p><em>Na verdade esta última rotina fiz mais como um desafio para evitar falar de SQL-CLR e ‘brincar’ com CTE. Pois em C# ou VB.NET seria um “pulo” para desenvolver uma rotina para aplicar máscaras. Mas… <strong>CTE Rocks!!!</strong></em></p>
<p>Então pessoal, só para revisar:</p>
<ul>
<li>Formatações, validações e regras de negócio (se possível) somente na aplicação ou em uma camada intermediária (WebService ou DLL).</li>
<li>Somente armazene dados numéricos com máscara quando for realmente necessário.</li>
<li>Lembre de sempre validar as informações sobre a alocação de memória para os tipos de dados utilizados, evitando problemas de “overflow”.</li>
</ul>
<p>Espero que tenham gostado dos exemplos e as dicas que eu trouxe até vocês. Na próxima semana volto a tratar questões de configurações do SQL Server, então até lá!</p>
<p><strong>Artigos relacionados:</strong></p>
<p>FUNÇÕES: Validação de CNPJ e CPF:<br />
<a href="https://sqlfromhell.wordpress.com/2009/11/19/validacao-de-cnpj-e-cpf/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/11/19/validacao-de-cnpj-e-cpf/</a></p>
<p>FUNÇÕES: Somente Números (com CTE)<br />
<a href="https://sqlfromhell.wordpress.com/2009/11/18/somente-numeros-com-cte/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/11/18/somente-numeros-com-cte/</a></p>
<p>FUNÇÕES: Somente Números (com WHILE)<br />
<a href="https://sqlfromhell.wordpress.com/2009/11/17/somente-numeros-com-while/" target="_blank" rel="noopener noreferrer">https://sqlfromhell.wordpress.com/2009/11/17/somente-numeros-com-while/</a></p>