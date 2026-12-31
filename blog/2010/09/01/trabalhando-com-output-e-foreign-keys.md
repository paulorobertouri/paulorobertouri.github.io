> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Quando se utiliza a cláusula OUTPUT em tabelas físicas com foreign keys, é possível surgir problemas com as referências, mesmo que seja um INSERT em uma tabela mãe (tabela referenciada) e com OUTPUT em uma tabela filha (tabela que possui a referência), exemplo:</p>
<pre class="brush: sql; notranslate">
CREATE TABLE Categoria (
	Codigo INT IDENTITY,
	Descricao VARCHAR(90) NOT NULL,
	CONSTRAINT PK_Categoria PRIMARY KEY (Codigo)
);
GO

CREATE TABLE Produto (
	Codigo INT IDENTITY,
	Categoria INT NOT NULL,
	Descricao VARCHAR(90) NOT NULL,
	CONSTRAINT PK_Produto PRIMARY KEY (Codigo),
	CONSTRAINT FK_Produto_Categoria FOREIGN KEY (Categoria)
		REFERENCES Categoria(Codigo)
);
GO

INSERT INTO Categoria
	OUTPUT INSERTED.Codigo, 'Limão' INTO Produto
VALUES ('Frutas');
</pre>
<p><code><span>Msg 332, Level 16, State 1, Line 18 The target table 'Produto' of the OUTPUT INTO clause cannot be on either side of a (primary key, foreign key) relationship. Found reference constraint 'FK_Produto_Categoria'. </span></code></p>
<p>A melhor maneira de se tratar isso é <strong>não ter foreign keys na tabela filha e foreign keys que referenciam a tabela filha</strong>, mas também é possível desabilitar as foreign keys durante o processo, exemplo:</p>
<pre class="brush: sql; notranslate">
ALTER TABLE Produto
NOCHECK CONSTRAINT FK_Produto_Categoria;
GO

INSERT INTO Categoria
	OUTPUT INSERTED.Codigo, 'Limão' INTO Produto
VALUES ('Frutas');
GO

ALTER TABLE Produto
CHECK CONSTRAINT FK_Produto_Categoria;
</pre>
<p>O problema de desabilitar as foreign keys é possibilidade de erro após a inserção e o fato do usuário que executa esta operação ter acesso de alteração da estrutura do banco de dados (ALTER TABLE).</p>