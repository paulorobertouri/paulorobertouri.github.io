> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p><a href="http://twitter.com/VitorBitner" target="_blank" rel="noopener noreferrer"></a>E ai pessoas!</p>
<p>Estes dias, meu amigo Vitor Augusto (@VitorBitner) que realizou a pouco tempo o teste do POSCOMP, me encaminhou uma das questões que caíram no teste relacionadas á linguagem SQL, bem divertida por sinal.</p>
<p>Abaixo a questão:</p>
<p>51. Considere a relação a seguir, definida na linguagem SQL padrão.</p>
<p>CREATE TABLE EMPREGADO (<br />
CODIGO NUMBER(4) PRIMARY KEY,<br />
NOME VARCHAR2(10),<br />
SALARIO NUMBER(7,2)<br />
)</p>
<p>Considere também as consultas (C1, C2, C3 e C4) a seguir, expressas na linguagem SQL.</p>
<p>C1:</p>
<p>select NOME from EMPREGADO<br />
where CODIGO in (<br />
(select CODIGO from EMPREGADO)<br />
minus<br />
(select E1.CODIGO from EMPREGADO E1, EMPREGADO E2<br />
where E1.SALARIO &lt; E2.SALARIO)<br />
)</p>
<p>Obs: o operador minus realiza a operação de subtração entre relações.</p>
<p>C2:</p>
<p>select NOME from EMPREGADO<br />
where SALARIO = (select max(SALARIO) from EMPREGADO)</p>
<p>C3:</p>
<p>select NOME from EMPREGADO<br />
where SALARIO &gt;= all (select SALARIO from EMPREGADO)</p>
<p>C4:</p>
<p>select NOME from EMPREGADO<br />
where CODIGO in (<br />
select E1.CODIGO<br />
from EMPREGADO E1, EMPREGADO E2<br />
where E1.SALARIO &gt; E2.SALARIO<br />
)</p>
<p>Com relação às consultas, assinale a alternativa correta.</p>
<p>a) Apenas as consultas C2 e C3 são equivalentes.<br />
b) Todas as consultas são equivalentes.<br />
c) Apenas as consultas C1 e C3 são equivalentes.<br />
d) Apenas as consultas C1 e C4 são equivalentes.<br />
e) Apenas as consultas C1, C2 e C3 são equivalentes.</p>
<p>Visto que não se trata de T-SQL, e não possuímos dados para testes, vamos adequar o código simular o cenário no SQL Server:</p>
<pre class="brush: sql; notranslate">
CREATE TABLE EMPREGADO (
	CODIGO INT,
	NOME VARCHAR(10),
	SALARIO DECIMAL(7,2),
	CONSTRAINT PK$EMPREGADO PRIMARY KEY (CODIGO)
)
GO

INSERT INTO EMPREGADO
VALUES
(1, 'José', 100.00),
(2, 'Agnaldo', 120.00),
(3, 'Mariana', 120.00),
(4, 'Luiz', 150.00),
(5, 'Flávia', 150.00),
(6, 'Otavio', 150.00),
(7, 'Lucia', 150.00)
GO

--C1

SELECT NOME FROM EMPREGADO WHERE CODIGO in (
	(SELECT CODIGO FROM EMPREGADO)
	EXCEPT
	(SELECT E1.CODIGO FROM EMPREGADO E1, EMPREGADO E2 WHERE E1.SALARIO &lt; E2.SALARIO)
)

--C2 | Resultado igual a C1

SELECT NOME FROM EMPREGADO WHERE SALARIO = (
	SELECT MAX(SALARIO) FROM EMPREGADO
)

--C3 | Resultado igual a C1, C2

SELECT NOME FROM EMPREGADO WHERE SALARIO &gt;= ALL (
	SELECT SALARIO FROM EMPREGADO
)

--C4 | Resultado diferente

SELECT NOME FROM EMPREGADO
WHERE CODIGO IN (
	SELECT E1.CODIGO
	FROM EMPREGADO E1, EMPREGADO E2
	WHERE E1.SALARIO &gt; E2.SALARIO
)
</pre>
<p>Agora que sabemos quais as respostas corretas (C1, C2, C3), vamos pensar um pouco sobre estas consultas na vida real:</p>
<p>A primeira consulta é muito complexa para obter um resultado simples, além de ser difícil ser otimizada (sim, este JOIN de uma tabela com ela mesma e o EXCEPT assustam).</p>
<p>A terceira consulta não é complexa, mas pode assustar pessoas que não conhecem SQL (ALL e subquery), por outro lado, também não oferece muitas alternativas para ser otimizada.</p>
<p>A segunda é simples e exige pouco esforço para ser otimizada (índice sobre a coluna salário e um include da coluna nome já resolve), logo poderíamos dizer que é a alternativa mais adequada para obter este tipo de resultado.</p>
<p>Fiquem a vontade de comentar ou enviar outras questões!</p>
<p><strong>Referências:</strong></p>
<p>Prova do POSCOMP 2011:<br />
<a href="http://www.cops.uel.br/concursos/112_poscomp_2011/11201.PDF" target="_blank" rel="noopener noreferrer">http://www.cops.uel.br/concursos/112_poscomp_2011/11201.PDF</a></p>