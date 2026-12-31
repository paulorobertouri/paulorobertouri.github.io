> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Há muito tempo atrás, em uma galáxia distante, escrevi o artigo <a title="Usuários órfãos no SQL Server? Evite este problema!" href="http://www.sqlfromhell.com/usuarios-orfaos-no-sql-server-evite-este-problema/" target="_blank" rel="noopener noreferrer">Usuários órfãos no SQL Server? Evite este problema!</a>, que foi bastante visualizado na época, por apresentar uma solução simples de como evitar que os usuários ficassem órfãos, utilizando o mesmo SID dos logins em várias instâncias do SQL Server, para manter o ‘relacionamento’ entre LOGIN no servidor com o USER do banco de dados.</p>
<p>Como tinha esquecido de apresentar uma forma automática de gerar o script de CREATE LOGIN, (mesmo não recuperando a senha destes logins), segue a minha versão de como gerar este script:</p>
<pre class="brush: sql">SELECT
'CREATE LOGIN [' + [name] + '] ' +
'WITH PASSWORD = ''senha qualquer'', ' +
'SID = ' + dbo.fn_varbintohexstr([sid])
FROM sys.server_principals
WHERE [type] = 'S'
-- Alguns filtros úteis
AND [name] NOT IN ('sa')
AND [name] NOT LIKE '#%'
AND [name] NOT LIKE '%\%'
ORDER BY [name]
</pre>
<p>Se tiver alguma ideia de como melhorar este script ou versões alternativas (ex.: PowerShell, SMO), fique à vontade para comentar!</p>
<p>Referências:<br />
<a title="Convert binary value to string value " href="http://weblogs.sqlteam.com/peterl/archive/2010/01/27/Convert-binary-value-to-string-value.aspx" target="_blank" rel="noopener noreferrer">Convert binary value to string value</a></p>