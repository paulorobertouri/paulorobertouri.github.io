> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Nesta segunda aula veremos como trabalhar com tipos de dados para armazenar Texto e <a title="Introdução ao SQL Server – Aula 2.2" href="https://sqlfromhell.wordpress.com/2013/02/14/introducao-ao-sql-server-aula-2-2/">Data</a>.</p>
<h2>Texto</h2>
<p>Armazenar texto no banco de dados pode não ser uma tarefa fácil se não se sabe o tamanho dos textos que deseja armazenar e se não se sabe se o texto terá tamanho variável ou não.</p>
<p>O tipo de dados <strong>CHAR</strong>, permite armazenar textos com tamanho fixo, exemplo siglas como as de UF (AC, PR, SP, RJ…) e IATA (CWB, GRU, GIG…), de forma a utilizar 1 byte por caractere, podendo ter tamanho fixo para até 8000 caracteres.</p>
<p>Sintaxe: <em>CHAR(n. de caracteres)</em></p>
<p>O tipo de dados <strong>VARCHAR</strong>, permite armazenar textos com tamanho variável, exemplo nomes e logradouros, de forma a utilizar 1 byte por caractere e 2 bytes para identificar o “final” do texto, podendo armazenar textos com mais de 8000 caracteres.</p>
<p>Sintaxe: <em>VARCHAR(n. de caracteres), acima de 8000: VARCHAR(MAX)</em></p>
<p>Também há tipos de dados específicos para armazenar caracteres de outros idiomas, como árabe, hebraico, chinês e coreano, tendo um prefixo N, como <strong>NCHAR</strong> e <strong>NVARCHAR</strong>, utilizando 2 bytes para cada caractere, tendo assim tamanho fixo limitado à 4000 caracteres.</p>
<p>Sintaxe:<em> NCHAR(n. de caracteres)</em></p>
<p>Sintaxe: <em>NVARCHAR(n. de caracteres), acima de 4000: NVARCHAR(MAX)</em></p>