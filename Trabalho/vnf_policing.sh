#!/bin/sh
# VNF 3: Policiamento de Tráfego
# Nó: VNF-POLICIAMENTO
#
LOGFILE="/tmp/vnf_policing.log"
IFACE_IN="eth0"

echo "--- VNF POLICIAMENTO INICIADA ---" > $LOGFILE

# 1. Limpar configurações antigas
tc qdisc del dev $IFACE_IN ingress 2>/dev/null
echo "Configurações limpas" >> $LOGFILE

# 2. Criar a Qdisc de Entrada
tc qdisc add dev $IFACE_IN handle ffff: ingress
echo "Qdisc Ingress criada" >> $LOGFILE


# REGRA 1: VÍDEO (AF41 / 0x88)
# Se for Vídeo (0x88) e passar de 2Mbps -> DROP IMEDIATO.
# Se for menos -> DEIXA PASSAR (Ok)
tc filter add dev $IFACE_IN parent ffff: protocol ip prio 1 u32 \
    match ip tos 0x88 0xfc \
    police rate 2mbit burst 300k conform-exceed drop
echo "Regra Vídeo: Limite 2Mbit aplicado (Drop Excedente)" >> $LOGFILE

# REGRA 2: VOIP (EF / 0xB8)
# Limite de Segurança: 5 Mbit/s
tc filter add dev $IFACE_IN parent ffff: protocol ip prio 2 u32 \
    match ip tos 0xb8 0xfc \
    police rate 5mbit burst 40k conform-exceed drop
echo "Regra VoIP: Limite 5Mbit aplicado" >> $LOGFILE

echo "--- VNF DE POLICIAMENTO APLICADA ---" >> $LOGFILE
