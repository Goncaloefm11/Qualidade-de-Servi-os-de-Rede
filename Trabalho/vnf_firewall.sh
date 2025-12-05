#!/bin/sh

LOGFILE="/home/core/Desktop/tmp/vnf_firewall.log"

# 1. Módulos
modprobe ip_conntrack
modprobe xt_limit
modprobe ipt_LOG
modprobe xt_string
echo "Módulos carregados" >> $LOGFILE

# 2. Preparação para Rate-Limit ICMP
iptables -t raw -F PREROUTING
iptables -t raw -A PREROUTING -p icmp -j NOTRACK
echo "Tabela RAW configurada (NOTRACK ICMP)" >> $LOGFILE

# 3. Política Base Default-Deny
iptables -t filter -F FORWARD
iptables -t filter -P FORWARD DROP
echo "Política Default-Deny definida" >> $LOGFILE

# 4. Bloqueia PC4 (10.0.5.21)
iptables -t filter -A FORWARD -s 10.0.5.21 -j REJECT --reject-with icmp-port-unreachable
echo "PC2 Bloqueado" >> $LOGFILE

# 5. Proteção Ping (Limite 5/s)
iptables -t filter -A FORWARD -p icmp --icmp-type echo-request -m limit --limit 5/s --limit-burst 5 -j ACCEPT
iptables -t filter -A FORWARD -p icmp --icmp-type echo-reply -j ACCEPT
echo "Rate-Limit Ping aplicado (5/s)" >> $LOGFILE

# 6. Bloqueio SSH e Telnet
iptables -t filter -A FORWARD -p tcp -m multiport --dports 22,23 -j REJECT --reject-with tcp-reset
echo "SSH/Telnet bloqueado" >> $LOGFILE

# 7. Stateful para respostas
iptables -t filter -A FORWARD -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
echo "Regra Stateful aplicada" >> $LOGFILE

# 8. Permitir novos VoIP/Web/DNS
iptables -t filter -A FORWARD -p udp --dport 16384:32767 -m conntrack --ctstate NEW -j ACCEPT
iptables -t filter -A FORWARD -p tcp -m multiport --dports 80,443 -m conntrack --ctstate NEW -j ACCEPT
iptables -t filter -A FORWARD -p udp --dport 53 -m conntrack --ctstate NEW -j ACCEPT
iptables -t filter -A FORWARD -p tcp --dport 53 -m conntrack --ctstate NEW -j ACCEPT

echo "--- CONFIGURAÇÃO DA FIREWALL CONCLUÍDA ---" >> $LOGFILE
