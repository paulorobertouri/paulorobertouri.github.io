> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Esta cláusula permite recuperar valores de DML (INSERT, UPDATE, DELETE), e inseri-los em tabelas físicas ou temporárias, bem úteis para identificar registros criados/alterados/excluídos durante uma transação.</p>
<p>Exemplo INSERT:</p>
<pre class="brush: sql; notranslate">IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Categoria')
	DROP TABLE Categoria

CREATE TABLE Categoria (
	Codigo INT,
	Descricao VARCHAR(90) NOT NULL,
	CONSTRAINT PK_Categoria PRIMARY KEY (Codigo)
);

DECLARE @Categoria TABLE (
	Codigo INT,
	Descricao VARCHAR(90) NOT NULL
)

INSERT INTO Categoria
	OUTPUT inserted.Codigo, inserted.Descricao
	INTO @Categoria
VALUES
	(1, 'Melancia'),
	(2, 'Melão')

SELECT * FROM Categoria

SELECT * FROM @Categoria</pre>
<p><img loading="lazy" title="OUTPUT INSERT" src="/blog/archive-media/ffcbe4640c2eb43b50d0.gif" alt="OUTPUT INSERT" width="151" height="101" /></p>
<p>Exemplo DELETE:</p>
<pre class="brush: sql; notranslate">
DECLARE @Excluido TABLE (
	Codigo INT,
	Descricao VARCHAR(90) NOT NULL
)

DELETE FROM Categoria
	OUTPUT deleted.Codigo, deleted.Descricao
	INTO @Excluido
WHERE Codigo = 1

SELECT * FROM @Excluido

SELECT * FROM Categoria</pre>
<p><img loading="lazy" title="OUTPUT DELETE" src="/blog/archive-media/472d783bec7c5a20ed7e.jpg" alt="OUTPUT DELETE" width="151" height="70" /></p>
<p>Exemplo UPDATE:</p>
<pre class="brush: sql; notranslate">
DECLARE @Alterado TABLE (
	Codigo INT,
	Descricao VARCHAR(90) NOT NULL,
	CodigoAlterado INT,
	DescricaoAlterado VARCHAR(90) NOT NULL
)

UPDATE Categoria
SET Codigo = 1, Descricao = 'Laranja'
	OUTPUT deleted.Codigo, deleted.Descricao, inserted.Codigo, inserted.Descricao
	INTO @Alterado
WHERE Codigo = 2

SELECT * FROM @Alterado

SELECT * FROM Categoria 
</pre>
<p><img loading="lazy" title="OUTPUT UPDATE" src="/blog/archive-media/7e2e161c7056553b9134.jpg" alt="OUTPUT UPDATE" width="265" height="74" /></p>
<p>Outra utilidade do OUTPUT é recuperar valores de IDENTITY, NEWID, NEWSEQUENTIALID, ao invés de utilizar @@IDENTITY e SCOPE_IDENTITY() que somente retornam valores do último registro gerado.</p>
<pre class="brush: sql; notranslate">
IF EXISTS (SELECT * FROM sys.tables WHERE name = 'Categoria')
	DROP TABLE Categoria

CREATE TABLE Categoria (
	Codigo INT IDENTITY,
	CodigoGuid UNIQUEIDENTIFIER DEFAULT NEWID(),
	CodigoHash UNIQUEIDENTIFIER DEFAULT NEWSEQUENTIALID(),
	Descricao VARCHAR(90) NOT NULL,
	CONSTRAINT PK_Categoria PRIMARY KEY (Codigo)
);

DECLARE @Categoria TABLE (
	Codigo INT,
	CodigoGuid UNIQUEIDENTIFIER,
	CodigoHash UNIQUEIDENTIFIER,
	Descricao VARCHAR(90) NOT NULL
)

INSERT INTO Categoria (Descricao)
	OUTPUT inserted.Codigo, inserted.CodigoGuid, inserted.CodigoHash, inserted.Descricao
	INTO @Categoria
VALUES
	('Melancia'),
	('Melão'),
	('Laranja')

SELECT * FROM @Categoria
</pre>
<p><img loading="lazy" title="OUTPUT IDENTITY" src="/blog/archive-media/85372ce45f11f73a1f21.jpg" alt="OUTPUT IDENTITY" width="454" height="62" /></p>