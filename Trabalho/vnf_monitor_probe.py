#!/usr/bin/env python3
import time
from scapy.all import sniff, IP
from prometheus_client import start_http_server, Counter, Gauge

# --- Configuração ---
# Interface de onde vem o tráfego (confirma na topologia, costuma ser eth0)
IFACE = "eth0"
HTTP_PORT = 8000

print(f"--- VNF MONITOR A ESCUTAR NA {IFACE} (Porta Web: {HTTP_PORT}) ---")

# --- 1. Definir as Métricas para o Grafana ---
# Contadores (sobem sempre)
PKT_VOIP = Counter('qos_voip_packets', 'Total de pacotes VoIP (EF)')
PKT_VIDEO = Counter('qos_video_packets', 'Total de pacotes Video (AF41)')
PKT_OTHER = Counter('qos_other_packets', 'Total de pacotes Best Effort')

# Medidores (sobem e descem)
JITTER_VAL = Gauge('qos_voip_jitter_ms', 'Jitter estimado do VoIP (ms)')

# Variáveis globais para cálculo
last_voip_time = 0

def process_packet(pkt):
    global last_voip_time
    
    if IP in pkt:
        # Lemos o campo TOS (Type of Service) onde está o DSCP
        tos = pkt[IP].tos
        
        # --- Lógica de Contagem por Prioridade ---
        
        # 1. VoIP (Marca EF = 0xb8 = 184 decimal)
        if tos == 184: 
            PKT_VOIP.inc()
            
            # Cálculo de Jitter (Variação do tempo de chegada)
            current_time = time.time()
            if last_voip_time != 0:
                # Diferença em milissegundos
                delta = (current_time - last_voip_time) * 1000 
                # Atualizamos o gráfico de Jitter
                JITTER_VAL.set(delta)
            
            last_voip_time = current_time

        # 2. Vídeo (Marca AF41 = 0x88 = 136 decimal)
        elif tos == 136:
            PKT_VIDEO.inc()
            
        # 3. Outros (0x0, 0x28, etc)
        else:
            PKT_OTHER.inc()

if __name__ == '__main__':
    # Iniciar servidor web em background (para o Browser/Prometheus verem)
    start_http_server(HTTP_PORT)
    print(f"Servidor de Métricas ativo em http://localhost:{HTTP_PORT}")
    
    # Iniciar o Sniffer (Loop infinito)
    # store=0 é CRUCIAL para não encher a memória RAM do router
    try:
        sniff(iface=IFACE, prn=process_packet, store=0)
    except KeyboardInterrupt:
        print("Monitorização parada.")
