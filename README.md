# Solución a los Ejercicios de Flex y Bison (Capítulo 1 - Página 37)

Este repositorio contiene las respuestas, análisis detallados y código fuente correspondiente a los 6 ejercicios propuestos al final del Capítulo 1 (página 37) del libro *"flex & bison"* de John Levine.

---

## 📚 Respuestas y Análisis de los Ejercicios

### 🔹 Ejercicio 1: Líneas con solo comentarios en la calculadora
* **Pregunta:** *¿Aceptará la calculadora una línea que contenga únicamente un comentario? ¿Por qué no? ¿Sería más fácil solucionarlo en el scanner (Flex) o en el parser (Bison)?*
* **Respuesta y Explicación:**
  * **¿Lo acepta?:** No, la calculadora básica del libro produce un error sintáctico (`syntax error`).
  * **¿Por qué ocurre?:** En el scanner (`fb1-5.l`), la regla `"//".*` descarta el texto del comentario pero deja intacto el salto de línea `\n`. Cuando el scanner lee ese `\n`, le envía al parser el token `EOL` (End Of Line). En la gramática de Bison (`fb1-5.y`), la regla principal espera siempre una expresión antes del final de línea (`calclist exp EOL`). Al recibir un `EOL` sin haber recibido números ni operaciones antes, Bison no encuentra ninguna regla válida y lanza un error.
  * **¿Dónde es más fácil corregirlo?:** En el **parser**. Simplemente se agrega la alternativa `| calclist EOL` a la regla `calclist`. Con esta línea extra, el parser entiende que una línea vacía o una línea donde solo hubo un comentario es válida y no debe hacer nada ni fallar.

---

### 🔹 Ejercicio 2: Calculadora Hexadecimal y Decimal
* **Pregunta:** *Modificar la calculadora para que acepte tanto números hexadecimales como decimales, usando `strtol` en el scanner y ajustando la salida para mostrar el resultado en ambos formatos.*
* **Respuesta y Explicación:**
  * **En el Scanner (Flex):** Se añade el patrón `0x[a-fA-F0-9]+` para capturar números en base 16 (hexadecimal) y `[0-9]+` para decimales. Usando `strtol(yytext, NULL, 16)` y `strtol(yytext, NULL, 10)`, el texto leído se transforma en un número entero que se almacena en `yylval` y se retorna como token `NUMBER`.
  * **En el Parser (Bison):** La gramática aritmética se mantiene igual (las operaciones matemáticas funcionan igual internamente sin importar la base). Solo se modifica el `printf` de salida para mostrar el valor en decimal y en hexadecimal con formato `(0x%X)`:
    ```c
    printf("= %d (0x%X)\n", $2, $2);
    ```

---

### 🔹 Ejercicio 3: Operadores a nivel de bits (AND y OR) y Ambigüedad
* **Pregunta:** *Agregar operadores de bits como AND y OR a la calculadora. ¿Qué sucede si se intenta usar la barra vertical `|` tanto para el valor absoluto unario como para el operador binario OR (`exp ABS factor`)?*
* **Respuesta y Explicación:**
  * **El conflicto en Bison:** Si se utiliza el mismo token (`|`) para dos propósitos distintos (operador unario que abre un valor absoluto y operador binario que une dos números), se genera un conflicto de tipo **Shift/Reduce**.
  * **¿Por qué se confunde Bison?:** Cuando el analizador lee una expresión y ve un símbolo `|`, no puede decidir si debe resolver la operación anterior (hacer una reducción) o si debe desplazar (`shift`) esperando que ese `|` sea el comienzo de un nuevo término con valor absoluto.
  * **Solución práctica:** Para evitar ambigüedades, se utilizan tokens diferenciados: el símbolo `&` para la operación binaria AND y palabras clave como `OR` (o un token separado) para el OR binario, manteniendo `|` para el valor absoluto.

---

### 🔹 Ejercicio 4: Comparación entre Scanner Manual en C y Flex (Ejemplo 1-4)
* **Pregunta:** *¿El escáner escrito a mano reconoce exactamente los mismos tokens que la versión hecha con Flex en el Ejemplo 1-4?*
* **Respuesta y Explicación:**
  * **No reconocen exactamente lo mismo.** Existen diferencias puntuales:
    1. **Paréntesis `(` y `)`:** El escáner manual incluye soporte para paréntesis retornando los tokens `OP` y `CP`. La versión `fb1-4.l` no los contempla y los marca como caracteres desconocidos (*Mystery character*).
    2. **Comentarios `//`:** El escáner manual detecta `//` y salta todo el contenido hasta el final de la línea. En `fb1-4.l`, cada barra `/` se procesa por separado como token de división `DIV`.
    3. **Reporte de errores:** Ante caracteres extraños, el escáner manual invoca a la función `yyerror(...)`, mientras que `fb1-4.l` hace un `printf` directo por consola.
    4. **Detección de Fin de Archivo (EOF):** El escáner manual usa una variable de estado (`seeneof`) para recordar el fin de entrada tras un número, mientras que Flex gestiona internamente sus buffers de lectura.

---

### 🔹 Ejercicio 5: Lenguajes donde Flex no es la mejor opción
* **Pregunta:** *¿En qué tipos de lenguajes de programación Flex NO sería una herramienta adecuada para escribir el analizador léxico?*
* **Respuesta y Explicación:**
  * **Lenguajes basados en indentación (Python, Nim, YAML):** La estructura del código depende del nivel de sangría (espacios al inicio). Se requiere emitir tokens especiales como `INDENT` y `DEDENT` controlando una pila de niveles, algo que los autómatas de expresiones regulares simples de Flex no resuelven por sí solos de forma natural.
  * **Fortran clásico (Fortran 77 y anteriores):** No tiene palabras reservadas e ignora por completo los espacios en blanco. Una instrucción como `DO 10 I = 1.10` es una asignación a la variable `DO10I`, mientras que `DO 10 I = 1,10` es un bucle `DO`. Un escáner no puede saber qué token emitir sin mirar arbitrariamente hacia adelante para ver si hay una coma o un punto.
  * **Lenguajes con contexto altamente sensible (C++ moderno):** Construcciones como templates anidados `vector<vector<int>>` o ambigüedades entre declaraciones de variables y llamadas a funciones (`T(x);`) requieren retroalimentación directa entre el parser y el lexer (*Lexer Hack*).
  * **Lenguajes con interpolación de código en cadenas (Ruby, Bash, Perl):** Cadenas complejas con bloques embebidos (`"Texto #{variable + 2}"`) obligan al escáner a comportarse casi como un analizador sintáctico completo.

---

### 🔹 Ejercicio 6: Comparativa de Rendimiento y Dificultad (C Puro vs Flex)
* **Pregunta:** *Reescribir el contador de palabras en C puro. Ejecutar archivos grandes en ambas versiones. ¿Es la versión en C notablemente más rápida? ¿Qué tan difícil fue de depurar?*
* **Resultados de la prueba (con archivo de texto de 22 MB y 500,000 líneas):**
  * **Versión en Flex:** ~0.46 segundos.
  * **Versión en C Puro:** ~0.74 segundos.
* **Conclusiones:**
  * **Velocidad:** Flex resulta ser igual o incluso más rápido que una implementación básica en C debido a su manejo optimizado de buffers de lectura en memoria (bloques de 16 KB) y a que su tabla de estados toma decisiones en un solo paso por carácter.
  * **Dificultad de depuración:** La versión en C requiere controlar manualmente variables de estado (`in_word`, cambios entre letras, espacios, saltos de línea y fin de archivo), lo cual se vuelve propenso a errores lógicos a medida que crecen las reglas. En Flex, basta con declarar las expresiones regulares y la herramienta genera el autómata automáticamente.

---

## 🚀 Guía de Ejecución Paso a Paso en Ubuntu WSL

Para compilar y probar los ejercicios en tu terminal de Ubuntu WSL:

```bash
sudo apt update && sudo apt install -y flex bison gcc
```

---

### 1. Ejecutar Ejercicio 1 (Comentarios en la Calculadora)
```bash
cd ~/Downloads/projectsssss/ejercicioslibroflex/ejercicio1
bison -d fb1-5.y
flex fb1-5.l
gcc -o fb1-5 fb1-5.tab.c lex.yy.c
./fb1-5
```
* **Entrada de prueba:**
  ```text
  // Este es un comentario al inicio
  10 + 20
  // Otro comentario en medio
  5 * 4
  ```
  *(Presiona `Ctrl + D` para salir).*
* **Salida esperada:**
  ```text
  = 30
  = 20
  ```

---

### 2. Ejecutar Ejercicio 2 (Calculadora Hexadecimal y Decimal)
```bash
cd ~/Downloads/projectsssss/ejercicioslibroflex/ejercicio2
bison -d fb1-5.y
flex fb1-5.l
gcc -o fb1-5 fb1-5.tab.c lex.yy.c
./fb1-5
```
* **Entrada de prueba:**
  ```text
  0x10 + 5
  0xA * 0x2
  0xFF
  ```
  *(Presiona `Ctrl + D` para salir).*
* **Salida esperada:**
  ```text
  = 21 (0x15)
  = 20 (0x14)
  = 255 (0xFF)
  ```

---

### 3. Ejecutar Ejercicio 3 (Operadores de Bits AND y OR)
```bash
cd ~/Downloads/projectsssss/ejercicioslibroflex/ejercicio3
bison -d fb1-5.y
flex fb1-5.l
gcc -o fb1-5 fb1-5.tab.c lex.yy.c
./fb1-5
```
* **Entrada de prueba:**
  ```text
  0x0F & 0x33
  0x0F OR 0x30
  ```
  *(Presiona `Ctrl + D` para salir).*
* **Salida esperada:**
  ```text
  = 3 (0x3)
  = 63 (0x3F)
  ```

---

### 4. Ejecutar Ejercicio 4 (Comparación de Scanners)
```bash
cd ~/Downloads/projectsssss/ejercicioslibroflex/ejercicio4
gcc handwritten.c -o handwritten
flex fb1-4.l
gcc lex.yy.c -o flex_scanner
```
* **Prueba con escáner manual:**
  ```bash
  echo '(10 + 20) // comentario' | ./handwritten
  ```
* **Prueba con escáner Flex:**
  ```bash
  echo '(10 + 20) // comentario' | ./flex_scanner
  ```

---

### 5. Ejecutar Ejercicio 6 (Benchmark C vs Flex)
```bash
cd ~/Downloads/projectsssss/ejercicioslibroflex/ejercicio6
chmod +x benchmark.sh
./benchmark.sh
```

---

## 📁 Estructura del Repositorio

```text
ejercicioslibroflex/
├── README.md               <-- Documento principal con respuestas y guía
├── .gitignore
├── ejercicio1/
│   ├── fb1-5.l
│   └── fb1-5.y
├── ejercicio2/
│   ├── fb1-5.l
│   └── fb1-5.y
├── ejercicio3/
│   ├── fb1-5.l
│   └── fb1-5.y
├── ejercicio4/
│   ├── fb1-4.l
│   └── handwritten.c
├── ejercicio6/
│   ├── benchmark.sh
│   ├── wc_c.c
│   └── wc_flex.l
└── flex__bison.pdf
```
