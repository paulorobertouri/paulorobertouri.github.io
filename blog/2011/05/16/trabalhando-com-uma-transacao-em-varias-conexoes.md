> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Pode se tratar de uma feature deprecated (não existirá em edições futuras SQL Server), mas é bem útil quando você necessita em várias conexões (ou seções) compartilhar objetos/registros que estão com lock exclusivo por uma transação, ou iniciar uma transação em uma aplicação e concluir em outra aplicação.</p>
<p>A primeira procedure para esta solução é a sp_getbindtoken, que permite recuperar o token da sessão.</p>
<p>A segunda procedure é a sp_bindsession, permite em outra conexão utilizar o token recuperado da transação, para juntar as duas seções.</p>
<p>Para um exemplo simples, temos a seção 53, iniciando uma transação. Nesta transação, criamos uma tabela com dois registros, por fim, recuperamos o Token da sessão:</p>
<pre class="brush: sql; notranslate">
DECLARE @bind_token varchar(255)

BEGIN TRAN

CREATE TABLE T (
	ID INT
)

INSERT INTO T
VALUES (1),(2),(3)

EXEC sp_getbindtoken @bind_token OUTPUT

SELECT @bind_token
</pre>
<p><img src="/blog/archive-media/cf6d1a63de06828df815.png" alt="" /></p>
<p>Numa nova seção (56), juntamos esta à seção 53 por meio do Token, para acessarmos a tabela criada na transação. E por fim damos ROLLBACK na transação iniciada na seção 53, por meio desta nova seção.</p>
<pre class="brush: sql; notranslate">
EXEC sp_bindsession 'c86&gt;CI;@aAK;SNG1-3^@Y]5---/gG---'
GO

SELECT * FROM T

ROLLBACK
</pre>
<p><img src="/blog/archive-media/5dc86de09a90a7dd1cd5.png" alt="" /></p>
<p>Mas é com pesar que perderemos esta feature nas futuras edições do SQL Server.</p>
<p>Agradecimentos ao Darlan O. da Luz pelo desafio.</p>