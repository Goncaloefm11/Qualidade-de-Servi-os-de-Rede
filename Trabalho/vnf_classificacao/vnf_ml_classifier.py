#!/usr/bin/env python3
from netfilterqueue import NetfilterQueue

# --- Configuração ---
PACKETS_TO_ANALYZE = 5
flow_stats = {} 
flow_decisions = {}

def get_flow_id(packet):
    pkt = packet.get_payload()
    return hash(pkt[12:20])

def classify_and_mark(packet):
    try:
        flow_id = get_flow_id(packet)
        
        # Já recebemos este fluxo antes, já o conhecemmos
        #if flow_id in flow_decisions:
            #mark = flow_decisions[flow_id]
           # packet.set_mark(mark) # Aplica a marca
           # packet.accept()       # Deixa passar
           # return

        # A analisar os pacotes
        pkt_len = packet.get_payload_len()
        
        if flow_id not in flow_stats:
            flow_stats[flow_id] = []
            
        flow_stats[flow_id].append(pkt_len)

        # Se já tivermos os 5 pacotes analisados
        if len(flow_stats[flow_id]) >= PACKETS_TO_ANALYZE:
            avg_size = sum(flow_stats[flow_id]) / len(flow_stats[flow_id])
            
            mark = 0
            
            # Lógica ML Simplificada
            if avg_size < 300:
                mark = 10
                print(f"[ML] VoIP (Size: {avg_size:.0f}) -> Marca 10")
            elif avg_size > 800:
                mark = 20
                print(f"[ML] Streaming de Video (Size: {avg_size:.0f}) -> Marca 20")
            else:
                print(f"[ML] Best Effort -> Marca 0")

            # Guardar a decisão para os próximos pacotes
            flow_decisions[flow_id] = mark
            
            # Limpar memória temporária
            del flow_stats[flow_id]
            
            packet.set_mark(mark)

        packet.accept()

    except Exception:
        packet.accept()

# Iniciar
print("--- VNF DE CLASSIFICAÇÃO INICIADA ---")
nfqueue = NetfilterQueue()
nfqueue.bind(0, classify_and_mark)
try:
    nfqueue.run()
except KeyboardInterrupt:
    pass
