# 📡 Projeto QoS e Mecanismos de Controlo de Tráfego em Redes IP

Este repositório contém os artefactos desenvolvidos no âmbito do trabalho **TP4 – Estudo de QoS e Mecanismos de Controlo de Tráfego**, realizado para a unidade curricular *Qualidade de Serviço na Internet* (UMINHO 2025).

O objetivo central do projeto é avaliar o comportamento de diferentes mecanismos de controlo de tráfego e políticas de QoS, aplicando classificadores, policiamento, agendamento e firewall a nível de rede.

---

## 📁 Estrutura do Repositório

| Diretório/Ficheiro | Descrição |
|------------------|-----------|
| `vnf_firewall.sh` | VNF Firewall (política default-deny, rate-limit ICMP, bloqueios e NOTRACK) |
| `vnf_policing.sh` | Policiamento de tráfego ICMP com limites configuráveis |
| `vnf_sheduling.sh` | Script de scheduling/agendamento de pacotes |
| `vnf_monitor_probe.py` | Sistema de monitorização com NetfilterQueue (captura e análise de pacotes) |
| `vnf_classificacao/` | Classificador ML + script de classificação de pacotes |
| `python-netfilterqueue/` | Biblioteca necessária para manipulação de pacotes em tempo real |
| `cython-0.29.36/` | Dependência utilizada no processamento Python |
| `scapy-*.whl` | Pacote Scapy para manipulação de pacotes IP |
| `prometheus_client-*.whl` | Exportação de métricas para monitorização |
| `Relatorio_TP4.tex` | Documento LaTeX completo do trabalho acadêmico |

---

## 🔥 VNFs Implementadas

### 🔒 Firewall (`vnf_firewall.sh`)
- Política **DROP por omissão**
- Bloqueio de hosts específicos
- Rate-limit ICMP com `--limit`
- Controlo NOTRACK para reduzir overhead
- Logs de execução automáticos

### ⚖ Policing VNF (`vnf_policing.sh`)
- Limitação de tráfego ICMP
- Gerido pela framework `iptables + xt_limit`

### 🧠 Classificação ML (`vnf_classificacao/`)
- Classificador Python com captura de tráfego
- Possível ligação a monitoramento/alerta

### 📊 Monitoramento (`vnf_monitor_probe.py`)
- Captura de pacotes via `NetfilterQueue`
- Geração de métricas, ideal para dashboards

### ⏱ Scheduling (`vnf_sheduling.sh`)
- Gestão de pacotes baseada em priorização
- Complemento ao policing e firewall

---

## 🧪 Como Executar

```bash
chmod +x *.sh
sudo ./vnf_firewall.sh
sudo ./vnf_policing.sh
sudo ./vnf_sheduling.sh
sudo python3 vnf_monitor_probe.py
