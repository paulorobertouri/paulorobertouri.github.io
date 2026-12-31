> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p><strong>Se você tem menos de 18 anos, ou sofre de problemas cardíacos, ou não tem certeza sobre suas convicções religiosas, ou não manja de UPDATE, então NÃO PROSSIGA.</strong></p>
<p><a title="Paulo Roberto Pereira Junior" href="https://sqlfromhell.wordpress.com/who/" target="_blank" rel="noopener noreferrer">Eu</a> e o <a title="Márcio Luiz Rossato Gomes" href="http://br.linkedin.com/in/marciogomes1980/" target="_blank" rel="noopener noreferrer">Márcio Gomes</a>, em uma discussão sobre SQL (o que nunca dá bons resultados), nos deparamos com o bendito do ‘WHERE 1=1’, que em um momento de insanidade transformamos em ‘WHERE SQRT(SQUARE(1 + 1)) * 3 = 6’. Para testar o fruto desta capacidade criativa, optamos por comparar planos de execução, de uma query sem WHERE, outra com o ‘WHERE 1=1’ e outra com ‘WHERE SQRT(SQUARE(1 + 1)) * 3 = 6’.</p>
<p>Veja como ‘WHERE SQRT(SQUARE(1 + 1)) * 3 = 6’ tem menor custo que as outras consultas: #sqn</p>
<p><img alt="" src="/blog/archive-media/049b1f89093ca75bec81.png" /></p>
<p><strong>Enganamos o plano de execução do SQL? Onde está seu deus agora?</strong></p>
<p>Para quem duvida, segue o script:</p>
<pre class="brush: sql; notranslate">CREATE TABLE T (ID INT NOT NULL, TXT CHAR(32) NOT NULL)

;WITH CTE (ID) AS (
SELECT 1
UNION ALL
SELECT ID + 1 FROM CTE WHERE ID &lt; 100000
)

INSERT INTO T
SELECT ID, REPLICATE('0', 32) FROM CTE
OPTION (MAXRECURSION 0)

UPDATE T SET ID = 1
UPDATE T SET ID = 1 WHERE 1 = 1
UPDATE T SET ID = 1 WHERE SQRT(SQUARE(1 + 1)) * 3 = 6</pre>