> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>No artigo da semana passada vimos <a title="Criando e manipulando Tabelas e Colunas no SQL Server com .NET" href="https://sqlfromhell.wordpress.com/2012/02/07/criando-e-manipulando-tabelas-e-colunas-no-sql-server-com-c/" target="_blank" rel="noopener noreferrer">como criar colunas e tabelas com .NET</a> e<a title="Criando e manipulando Tabelas e Colunas no SQL Server com PowerShell" href="https://sqlfromhell.wordpress.com/2012/02/07/criando-e-manipulando-tabelas-e-colunas-no-sql-server-com-powershell/" target="_blank" rel="noopener noreferrer"> com PowerShell</a>, nesta semana veremos como é possível também criar Constraints (Foreign Key, Default, Unique Key, Primary Key) e Índices com SMO.</p>
<p>Inicialmente, criaremos duas tabelas bem simples:</p>
<pre class="brush: csharp; notranslate">const string serverName = @".\SQLEXPRESS";

var server = new Server(serverName);

var database = new Database(server, "Estoque");
database.Create();

// CREATE DATABASE [Estoque] ...
var table = new Table(database, "Produto", "dbo");
table.Columns.Add(new Column(table, "Id", DataType.Int) { Nullable = false, Identity = true });
table.Columns.Add(new Column(table, "Nome", DataType.VarChar(250)) { Nullable = false });
table.Columns.Add(new Column(table, "Quantidade", DataType.Int) { Nullable = false });
table.Columns.Add(new Column(table, "Valor", DataType.Money) { Nullable = false });
table.Columns.Add(new Column(table, "Peso", DataType.Decimal(2, 5)) { Nullable = false });
table.Columns.Add(new Column(table, "CategoriaId", DataType.Int) { Nullable = false });
table.Columns.Add(new Column(table, "DataCadastro", DataType.DateTime) { Nullable = false });
table.Create();

// CREATE TABLE [dbo].[Categoria] ...
var table2 = new Table(database, "Categoria", "dbo");
table2.Columns.Add(new Column(table2, "Id", DataType.Int) { Nullable = false, Identity = true });
table2.Columns.Add(new Column(table2, "Nome", DataType.VarChar(250)) { Nullable = false });
table2.Create();</pre>
<p>E em seguida, criamos as Primary Keys destas tabelas, por meio de um objeto Index, especificado como DriPrimaryKey:</p>
<pre class="brush: csharp; notranslate">// ALTER TABLE [dbo].[Produto]
//   ADD CONSTRAINT [PK_Produto] PRIMARY KEY ([Id])
var pk = new Index(table, "PK_Produto") { IndexKeyType = IndexKeyType.DriPrimaryKey };
pk.IndexedColumns.Add(new IndexedColumn(pk, "Id"));
pk.Create();

// ALTER TABLE [dbo].[Categoria]
//   ADD CONSTRAINT [PK_Categoriao] PRIMARY KEY (Id)
var pk2 = new Index(table2, "PK_Categoria") { IndexKeyType = IndexKeyType.DriPrimaryKey };
pk2.IndexedColumns.Add(new IndexedColumn(pk2, "Id"));
pk2.Create();</pre>
<p>No caso das Unique Keys, é possível utilizar também de um objeto Index, agora como DriUniqueKey:</p>
<pre class="brush: csharp; notranslate">// ALTER TABLE [dbo].[Produto]
//   ADD CONSTRAINT [UK_Produto_Nome] UNIQUE ([Nome])
var uk = new Index(table, "UK_Produto_Nome") { IndexKeyType = IndexKeyType.DriUniqueKey };
uk.IndexedColumns.Add(new IndexedColumn(uk, "Nome"));
uk.Create();</pre>
<p>Para a criação de índices, criamos um objeto Index sem especificar a propriedade IndexKeyType, e definimos quais as colunas que o compõe, assim como as colunas inclusas (IsIncluded):</p>
<pre class="brush: csharp; notranslate">// CREATE INDEX [IX_Produto_NmQtVl]
//   ON [dbo].[Produto] ([Nome], [Quantidade], [Valor])
//   INCLUDE ([Peso])
var ix = new Index(table, "IX_Produto_NmQtV");
ix.IndexedColumns.Add(new IndexedColumn(ix, "Nome"));
ix.IndexedColumns.Add(new IndexedColumn(ix, "Quantidade"));
ix.IndexedColumns.Add(new IndexedColumn(ix, "Valor"));
ix.IndexedColumns.Add(new IndexedColumn(ix, "Peso") { IsIncluded = true });
ix.Create();</pre>
<p>As Default Contraints são um pouco mais chatas de serem criadas, pois requerem a utilização de uma coluna (objeto Column) e a utilização do método AddDefaultConstraint para serem adicionadas:</p>
<pre class="brush: csharp; notranslate">// ALTER TABLE [dbo].[Produto]
//   ADD CONSTRAINT [DF_Produto_DataCadastro] DEFAULT (GETDATE()) FOR [DataCadastro]
var col = table.Columns["DataCadastro"];
var def = col.AddDefaultConstraint("DF_Produto_DataCadastro");
def.Text = "(GETDATE())";
def.Create();</pre>
<p>As Foreign Keys, somente requerem a especificação da tabela a ser referenciada e das colunas que a referenciam.</p>
<pre class="brush: csharp; notranslate">// ALTER TABLE [dbo].[Produto]
//   ADD CONSTRAINT [PK_Categoriao] FOREIGN KEY ([CategoriaId])
//   REFERENCE [dbo].[Categoria] ([Id])
var fk = new ForeignKey(table, "FK_Produto_Categoria")
                {
                    ReferencedTableSchema = table2.Schema,
                    ReferencedTable = table2.Name
                };
fk.Columns.Add(new ForeignKeyColumn(fk, "CategoriaId", "Id"));
fk.Create();</pre>
<p>Desta forma temos o código complemento desta demonstração:</p>
<pre class="brush: csharp; notranslate">using Microsoft.SqlServer.Management.Smo;

namespace DemoSmo
{
    static class DemoCreate2
    {
        static void Run()
        {
            const string serverName = @".\SQLEXPRESS";

            var server = new Server(serverName);

            var database = new Database(server, "Estoque");
            database.Create();

            // CREATE DATABASE [Estoque] ...
            var table = new Table(database, "Produto", "dbo");
            table.Columns.Add(new Column(table, "Id", DataType.Int) { Nullable = false, Identity = true });
            table.Columns.Add(new Column(table, "Nome", DataType.VarChar(250)) { Nullable = false });
            table.Columns.Add(new Column(table, "Quantidade", DataType.Int) { Nullable = false });
            table.Columns.Add(new Column(table, "Valor", DataType.Money) { Nullable = false });
            table.Columns.Add(new Column(table, "Peso", DataType.Decimal(2, 5)) { Nullable = false });
            table.Columns.Add(new Column(table, "CategoriaId", DataType.Int) { Nullable = false });
            table.Columns.Add(new Column(table, "DataCadastro", DataType.DateTime) { Nullable = false });
            table.Create();

            // CREATE TABLE [dbo].[Categoria] ...
            var table2 = new Table(database, "Categoria", "dbo");
            table2.Columns.Add(new Column(table2, "Id", DataType.Int) { Nullable = false, Identity = true });
            table2.Columns.Add(new Column(table2, "Nome", DataType.VarChar(250)) { Nullable = false });
            table2.Create();

            // ALTER TABLE [dbo].[Produto]
            //   ADD CONSTRAINT [PK_Produto] PRIMARY KEY ([Id])
            var pk = new Index(table, "PK_Produto") { IndexKeyType = IndexKeyType.DriPrimaryKey };
            pk.IndexedColumns.Add(new IndexedColumn(pk, "Id"));
            pk.Create();

            // ALTER TABLE [dbo].[Categoria]
            //   ADD CONSTRAINT [PK_Categoriao] PRIMARY KEY (Id)
            var pk2 = new Index(table2, "PK_Categoria") { IndexKeyType = IndexKeyType.DriPrimaryKey };
            pk2.IndexedColumns.Add(new IndexedColumn(pk2, "Id"));
            pk2.Create();

            // ALTER TABLE [dbo].[Produto]
            //   ADD CONSTRAINT [UK_Produto_Nome] UNIQUE ([Nome])
            var uk = new Index(table, "UK_Produto_Nome") { IndexKeyType = IndexKeyType.DriUniqueKey };
            uk.IndexedColumns.Add(new IndexedColumn(uk, "Nome"));
            uk.Create();

            // CREATE INDEX [IX_Produto_NmQtVl]
            //   ON [dbo].[Produto] ([Nome], [Quantidade], [Valor])
            //   INCLUDE ([Peso])
            var ix = new Index(table, "IX_Produto_NmQtV");
            ix.IndexedColumns.Add(new IndexedColumn(ix, "Nome"));
            ix.IndexedColumns.Add(new IndexedColumn(ix, "Quantidade"));
            ix.IndexedColumns.Add(new IndexedColumn(ix, "Valor"));
            ix.IndexedColumns.Add(new IndexedColumn(ix, "Peso") { IsIncluded = true });
            ix.Create();

            // ALTER TABLE [dbo].[Produto]
            //   ADD CONSTRAINT [DF_Produto_DataCadastro] DEFAULT (GETDATE()) FOR [DataCadastro]
            var col = table.Columns["DataCadastro"];
            var def = col.AddDefaultConstraint("DF_Produto_DataCadastro");
            def.Text = "(GETDATE())";
            def.Create();

            // ALTER TABLE [dbo].[Produto]
            //   ADD CONSTRAINT [PK_Categoriao] FOREIGN KEY ([CategoriaId])
            //   REFERENCE [dbo].[Categoria] ([Id])
            var fk = new ForeignKey(table, "FK_Produto_Categoria")
                         {
                             ReferencedTableSchema = table2.Schema,
                             ReferencedTable = table2.Name
                         };
            fk.Columns.Add(new ForeignKeyColumn(fk, "CategoriaId", "Id"));
            fk.Create();

            // DROP TABLE [dbo].[Produto]
            table.Drop();

            // DROP TABLE [dbo].[Categoria]
            table2.Drop();

            // DROP DATABASE [dbo].[Estoque]
            database.Drop();
        }
    }
}
</pre>