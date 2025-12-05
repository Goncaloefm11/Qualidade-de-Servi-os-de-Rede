#!/bin/sh

LOGFILE="/home/core/Desktop/tmp/vnf_class.log"

echo "--- VNF DE CLASSIFICACAO INICIADA ---" > $LOGFILE

# 1. Carregar Modulos
modprobe xt_dscp
modprobe xt_mark
echo "Modulos carregados" >> $LOGFILE

# 2. Limpar tabela mangle
iptables -t mangle -F
echo "Tabela limpa" >> $LOGFILE

# Envia tudo para o Python
iptables -t mangle -A FORWARD -j NFQUEUE --queue-num 0 --queue-bypass
echo "Regra aplicada" >> $LOGFILE

# Marca VoIP
iptables -t mangle -A POSTROUTING -m mark --mark 10 -j DSCP --set-dscp-class EF

# Marca Video
iptables -t mangle -A POSTROUTING -m mark --mark 20 -j DSCP --set-dscp-class AF41

echo "--- Regras aplicadas ---" >> $LOGFILE
