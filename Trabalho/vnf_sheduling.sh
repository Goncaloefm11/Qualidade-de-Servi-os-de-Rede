#!/bin/sh
#
# VNF 4: Agendamento (Scheduling/Queuing)
# Nó: VNF-AGENDAMENTO
# Algoritmo: PRIO (Strict Priority)
#
LOGFILE="/tmp/vnf_scheduling.log"
IFACE_OUT="eth1"

echo "--- VNF DE AGENDAMENTO INICIADA ---" > $LOGFILE

# 1. Limpar configurações antigas
tc qdisc del dev $IFACE_OUT root 2>/dev/null
echo "Limpeza concluída na $IFACE_OUT" >> $LOGFILE

# 2. Criar as filas
# Cria 3 filas (0, 1, 2)
# priomap: Define que todo o tráfego não classificado vai para a Banda 2 (Baixa)
tc qdisc add dev $IFACE_OUT root handle 1: prio bands 3 \
    priomap 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2
echo "Qdisc PRIO criada com 3 filas" >> $LOGFILE

tc qdisc add dev $IFACE_OUT parent 1:1 handle 10: fq_codel
tc qdisc add dev $IFACE_OUT parent 1:2 handle 20: fq_codel
tc qdisc add dev $IFACE_OUT parent 1:3 handle 30: fq_codel
echo "Filas fq_codel adicionadas às bandas" >> $LOGFILE
# 3. Filtros: Direcionar o Tráfego para as Faixas Certas
# O 'tc' usa o handle '1:' (a nossa PRIO).
# flowid 1:1 = Banda 0 (Alta Prioridade / VoIP)
# flowid 1:2 = Banda 1 (Média Prioridade / Vídeo)
# flowid 1:3 = Banda 2 (Baixa Prioridade / Best Effort)

# --- REGRA 1: VoIP (TOS 0xB8 / EF) -> Fila 0 ---
tc filter add dev $IFACE_OUT parent 1: protocol ip prio 1 u32 \
    match ip tos 0xb8 0xfc \
    flowid 1:1
echo "Filtro: VoIP (0xB8) -> Fila 0 (Alta)" >> $LOGFILE

# --- REGRA 2: Vídeo (TOS 0x88 / AF41) -> Fila 1 ---
tc filter add dev $IFACE_OUT parent 1: protocol ip prio 2 u32 \
    match ip tos 0x88 0xfc \
    flowid 1:2
echo "Filtro: Vídeo (0x88) -> Fila 1 (Média)" >> $LOGFILE

echo "--- VNF DE AGENDAMENTO APICADA ---" >> $LOGFILE

# Debug: Listar o estado atual
tc -s qdisc show dev $IFACE_OUT >> $LOGFILE
