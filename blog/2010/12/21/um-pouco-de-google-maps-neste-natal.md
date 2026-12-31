> **Arquivo histórico.** Este conteúdo foi preservado a partir do site original e pode conter referências, APIs ou recomendações desatualizadas.

<p>Nesta semana, eu pensei em fazer um artigo de natal utilizando alguma feature do SQL Server, mas achei interessante usar um pouco de HTML procurando um resultado legal com a Google Maps API 3, que é um dos assuntos do treinamento que estou dando esta semana:</p>
<pre class="brush: xml; notranslate">
&lt;!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Strict//EN"
"http://www.w3.org/TR/xhtml1/DTD/xhtml1-strict.dtd"&gt;
&lt;html xmlns="http://www.w3.org/1999/xhtml"&gt;
&lt;head&gt;
    &lt;title&gt;Feliz Natal&lt;/title&gt;
    &lt;meta http-equiv="Content-Type" content="text/html; charset=UTF-8" /&gt;
    &lt;style type="text/css"&gt;
        #map
        {
            width: 100%;
            height: 500px;
            border: 1px solid #000;
        }
    &lt;/style&gt;
    &lt;script type="text/javascript" src="http://maps.google.com/maps/api/js?sensor=false"&gt;
    &lt;/script&gt;
    &lt;script type="text/javascript"&gt;
        var logo = "http://umpoucodetudo.files.wordpress.com/2008/12/natal2.jpg";
        var texto = "&lt;a href=\"" + logo + "\"&gt;"
        + "&lt;h3&gt;Santa Claus House&lt;/h3&gt;"
        + "&lt;/a&gt;";

        (function() {
            window.onload = function() {
                var mapDiv = document.getElementById('map');
                var latlng = new google.maps.LatLng(64.755034, -147.343091);
                var options = {
                    center: latlng,
                    zoom: 4,
                    mapTypeId: google.maps.MapTypeId.ROADMAP
                };

                var map = new google.maps.Map(mapDiv, options);
                var marker = new google.maps.Marker({
                    position: latlng,
                    map: map
                });

                var infowindow = new google.maps.InfoWindow({
                    content: texto
                });

                google.maps.event.addListener(marker, 'click', function() {
                    infowindow.open(map, marker);
                });
            }
        })();
    &lt;/script&gt;
&lt;/head&gt;
&lt;body&gt;
    &lt;div id="map"&gt;
    &lt;/div&gt;
&lt;/body&gt;
&lt;/html&gt;
</pre>
<p>Abrindo o HTML, clique sobre o ponto indicado:</p>
<p><img src="/blog/archive-media/0ede183c20b2acc38fcf.png" alt="" /></p>
<p>E o resultado:</p>
<p><img src="/blog/archive-media/bebd7e707cd42ea59c6e.png" alt="" /></p>
<p>Ref: <a href="http://umpoucodetudo.files.wordpress.com/2008/12/natal2.jpg" target="_blank" rel="noopener noreferrer">http://umpoucodetudo.files.wordpress.com/2008/12/natal2.jpg</a></p>
<p>Quem tiver interesse na API do Google Maps, recomendo a leitura do livro:</p>
<p><strong>Apress Beginning Google Maps API 3:</strong><br />
<a href="http://www.amazon.com/Beginning-Google-Maps-API-3/dp/1430228024" target="_blank" rel="noopener noreferrer">http://www.amazon.com/Beginning-Google-Maps-API-3/dp/1430228024</a></p>
<p>Então pessoas, tenham um <strong>Feliz Natal</strong> e um <strong>Ano Novo</strong> com muito SQL!!!</p>