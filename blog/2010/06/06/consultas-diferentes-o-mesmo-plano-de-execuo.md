> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>E ai pessoas!</p>
<p>Neste final de semana depois de ler alguns artigos perdidos pela internet, como o sobre “<a href="http://blog.sqlauthority.com/2010/06/05/sql-server-convert-in-to-exists-performance-talk/" target="_blank" rel="noopener noreferrer">SQL SERVER – Convert IN to EXISTS – Performance Talk</a>” e “<a href="http://blog.sqlauthority.com/2010/06/06/sql-server-subquery-or-join-various-options-sql-server-engine-knows-the-best/" target="_blank" rel="noopener noreferrer">SQL SERVER – Subquery or Join – Various Options – SQL Server Engine knows the Best</a>” do <strong>Pinal Dave</strong>, fiquei com vontade de criar um plano de execução diferente entre IN e EXISTS, mas realmente é impossível (pelos meios normais)…</p>
<p><em><strong>Com sono, até vi um plano de execução diferente entre os dois, mas era o frio e o sono me fazendo escrever consultas erradas… #FAIL</strong></em></p>
<p>Para demonstrar isso segue alguns exemplos de consultas diferentes que retornam o mesmo resultado e possuem o mesmo plano de execução (que surgiram no blog do <strong>Pinal Dave</strong> e algumas adaptações):</p>
<div><code><span>-- use of = any</span><br />
SELECT *<br />
FROM HumanResources.Employee E<br />
WHERE E.EmployeeID = ANY (SELECT EA.EmployeeID<br />
FROM HumanResources.EmployeeAddress EA)<br />
GO<br />
<span>-- use of = some</span><br />
SELECT *<br />
FROM HumanResources.Employee E<br />
WHERE E.EmployeeID = SOME (SELECT EA.EmployeeID<br />
FROM HumanResources.EmployeeAddress EA)<br />
GO<br />
<span>-- use of in </span><br />
SELECT *<br />
FROM HumanResources.Employee E<br />
WHERE E.EmployeeID IN (SELECT EA.EmployeeID<br />
FROM HumanResources.EmployeeAddress EA)<br />
GO<br />
<span>-- use of exists </span><br />
SELECT *<br />
FROM HumanResources.Employee E<br />
WHERE EXISTS (SELECT *<br />
FROM HumanResources.EmployeeAddress EA<br />
WHERE EA.EmployeeID = E.EmployeeID)<br />
GO<br />
<span>-- use of cross apply</span><br />
SELECT *<br />
FROM HumanResources.Employee E<br />
CROSS APPLY (SELECT *<br />
FROM HumanResources.EmployeeAddress EA<br />
WHERE EA.EmployeeID = E.EmployeeID) EA<br />
GO<br />
<span>-- use of join </span><br />
SELECT *<br />
FROM HumanResources.Employee E<br />
INNER JOIN HumanResources.EmployeeAddress EA<br />
ON E.EmployeeID = EA.EmployeeID<br />
GO<br />
<span>-- use of join with subquery </span><br />
SELECT *<br />
FROM HumanResources.Employee E<br />
INNER JOIN (SELECT *<br />
FROM HumanResources.EmployeeAddress EA) EA<br />
ON EA.EmployeeID = E.EmployeeID<br />
GO</code></div>
<p>E o plano de execução:</p>
<p><a href="/blog/archive-media/01f8fbd103a5d22d874d.jpg" target="_blank" rel="noopener noreferrer"><img loading="lazy" data-attachment-id="1943" data-permalink="https://sqlfromhell.wordpress.com/2010/06/06/consultas-diferentes-o-mesmo-plano-de-execuo/sqlplan_06062010/" data-orig-file="/blog/archive-media/01f8fbd103a5d22d874d.jpg" data-orig-size="1379,1642" data-image-title="sqlplan_06062010" data-image-description data-image-caption data-large-file="/blog/archive-media/01f8fbd103a5d22d874d.jpg" title="sqlplan_06062010" src="/blog/archive-media/036bacd8115d69dcf5d1.jpg" alt="" width="251" height="300" srcset="/blog/archive-media/01f8fbd103a5d22d874d.jpg 251w, /blog/archive-media/01f8fbd103a5d22d874d.jpg 502w, /blog/archive-media/01f8fbd103a5d22d874d.jpg 126w" sizes="auto, (max-width: 251px) 100vw, 251px" /></a></p>
<p>Lembrando que há uma pequena diferença entre os quatro primeiros planos de execução e os três últimos, visto que o algoritmo de MERGE JOIN executado pelo primeiro grupo é um “LEFT SEMI JOIN” e o do segundo grupo é um “INNER JOIN”, assim o segundo grupo somente é valido para relacionamentos 1:0..1 (a não ser que você deseje que apareça dados da tabela “filha” no resultado, podendo fazer os dados da tabela “mãe” se repetirem para cada resultado encontrado na “filha”) e o primeiro grupo é valido tanto para relacionamentos 1:0..1 e 1:0..N.</p>
<p>As diferenças aparecem quando mudamos um pouco as consultas:</p>
<div><code><span>-- segundo grupo (INNER JOIN)</span><br />
SELECT COUNT(*)<br />
FROM HumanResources.Employee E<br />
INNER JOIN HumanResources.EmployeeAddress EA<br />
ON E.EmployeeID = EA.EmployeeID<br />
GO<br />
<span>-- primero grupo (LEFT SEMI JOIN)</span><br />
SELECT COUNT(*)<br />
FROM HumanResources.Employee E<br />
WHERE E.EmployeeID IN (SELECT EA.EmployeeID<br />
FROM HumanResources.EmployeeAddress EA)<br />
GO</code></div>
<p>E o plano de execução fica bem diferente, visto o INNER JOIN será semelhante a um COUNT(*) direto na tabela “filha” por causa de influência da foreign key:</p>
<p><a href="/blog/archive-media/1590f7e5b17b3a9201d0.jpg" target="_blank" rel="noopener noreferrer"><img loading="lazy" data-attachment-id="1947" data-permalink="https://sqlfromhell.wordpress.com/2010/06/06/consultas-diferentes-o-mesmo-plano-de-execuo/sqlplan_06062010_2/" data-orig-file="/blog/archive-media/1590f7e5b17b3a9201d0.jpg" data-orig-size="899,360" data-image-title="sqlplan_06062010_2" data-image-description data-image-caption data-large-file="/blog/archive-media/1590f7e5b17b3a9201d0.jpg" title="sqlplan_06062010_2" src="/blog/archive-media/3531638f27a26c3e25aa.jpg" alt="" width="300" height="120" srcset="/blog/archive-media/1590f7e5b17b3a9201d0.jpg 300w, /blog/archive-media/1590f7e5b17b3a9201d0.jpg 600w, /blog/archive-media/1590f7e5b17b3a9201d0.jpg 150w" sizes="auto, (max-width: 300px) 100vw, 300px" /></a></p>
<p>Ou quando utilizamos NOT EXISTS/IN ou LEFT JOIN, podendo criar um plano de execução um pouco diferente, mas com o mesmo custo de execução:</p>
<div><code><span>-- segundo grupo (LEFT OUTER JOIN + FILTER)</span><br />
SELECT *<br />
FROM HumanResources.Employee E<br />
LEFT JOIN HumanResources.EmployeeAddress EA<br />
ON E.EmployeeID = EA.EmployeeID<br />
WHERE EA.EmployeeID IS NULL<br />
GO<br />
<span>-- primero grupo (LEFT ANTI SEMI JOIN)</span><br />
SELECT *<br />
FROM HumanResources.Employee E<br />
WHERE E.EmployeeID NOT IN (SELECT EA.EmployeeID<br />
FROM HumanResources.EmployeeAddress EA)<br />
GO</code></div>
<p><a href="/blog/archive-media/5c81f2bd24d70104993b.jpg" target="_blank" rel="noopener noreferrer"><img loading="lazy" data-attachment-id="1949" data-permalink="https://sqlfromhell.wordpress.com/2010/06/06/consultas-diferentes-o-mesmo-plano-de-execuo/sqlplan_06062010_3/" data-orig-file="/blog/archive-media/5c81f2bd24d70104993b.jpg" data-orig-size="897,420" data-image-title="sqlplan_06062010_3" data-image-description data-image-caption data-large-file="/blog/archive-media/5c81f2bd24d70104993b.jpg" title="sqlplan_06062010_3" src="/blog/archive-media/d0029d4ce80d76864b04.jpg" alt="" width="300" height="140" srcset="/blog/archive-media/5c81f2bd24d70104993b.jpg 300w, /blog/archive-media/5c81f2bd24d70104993b.jpg 600w, /blog/archive-media/5c81f2bd24d70104993b.jpg 150w" sizes="auto, (max-width: 300px) 100vw, 300px" /></a></p>
<p>Espero que tenham gostado, por enquanto eu fico por aqui (neste frio de 3ºC de Curitiba-PR), até mais!!!</p>