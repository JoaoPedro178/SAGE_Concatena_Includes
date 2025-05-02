#!/bin/bash

if [[ $(grep -l "^#include" ${BD}/dados/*\.dat | wc -l) > 0 ]]; then

	CAMINHO_RESULTADO=${BD}/$(date +"dados_%Y-%m-%d_%H-%M-%S")
	ARQUIVOS_COM_INCLUDE=$(grep -l "^#include" ${BD}/dados/*\.dat)
	ARQUIVOS_SEM_INCLUDE=$(grep -lv "^#include" ${BD}/dados/*\.dat)

	mkdir "${CAMINHO_RESULTADO}"

	#### Cópia dos arquivos que não contém include
	for ARQUIVO_SEM_INCLUDE in ${ARQUIVOS_SEM_INCLUDE}; do

		cp -p "${ARQUIVO_SEM_INCLUDE}" "${CAMINHO_RESULTADO}"
	done
	####

	for ARQUIVO_COM_INCLUDE in ${ARQUIVOS_COM_INCLUDE}; do

		NOME_ARQUIVO=${ARQUIVO_COM_INCLUDE##*/}
		# Exemplo:
		# De: /export/home/sagetr1/sage/config/celeo_trn/bd/dados/pds.dat
		# Para: pds.dat
		####

		CAMINHO_INCLUDES=$(grep "^#include" "${ARQUIVO_COM_INCLUDE}" | awk '{print $2}')
		# Lista contendo todos os includes de ARQUIVO_COM_INCLUDE
		# Utiliza como delimitador o espaço
		####

		CAMINHO_ARQUIVO_RESULTADO=${CAMINHO_RESULTADO}/${NOME_ARQUIVO}

		for CAMINHO_INCLUDE in ${CAMINHO_INCLUDES}; do

			CAMINHO_COMPLETO_INCLUDE=$(echo "${BD}/dados/${CAMINHO_INCLUDE}" | sed "s/\r//")

			cat "${CAMINHO_COMPLETO_INCLUDE}" >> "${CAMINHO_ARQUIVO_RESULTADO}"
		done
	done

	grep -l "^#include" ${CAMINHO_RESULTADO}/*\.dat | xargs -i sed -i "/^#include/d" "{}"

	echo ""
	echo "DATS GERADOS EM: ${CAMINHO_RESULTADO}"
	echo ""

else
	echo "Não foram encontrados includes em \$BD/dados"
	echo "Aplicação cancelada!"
fi
