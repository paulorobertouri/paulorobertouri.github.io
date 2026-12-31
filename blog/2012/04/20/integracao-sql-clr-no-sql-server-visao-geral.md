> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p><strong>De que se trata o artigo:</strong></p>
<p>Este artigo permite o entendimento do potencial da integração da CLR com o SQL Server. Considerando o entendimento de como o SQL Server trabalha com a CLR para execução de rotinas desenvolvidas em C# e VB.NET, quando é recomendável e como utilizar desta integração para desenvolver rotinas, e por fim, como administrar o que foi desenvolvido.</p>
<p><strong>Para que serve:</strong></p>
<p>A integração CLR do SQL Server permite basicamente desenvolver funções, stored procedures, tipos e triggers com C# ou VB.NET. Sendo uma alternativa mais prática e ágil do que a linguagem T-SQL pode oferecer para o desenvolvimento. Além de contar com uma diversidade de recursos e possibilidades de novas soluções.</p>
<p><strong>Em que situação o tema útil:</strong></p>
<p>No momento em que as limitações da linguagem T-SQL se tornam um problema para o desenvolvimento de rotinas complexas, o .NET Framework vem permitir possibilidades, além uma diversidade de recursos que ampliam a capacidade de oferecer soluções.</p>
<p><strong>Introdução: </strong></p>
<p>Desde o lançamento do SQL Server 2005, se tornou possível utilizar C# ou VB.NET para criar stored procedures, functions, types e triggers. Esta possibilidade é denominada integração CLR, que consiste basicamente em utilizar bibliotecas desenvolvidas em C# ou VB.NET, para criar objetos em nível de banco de dados. Estas bibliotecas, conhecidas como assemblies, estão presentes no computador como arquivos na extensão DLL e são traduzidas em rotinas para o sistema operacional pela CLR (<em>Common Language Runtime</em>), um componente do .NET Framework.</p>
<p>Pelo fato de que estes assemblies são traduzidos, ou melhor, executados pela CLR, eles tambamém contam com todo o potencial da .NET Framework neste processo.</p>
<p>A .NET Framework é a principal plataforma de desenvolvimento da Microsoft, utilizada para criar aplicações em nível de sistema operacional, aplicações para internet, equipamentos móveis e outras soluções. O que faz do desenvolvimento de assemblies para o SQL Server somente uma das suas possibilidades desta plataforma.</p>
<p>No desenvolvimento com a .NET Framework, é possível contar com bibliotecas que permitem criar soluções que manipulam em nível de sistema operacional (manipulação de registros do sistema, diretivas de segurança, sistema de arquivos), manipular de dados em diversos formatos, trabalhar com vetores, fluxos de memória e realizar cálculos complexos, além de facilitar a interação com WebServices e protocolos em nível de rede.</p>
<p>Também é comum no desenvolvimento com a .NET Framework, a utilização de interfaces de desenvolvimento, como o Visual Studio, que facilita e agiliza todo o processo de desenvolvimento.<span><br />
</span></p>
<p>Em resumo, trabalhar com assemblies no SQL Sever não é somente de desenvolver objetos em nível de banco de dados com C# ou VB.NET ao invés de T-SQL, mas ter todo o potencial da .NET Framework para criar soluções.</p>
<p>Para permitir um bom entendimento do potencial desta feature, este artigo abordará como funciona a CLR e sua integração com o SQL Server, quando é recomendável utilizá-la, como desenvolver assemblies para o SQL Server e por último como administrar o que foi desenvolvido.</p>
<p><strong>Como funciona a integração CLR?<br />
</strong></p>
<p>No desenvolvimento de soluções com a .NET Framework, independentemente do tipo de solução, como aplicações Windows e Web, o compilador transforma o código de acordo com a linguagem utilizada (VB.NET, C#) em um assembly. Este assembly pode ser uma biblioteca (arquivo de extensão DLL) ou um arquivo executável (extensão EXE).</p>
<p>Conforme a Figura 1, o assembly é composto por duas estruturas básicas, sendo a primeira constituída de meta-dados (Metadata), que funcionam como um breve descritivo do código (namespaces, classes, métodos, propriedades, atributos e referências á outros assemblies), e a segunda camada, uma linguagem de alto-nível, denominada linguagem intermediária (IL ou MSIL), que é o código preparado para ser executado pela CLR.</p>
<p><img src="/blog/archive-media/23c16ae4fa54141c7ab2.png" alt="" /></p>
<p><em>Figura 1. Estruturas básicas que compõem um assembly.</em></p>
<p>Quando um assembly é adicionado a um banco de dados, assunto abordado nos tópicos seguintes, o SQL Server utilizará a camada de meta-dados para entender como este assembly é constituído. Neste processo de entender como o assembly é constituído, o SQL Server verificará se este assembly possui todas as dependências necessárias no banco de dados (como referências a outros assemblies) e se obedece a determinados critérios de segurança para ser executado.</p>
<p>Após o assembly ser adicionado ao banco de dados, será possível criar procedures, funções, triggers ou tipos a partir de referências a determinados métodos ou estruturas do assembly que possuam assinaturas compatíveis com o SQL Server. Estas assinaturas são definidas por atributos durante a fase de desenvolvimento (assunto a ser tratado nos próximos tópicos) e permitem definir quais os tipos de objetos que podem ser criados por meio destes métodos e estruturas.</p>
<p>Como relacionado pela Figura 2, as estruturas (structs) desenvolvidas em C# e VB.NET poderão receber assinaturas/atributos para a criação de tipos e funções de agregação, e os métodos, assinaturas/atributos para stored procedures, funções escalares ou tabulares e triggers.</p>
<p><img src="/blog/archive-media/bed9b359faa71aee419e.png" alt="" /></p>
<p><em>Figura 2. Relação entre assinaturas/atributos do Assembly com objetos do banco de dados.</em></p>
<p>A execução de assemblies pela CLR é gerenciada pela .NET Framework em aspectos de segurança, memória, processamento e erros de execução.</p>
<p>Nos aspectos de segurança, um assembly poderá ser configurado como código seguro (SAFE), seguro com acesso a recursos externos (EXTERNAL_ACCESS) ou um código inseguro (UNSAFE). E a integração CLR interpretará esta configuração da seguinte forma:</p>
<p>SAFE: Rotinas que possuem restrição de acesso a recursos externos ao SQL Server e não referenciam assemblies com configuração de segurança diferente;</p>
<p>EXTERNAL_ACCESS: Rotinas que possuem restrição a códigos não-gerenciados, como objetos COM+ e assemblies UNSAFE, mas com a possibilidade de acessar recursos externos ao SQL Server, como arquivos, Web Services e serviços de e-mail SMTP;</p>
<p>UNSAFE: Rotinas que podem utilizar todo o potencial do .NET Framework, sem restrições de manipular até mesmo recursos e configurações do próprio sistema operacional, como registros, processamento, memória, drivers e objetos COM+.</p>
<p>Em relação à memória, o CLR possui uma ferramenta chamada Garbage Collector, que libera da memória as variáveis e objetos não utilizados durante a execução. Esta ação de liberar estas variáveis da memória permite que as rotinas utilizem somente a quantidade de memória necessária para serem executadas. Em contrapartida, esta ação pode exigir um pouco mais de processamento.</p>
<p>Diferente dos assemblies de aplicações tradicionais, os assemblies da integração CLR no SQL Server são gerenciadas pelo próprio SQL Server. Desta forma, cabe ao SQL Server controlar a demanda por recursos para execução dos assemblies para não comprometer a estabilidade do serviço de banco de dados.</p>
<p>Visto que se recursos utilizados por aplicações tradicionais são gerenciados pelo próprio sistema operacional, se da mesma maneira fosse com a integração CLR, a execução dos assemblies poderia concorrer por memória ou processamento com o próprio SQL Server, criando algum gargalo de desempenho e prejudicando o serviço de banco de dados.</p>
<p>Em relação aos erros de execução, como rotinas com laços de repetição infinitos (loops infinitos) e variáveis que recebem valores maiores que os suportados (overflow), a CLR possui total controle sobre estes erros, garantindo que, caso ocorram, seja possível identifica-los e trata-los programaticamente.</p>
<p><strong>Quando é recomendável utilizar CLR ao invés de T-SQL?<br />
</strong></p>
<p>Na época do SQL Server 2000, era comum usar objetos COM+ no SQL Server para acessar recursos externos, como Web Services, arquivos e pastas locais ou de rede, serviços de e-mail e informações internas do sistema operacional.</p>
<p>Também nesta época haviam muitas rotinas, denominadas Extended Stored Procedures, que faziam uso de código não-gerenciado (código sem a supervisão de um componente como a CLR, para ser executado). Visto que o uso de código não-gerenciado pode interferir tanto na estabilidade quanto na segurança do servidor, o surgimento do .NET Framework permitiu solucionar este problema.</p>
<p>Com o lançamento do .NET Framework 2.0 e a integração CLR do SQL Server 2005, muitas das Extended Stored Procedures nativas do SQL Server foram migradas para CLR, e foi recomendado que o que era desenvolvido anteriormente em código não-gerenciado fosse migrado para CLR.</p>
<p>Esta recomendação de utilizar CLR não foi somente válida para rotinas que fazem uso de COM+ e Extended Stored Procedures, mas também para rotinas T-SQL que possuem um alto grau de complexidade, como regras de negócio e cálculos matemáticos. Também considerando que rotinas complexas podem ser mais performáticas e manuteníveis com a utilização da CLR e linguagens já comuns ao ambiente de desenvolvimento, como VB.NET e C#.</p>
<p>No que se refere às regras de negócio e aos procedimentos que podem ser executados em nível de aplicação, recomenda-se que estes sejam executados em nível de aplicação. Pois mesmo que seja possível utilizar todo o potencial do .NET Framework dentro do SQL Server, não pode ser deixado de lado o papel do SQL Server como sistema de gerenciamento de banco de dados (SGBD) para torná-lo um hospedeiro para as aplicações. Considerando também que para manter a integridade e desempenho do acesso e manipulação de dados, os recursos do SQL Server serão concorridos para permitir a execução da CLR. Além do fato da CLR ser mais bem gerenciada pelo sistema operacional e por serviços dedicados para aplicação (como o IIS no caso das aplicações Web).</p>
<p>Quando for necessária a utilização de códigos não seguros no SQL Server, é recomendável avaliar se não é possível isolar este código em outro ambiente.</p>
<p>A Figura 3 demonstra um ambiente onde a utilização de códigos não seguros pode comprometer a segurança do banco de dados, dado o fato que eles exigem a criação de um assembly não seguro. Também considerando que o SQL Server pode ter sua estabilidade comprometida pelo fato de executar rotinas não seguras não gerenciadas pela CLR.</p>
<p><img src="/blog/archive-media/aac79250bc7d5834a78e.png" alt="" /></p>
<p><em>Figura 3. Exemplo de um ambiente que pode comprometer a segurança do SQL Server</em></p>
<p>Uma forma simples de isolar a execução de códigos não seguros é a utilização de Web Service, e códigos seguros com acesso a este Web Services.</p>
<p>A Figura 4 apresenta uma rotina que utiliza objetos COM+ intermediado por um Web Service, exigindo da integração CLR somente fazer a ponte entre o Web Service e o SQL Server.</p>
<p><img src="/blog/archive-media/4116842600ba4c030817.png" alt="" /></p>
<p><em>Figura 4. Exemplo de um ambiente onde a execução de rotinas não seguras é isolada.</em></p>
<p>Também é interessante ressaltar que os Web Services não precisam ser desenvolvidos em VB.NET ou C# para ser compatíveis com a CLR, graças à diversidade de bibliotecas e recursos da .NET Framework para se comunicar com ambientes externos por meio de padrões universais, como XML, SOAP e RSS, ou padrões específicos, como ODBC, JSON e SMTP/POP3.</p>
<p>Na escolha entre T-SQL e CLR no desenvolvimento de novas rotinas, conforme ilustrado pela Figura 5, as abordagens com T-SQL permitem maior eficiência no acesso e manipulação de dados e recursos do próprio SQL Server. Por outro lado, a CLR permite maior eficiência no desenvolvimento de rotinas complexas ou que exijam acesso a recursos externos ao SQL Server.</p>
<p><img src="/blog/archive-media/eab413a0a8155e6e34f6.png" alt="" /></p>
<p><em>Figura 5. Quando escolher uma abordagem T-SQL ou CLR.</em></p>
<p>Outro o fato a ser considerado na utilização da CLR, é que a utilização de assemblies pode ser limitada ou não permitida por alguns serviços de hospedagem de sites/banco de dados, serviços de virtualização, cloud computing e soluções de alta disponibilidade.</p>
<p><strong>Como utilizar a integração CLR? </strong></p>
<p>Compreendido como funciona e quando utilizar a integração CLR, o primeiro passo antes do desenvolvimento das rotinas com esta integração é verificar se algumas configurações em nível de SQL Server precisam ser realizadas.</p>
<p>A primeira configuração esta relacionada à integração CLR está habilitada. Para verificar se a integração CLR está habilitada por meio da stored procedure sp_configure.</p>
<p>A partir da execução da stored procedure sp_configure será possível obter as seguintes informações de uma determinada configuração:</p>
<p>name: o nome da configuração propriamente dita;</p>
<p>minimum e maximum: os valores mínimo e máximo possíveis desta configuração. No caso da integração CLR, o valor “0” significa que ela está desabilitada e “1” que ela está habilitada;</p>
<p>config_value: o valor da configuração antes de ser aplicado;</p>
<p>run_value: valor atual da configuração.</p>
<p>De acordo com os valores obtidos pela sp_configure, a Figura 6 demonstra uma situação onde da integração CLR está desabilitada.</p>
<p><img src="/blog/archive-media/bdea875b79c7163ce158.png" alt="" /></p>
<p><em>Figura 6. Integração CLR desabilitada.</em></p>
<p>Um fato interessante é que mesmo com a integração CLR desabilitada, os tipos CLR nativos do SQL Server, como os tipos hierárquicos e espaciais (hierarchyid, geometry e geongraphy), funcionam sem problemas.</p>
<p>A Figura 7 demonstra como habilitar a integração CLR, primeiramente utilizando a função sp_configure seguida do nome da configuração e o valor desejado, alterando o valor config_value. Em um segundo passo, o comando RECONFIGURE é executado, aplicando o valor config_value sobre o run_value da configuração. Por fim, o comando sp_configure é executado novamente para verificar o valor atual da configuração – no caso, se a integração CLR foi habilitada com sucesso.</p>
<p><img src="/blog/archive-media/ca0e2621b4a362e18c44.png" alt="" /></p>
<p><em>Figura 7. Habilitando a integração CLR.</em></p>
<p>Ao se pensar em códigos seguros com acesso externo ou códigos não seguros, a propriedade Trustworthy (is_trustworthy_on) do banco de dados determinará se estes códigos podem ser utilizados. A Figura 8 demonstra uma situação onde o banco de dados não permite estes tipos de código.</p>
<p><img src="/blog/archive-media/0b4b1c8d1e4dd61ccca6.png" alt="" /></p>
<p><em>Figura 8. A propriedade Trustworthy desabilitada em um determinado banco de dados.</em></p>
<p>Além de utilizar códigos seguros com acesso externo ou códigos não seguros em um determinado banco de dados, a propriedade Trustworthy permitirá outras questões de segurança que não se limitam à integração CLR.</p>
<p>Para entender melhor os impactos de habilitar esta propriedade, e se ela está adequada ao seu ambiente, consulte o link: <em><a href="http://msdn.microsoft.com/en-us/library/ms187861.aspx">http://msdn.microsoft.com/en-us/library/ms187861.aspx</a> </em>.</p>
<p>A Figura 9 demonstra como habilitar a propriedade Trustworthy de um determinado banco de dados.</p>
<p><img src="/blog/archive-media/2c2215ec4b828fdec3c6.png" alt="" /></p>
<p><em>Figura 9. Habilitando a propriedade Trustworthy.</em></p>
<p>Terminadas as configurações no nível de banco de dados, será possível utilizar o Visual Studio como ferramenta para desenvolver, com C# ou VB.NET, assemblies para o SQL Server.</p>
<p>O primeiro passo para desenvolver assemblies para o SQL Server com o Visual Studio é criar um projeto a partir do template Visual C# SQL CLR Database Project, como apresenta a Figura 10.</p>
<p><img src="/blog/archive-media/de663abbf0473ffda84d.png" alt="" /></p>
<p><em>Figura 10. Criando um projeto SQL CLR no Visual Studio 2010.</em></p>
<p>Depois de criado o projeto, aparecerá uma tela para referenciar o banco de dados onde os códigos serão instalados e executados (veja a Figura 11). Assim, adicione uma nova referência ou utilize uma já existente.</p>
<p><img src="/blog/archive-media/2494ce7580439a5124d0.png" alt="" /></p>
<p><em>Figura 11. Adicionando uma referencia a um determinado banco de dados ao projeto.</em></p>
<p>Ao referenciar o banco de dados ao projeto, evite trabalhar diretamente com ambientes de produção, para não causar problemas de desempenho quando forem executados os testes dos códigos em desenvolvimento.</p>
<p>Após referenciado o banco de dados, outra tela que aparecerá, conforme a Figura 12, possibilitando habilitar a depuração do código em tempo de execução (Debug). O Debug nada mais é que permitir, durante a execução do projeto no Visual Studio, acompanhar a execução no SQL Server.</p>
<p><img src="/blog/archive-media/4a2e8915ebe58a79fb0d.png" alt="" /></p>
<p><em>Figura 12. Habilitando o Debug no projeto.</em></p>
<p>Também não será possível utilizar o Debug se o login utilizado para referenciar o banco de dados não possuir as permissões necessários, no caso logins com permissão de “sysadmin”.</p>
<p>Terminadas as configurações do projeto, na janela <em>Solution Explorer</em> será possível ver a estrutura do projeto SQL CLR (Figura 13).</p>
<p>Os projetos SQL CLR possuem inicialmente scripts de PreDeploy e PostDeploy (executados antes e depois da publicação do projeto) e um script de Test, que poderá ser utilizado durante o Debug. No script de Test é possível informar alguns procedimentos para testar se as funcionalidades do assembly durante o Debug.</p>
<p><img src="/blog/archive-media/3c9859ab8a2bb4934e39.png" alt="" /></p>
<p><em>Figura 13. Estrutura inicial do projeto SQL CLR.</em></p>
<p>Clicando com o botão direito sobre o projeto é possível adicionar um novo item, como pode ser visto na Figura 14. Este novo item nada mais é do que um arquivo contendo alguma espécie de código, normalmente em C#, VB.NET ou T-SQL.</p>
<p><img src="/blog/archive-media/a0e79161254047c649b2.png" alt="" /><img src="/blog/archive-media/6d3561bfe3ab51d15a9e.png" alt="" /></p>
<p><em>Figura 14. Adicionando um novo item ao projeto</em></p>
<p>Este código poderá ser criado a partir de templates, evitando a necessidade de iniciar o código de um arquivo vazio, facilitando assim o desenvolvimento. Conforme a Figura 15, os templates disponíveis para criação deste código.</p>
<p>Para um primeiro exemplo, será utilizado o template <em>User-Defined Function</em> (ou função escalar) para desenvolver uma função de pouca complexidade, no caso o cálculo de fatoriais.</p>
<p><img src="/blog/archive-media/189864b227da7be79172.png" alt="" /></p>
<p><em>Figura 15. Templates disponíveis para ao projeto SQL CLR</em></p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

public partial class UserDefinedFunctions
{
    [Microsoft.SqlServer.Server.SqlFunction]
    public static SqlString GetFatorialCLR()
    {
        // Put your code here
        return new SqlString("Hello");
    }
};
</pre>
<p><em>Listagem 1. Template de uma função escalar.</em></p>
<p>A Listagem 1 traz o template inicial de uma função escalar em C#. Esta função é basicamente um método que retorna ao SQL Server o texto “Hello”. O SQL Server entenderá que este método se trata de uma função escalar por causa do atributo/assinatura Microsoft.SqlServer.Server.SqlFunction e adotará o nome da função como GetFatorialCLR() por ser este nome do método.</p>
<p>Para entender o funcionamento desta função, clique com o botão direito sobre o projeto, e conforme a Figura 16, utilize a opção <em>Deploy</em> para instalar este assembly no banco de dados referenciado na criação do projeto.</p>
<p><img src="/blog/archive-media/fdc29cdf9fa4dc02c597.png" alt="" /></p>
<p><em>Figura 16. Executando o Deploy de um projeto SQL CLR</em></p>
<p>Se a instalação do assembly for realizada com sucesso, será possível obter mensagens de sucesso na janela <em>Output</em> do Visual Studio, conforme a Figura 17.</p>
<p><img src="/blog/archive-media/bcc06f5bfed69b71d804.png" alt="" /></p>
<p><em>Figura 17. Mensagens sucesso de uma instalação bem sucedida.</em></p>
<p>Após a instalação do assembly, abra o SQL Server Management Studio e se conecte ao banco de dados onde este assembly foi instalado. Por fim, execute a função GetFatorialCLR(), como demonstrado na Figura 18.</p>
<p><img src="/blog/archive-media/f68952429a703e2cfba5.png" alt="" /></p>
<p><em>Figura 18. Resultado da execução da função GetFatorialCLR.</em></p>
<p>Visto que a publicação ocorreu com sucesso e a função está funcionando, será possível customizar a função ao ponto de ser possível obter o resultado desejado, no caso, o cálculo da fatorial, conforme a Listagem 2.</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data.SqlTypes;
using System.Linq;
using Microsoft.SqlServer.Server;

public partial class UserDefinedFunctions
{
    [SqlFunction(Name = "GetFatorialCLR")]
    public static SqlDouble GetFatorialCLR(SqlInt32 Value)
    {
        if (Value.IsNull || Value &lt;= 1) return 1;

        var fatorial = Enumerable.Range(1, Value.Value)
            .Select(i =&gt; (double)i)
            .Aggregate((i, j) =&gt; i * j);

        return double.IsInfinity(fatorial) ? SqlDouble.Null : fatorial;
    }
};
</pre>
<p><em>Listagem 2. Código da função GetFatorialGLR() ajustado para recuperar o fatorial.</em></p>
<p>Após instalar o assembly novamente pelo Visual Studio, será possível obter como resultado da função GetFatorialCLR(), o valor de um determinado fatorial.</p>
<p><img src="/blog/archive-media/9bd4852970f6471f64a2.png" alt="" /></p>
<p><em>Figura 19. Resultado da execução da função GetFatorialCLR após os ajustes.</em></p>
<p>Como com o CLR existe maior controle sobre valores numéricos que o T-SQL, é possível tratar valores decimais que sofreram alguma forma de overflow (quando uma variável recebe um valor que ela não pode suportar).</p>
<p>Como exemplo de overflow, o fatorial do número 171 resulta em um valor que ultrapassa o suportado pelo tipo float do SQL Server, e por meio da CLR será possível tratar este valor antes de ser submetido ao SQL Server e gere alguma forma de erro. Conforme a Listagem 2, foi utilizado o método IsInfinity() do tipo double da CLR para verificar se houve ou não overflow, e retornar um valor fixo (como NULL), resultado demonstrado pela Figura 20.</p>
<p><img src="/blog/archive-media/93042d0e20ac71fbe4e6.png" alt="" /></p>
<p><em>Figura 20. Resultado da execução da função GetFatorialCLR() em uma situação de overflow</em></p>
<p>Graças às diversidades das bibliotecas do .NET Framework, principalmente às nativas da plataforma, será possível criar funcionalidades mais complexas do que as permitidas com o simples T-SQL, como criar uma função que utiliza expressões regulares (Regex).</p>
<p>A Listagem 3 demonstra um código que utiliza Regex para remover determinados elementos de um texto, conforme o resultado da Figura 21.</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data.SqlTypes;
using System.Linq;
using System.Text.RegularExpressions;
using Microsoft.SqlServer.Server;

public partial class UserDefinedFunctions
{
    [SqlFunction(Name = "RegexReplaceCLR")]
    [return: SqlFacet(MaxSize = -1)]
    public static SqlString RegexReplaceCLR(
        [SqlFacet(MaxSize = -1)]SqlString Input,
        [SqlFacet(MaxSize = 50)]SqlString Pattern,
        [SqlFacet(MaxSize = 50)]SqlString Replacement)
    {
        if (Input.IsNull || Pattern.IsNull || Replacement.IsNull) return null;

        var regEx = new Regex(Pattern.Value);
        return regEx.Replace(Input.Value, Replacement.Value);
    }
};
</pre>
<p><em>Listagem 3. Código de uma função para substituir caracteres por meio de uma expressão regular.</em></p>
<p><img src="/blog/archive-media/e63e4780399c971a5404.png" alt="" /></p>
<p><em>Figura 21. Resultado da execução da função para substituir caracteres por meio de uma expressão regular.</em></p>
<p>Verifique que na Listagem 3 foi utilizado o atributo SqlFacet, que possui basicamente a função de definir como a integração CLR interpretará os valores recebidos e retornados do SQL Server. Sendo uma utilização comum deste atributo definir o tamanho das variáveis. Já que por padrão as variáveis do tipo SqlString resultam em um varchar(8000), com a configuração do atributo SqlFacet, estas variáveis poderão variar de um tamanho fixo á varchar(max), no caso “MaxSize=-1”.</p>
<p>Outra possibilidade interessante da CLR é criar funções tabulares para obter sequência de valores sem a necessidade de utilizar muitas linhas de código ou lógicas complexas com tabelas temporárias ou CTE.</p>
<p>O principal diferencial das funções tabulares (que retornam resultado em formato de “tabela”) e as funções escalares (que retornam um único valor), é o uso de um método auxiliar para formatação dos valores, referenciado pela propriedade FillRowMethodName (exemplo, Int32Fill) e a definição da estrutura do resultado por meio da propriedade TableDefinition.</p>
<p>As Listagem 4 e Figura 22, demonstram o código e a execução de uma função tabular.</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Collections;
using System.Data.SqlTypes;
using System.Linq;
using Microsoft.SqlServer.Server;

public partial class UserDefinedFunctions
{
    [SqlFunction(Name = "RangeCLR"
        , FillRowMethodName = "Int32Fill"
        , TableDefinition = "Value INT")]
    public static IEnumerable RangeCLR(SqlInt32 Value)
    {
        return Value.IsNull || Value &lt; 1
            ? null
            : Enumerable.Range(1, Value.Value);
    }

    public static void Int32Fill(object obj, out SqlInt32 value)
    {
        value = (int)obj;
    }
};
</pre>
<p><em>Listagem 4. Exemplo de função tabular que retorna uma sequencia de valores iniciando de 1 até um valor informado.</em></p>
<p><img src="/blog/archive-media/ac63b9537ce7dfe72e8e.png" alt="" /></p>
<p><em>Figura 22. Resultado da função tabular que retorna uma sequencia de valores iniciando de 1 até um valor informado.</em></p>
<p>Também é possível desenvolver funcionalidades que podem ser desenvolvidas de maneiras mais simples com CLR, como funções de validação de CPF e CNPJ.</p>
<p>Outra funcionalidade que pode justificar a utilização de CLR é a possibilidade de criar funções de agregação, como recuperar o primeiro ou último registro de uma agregação ou concatenar textos.</p>
<p>Na Figura 23 e Listagem 5, uma função de agregação desenvolvida em CLR, que possui resultado semelhante à função COUNT nativa do SQL Server, permitindo customizações para o desenvolvimento de soluções mais específicas.</p>
<pre class="brush: csharp; notranslate">
using System;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

[Serializable]
[SqlUserDefinedAggregate(Format.Native)]
public struct CountCLR
{
    public SqlInt32 Ticks { get; set; }

    public void Init() { Ticks = 0; }

    public void Accumulate(SqlInt32 Value) { Ticks += 1; }

    public void Merge(CountCLR Group) { if (!Group.Ticks.IsNull) Ticks += Group.Ticks; }

    public SqlInt32 Terminate() { return Ticks; }
}
</pre>
<p><em>Listagem 5. Exemplo de função de agregação semelhante à função COUNT.</em></p>
<p><img src="/blog/archive-media/f3e9d2d731d0c9f6422b.png" alt="" /></p>
<p><em>Figura 23. Execução da função COUNT e da função de agregação desenvolvida em CLR.</em></p>
<p>Tanto as funções de agregação, quanto os tipos CLR são desenvolvidos por meio de uma struct serializável. Isso quer dizer que os valores durante são armazenados em memória, e no caso dos tipos CLR, também em disco, no formado binário. Este formato binário e até mesmo a forma de serialização podem ser customizadas, ou para armazenar até o limite de um tipo varbinary(max) a partir do SQL Server 2008 (ou varbinary(8000) no SQL Server 2005) ou até mesmo, se realmente for necessário, expandir este armazenamento de forma distribuída (Web Services, objetos COM ou arquivos).</p>
<p>Ao término do processo de desenvolvimento de sua solução CLR, passando para a instalação do assembly em um servidor de produção, serão necessários alguns ajustes das configurações no projeto.</p>
<p>Então, clique com o botão direito sobre o projeto e abra as propriedades do projeto.</p>
<p>Conforme a Figura 24, altere a referência do banco de dados para o banco de dados de produção na aba <em>Database</em>, propriedade <em>Connection String</em>, botão <em>Browse…</em>.</p>
<p><img src="/blog/archive-media/bf4ccaa383f3bf53073d.png" alt="" /></p>
<p><em>Figura 24. Propriedades de um projeto SQL CLR, aba Database.</em></p>
<p>Nesta aba, também será possível ajustar os aspectos de segurança do Assembly (SAFE, EXTERNAL e UNSAFE) e o dono (<em>owner</em>) deste Assembly.</p>
<p>Ajustadas as referências ao banco de dados de produção, altere o modo de compilação do Visual Studio para <em>Release</em>, conforme a Figura 25. Por fim, execute o <em>Deploy</em> do projeto, de acordo com a Figura 26.</p>
<p><img src="/blog/archive-media/0e3cdc45ba17df275a96.png" alt="" /></p>
<p><em>Figura 25. Ajustando o modelo de compilação do Visual Studio.</em></p>
<p><img src="/blog/archive-media/ac302f59e8f1a82f44f3.png" alt="" /></p>
<p><em>Figura 26. Executando o Deploy do projeto após as configurações para o ambiente de produção</em></p>
<p>A Figura 27 demonstra que é possível encontrar no banco de dados o assembly após a instalação, assim como as stored procedures, funções, tipos e triggers desenvolvidas por meio deste.</p>
<p><img src="/blog/archive-media/83e871107b3f2229d68e.png" alt="" /></p>
<p><em>Figura 27. Assembly e objetos CLR publicados no SQL Server.</em></p>
<p>A partir de algumas catalog views, será possível obter informações dos assemblies no SQL Server, conforme relacionadas na Tabela 1.</p>
<table border="1" cellspacing="0" cellpadding="0">
<tbody>
<tr>
<td><strong>Catalog View</strong></td>
<td><strong>Descrição</strong></td>
</tr>
<tr>
<td><strong>sys.assemblies</strong></td>
<td>Informações   básicas sobre os assemblies existentes no banco de dados.</td>
</tr>
<tr>
<td><strong>sys.assembly_files</strong></td>
<td>Informações sobre assemblies formados   por um ou mais arquivos.</td>
</tr>
<tr>
<td><strong>sys.assembly_references</strong></td>
<td>Informações   sobre assemblies que possuem alguma forma de referência a outros assemblies.</td>
</tr>
<tr>
<td><strong>sys.assembly_modules</strong></td>
<td>Informações de objetos desenvolvidos a   partir de assemblies. Passível de obter maiores informações em conjunto com   outras views do sistemas, como sys.objects.</td>
</tr>
<tr>
<td><strong>sys.assembly_types</strong><p></p>
<p><strong>sys.type_assembly_usages</strong></p></td>
<td>Informações   sobre os tipos CLR e seus respectivos assemblies.</td>
</tr>
<tr>
<td><strong>sys.dm_os_workers</strong><p></p>
<p><strong>sys.dm_clr_tasks</strong></p>
<p><strong>sys.dm_clr_appdomains</strong></p></td>
<td>Úteis para obter informações sobre a   execução de assemblies no SQL Server.</td>
</tr>
</tbody>
</table>
<p><em>Tabela 1. Relação de catalog views que possuem informações sobre assemblies no SQL Server.</em></p>
<p>A Figura 28 segue com uma demonstração de como acompanhar a execução de seus assemblies.</p>
<p><img src="/blog/archive-media/db92e438932c9d160744.png" alt="" /></p>
<p><em>Figura 28. Modelo de código para acompanhar a execução de assemblies de um determinado banco de dados.</em></p>
<p><strong>Conclusão </strong></p>
<p>Este artigo permitiu uma visão geral do desenvolvimento com a integração CLR. Considerando o entendimento de como o SQL Server trabalha com a CLR para execução de rotinas desenvolvidas em C# e VB.NET, quando é recomendável e como utilizar desta integração para desenvolver rotinas, e por fim, como administrar o que foi desenvolvido.</p>
<p>Mesmo entendendo como a integração CLR funciona e conhecendo seu potencial, é importante estar ciente de quando desenvolver funcionalidades. Mas não deixando de lado, a necessidade de realizar testes unitários e de stress para evitar problemas em ambientes de produção e conhecer os limites da utilização do que foi desenvolvido.</p>
<p>Por se tratar de uma funcionalidade que combina várias tecnologias em evolução, a cada versão do SQL Server, do Visual Studio e do .NET Framework, mais recursos são disponibilizados. Recursos estes, que facilitam o desenvolvimento e ampliam o leque de possibilidades para novas soluções. Sendo uma das melhorias esperadas para o SQL Server 11 “Denali”, a integração com o .NET Framework 4.</p>