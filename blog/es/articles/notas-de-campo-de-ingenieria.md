La documentación explica cómo funciona un sistema. Una nota de campo explica **cómo aprendió algo el equipo**, incluidos los supuestos fallidos, los comandos, la evidencia y la decisión que cambió el resultado.

La diferencia es importante porque la ingeniería de producción rara vez es una secuencia limpia. Es una investigación.

## Qué debe contener una nota de campo

Una nota útil conserva cinco elementos:

1. El problema observable.
2. El entorno y sus restricciones.
3. La hipótesis que se probó.
4. El comando, consulta o experimento mínimo que produjo evidencia.
5. La decisión y sus limitaciones restantes.

El objetivo no es escribir más. Es conservar evidencia suficiente para que otro ingeniero pueda cuestionar la conclusión.

## Reproducible por defecto

Los comandos deben incluir versiones, limpieza y límites del resultado. Este comando es más útil que una captura de pantalla:

```bash
docker compose up --build --abort-on-container-exit
```

Aun así, está incompleto. Una nota completa registra la versión requerida de Docker, el código de salida esperado, los artefactos generados y los datos usados en la prueba.

## Markdown como fuente duradera

Markdown proporciona una fuente de verdad estable. El sitio puede generar HTML, JSON-LD, RSS, índices de búsqueda, feeds por idioma y resúmenes legibles por máquinas sin trasladar la escritura a una base de datos o editor propietario.

El contenido sigue siendo revisable en Git, traducible en bloques controlados y portable si cambia la tecnología de publicación.

## Una publicación, no un feed

SQL From Hell en 2026 no se limita a una base de datos o una nube. Su unidad de trabajo es el problema de ingeniería: datos incompatibles con el modelo, concurrencia de producción, contenedores que fallan en CI, sistemas de IA difíciles de evaluar o decisiones arquitectónicas costosas de revertir.

El archivo se mantiene como contexto histórico. Los artículos nuevos priorizan versiones actuales, comprobaciones reproducibles, límites de coste explícitos y evidencia que resista una primera revisión.