#!/bin/bash
gcc -O2 wc_c.c -o wc_c
flex wc_flex.l
gcc -O2 lex.yy.c -o wc_flex

echo "Generando archivo de prueba grande (aprox. 22 MB)..."
python3 -c "print('The quick brown fox jumps over the lazy dog\n' * 500000)" > big_test.txt

echo ""
echo "Ejecucion C"
time ./wc_c < big_test.txt

echo ""
echo "Ejecucion Flex"
time ./wc_flex < big_test.txt

rm big_test.txt
