# Acelerador de Population Count (8 bits) em VHDL — Arquitetura RTL

![VHDL CI](https://github.com/Lucas-Kersting/vhdl-rtl-popcount-8bit/actions/workflows/vhdl-ci.yml/badge.svg)

Acelerador de hardware desenvolvido em **VHDL** para calcular o **Population Count** (Peso de Hamming — quantidade de bits `'1'`) de um vetor de entrada de 8 bits (`i_X[7:0]`). O circuito foi projetado seguindo a metodologia **RTL** (separação entre Bloco de Controle e Bloco Operativo), sintetizado e validado em uma FPGA **Intel Cyclone V (`5CSEMA5F31C6` / Terasic DE1-SoC)**.

---


## O que é Population Count (*Popcount*)?

* **Popcount (*Population Count* / Peso de Hamming):** Operação que conta quantos bits iguais a `'1'` existem em uma palavra binária (por exemplo, para a entrada `10110110`, o resultado é `5`). É uma primitiva fundamental em hardware para aplicações de criptografia, códigos corretores de erro (ECC), visão computacional e processamento digital de sinais.
* **Hamming Weight (*Peso de Hamming*):** Termo matemático e da teoria da informação que define o número de símbolos diferentes de zero em uma sequência — no contexto binário, corresponde exatamente à quantidade de bits `'1'` presentes na palavra, sendo também usado para calcular a distância de Hamming entre dois vetores (`HW(A ⊕ B)`).

---

## Visão Geral da Arquitetura

O sistema é particionado em dois blocos hierárquicos instanciados dentro da entidade de topo `popcount_top`:

* **Unidade de Controle (`popcount_control`):** Máquina de Estados Finitos (FSM) de 8 estados (`s_S0` a `s_S7`) com reset assíncrono ativo em nível alto (`i_RST`), responsável pelo protocolo de sincronização (*handshake* `i_GO` / `o_RDY`) e pelo acionamento dos sinais de controle do datapath (`o_X_SEL`, `o_X_ENA`, `o_CONT_SEL`, `o_CONT_ENA`, `o_D_LD`).
* **Bloco Operativo / Datapath (`popcount_datapath`):** Bloco estrutural modular composto por 8 componentes de hardware dedicados que deslocam a palavra de entrada bit a bit para a direita, inspecionam o bit menos significativo (`o_X_LSB`), verificam a condição de parada (`o_X_EQ_0`) e incrementam um acumulador de 4 bits (`o_D[3:0]`).

### Sinais de Interface

| Sinal | Direção | Largura | Descrição |
| :--- | :---: | :---: | :--- |
| `i_CLK` | Entrada | 1 bit | Clock do sistema (50 MHz na placa DE1-SoC) |
| `i_RST` | Entrada | 1 bit | Reset assíncrono ativo em nível alto (`'1'` reinicia a FSM e os registradores) |
| `i_GO` | Entrada | 1 bit | Gatilho de início de execução (`'1'` inicia a contagem de bits) |
| `i_X` | Entrada | 8 bits | Byte de dados de entrada a ser avaliado |
| `o_D` | Saída | 4 bits | Quantidade calculada de bits `'1'` (`0` a `8`) |
| `o_RDY` | Saída | 1 bit | Sinal de status (`'1'` quando ocioso/concluído, `'0'` enquanto processa) |

---

## Estrutura do Repositório

* `src/` — 11 arquivos modulares de design VHDL sintetizável (`popcount_top.vhd`, `popcount_control.vhd`, `popcount_datapath.vhd`, `mux2x1_8bits.vhd`, `reg_8bit.vhd`, `shifter_8bit.vhd`, `compEq_8bit.vhd`, `lsb_1bit.vhd`, `adder_inc_4bit.vhd`, `mux2x1_4bit.vhd`, `reg_4bit.vhd`)
* `tb/` — Testbench autoverificável (`testbench.vhd`) com asserções automatizadas (`assert`)
* `docs/` — Capturas do Quartus Prime RTL Viewer (`rtl_viewer.png`, `rtl_datapath.png`, `rtl_control.png`), State Machine Viewer (`fsm_viewer.png`, `fsm_table.png`) e forma de onda do ModelSim (`waveform_modelsim.png`)
* `.github/workflows/` — Pipeline de Integração Contínua (GitHub Actions) que compila e simula o circuito automaticamente com GHDL a cada *push* ou *Pull Request*

---

## Síntese e Utilização de Recursos

Sintetizado no **Intel Quartus Prime 20.1 Lite Edition** para o dispositivo **Cyclone V `5CSEMA5F31C6`** com zero erros e zero *latches* inferidos:

* **Total de Células Lógicas:** 27
* **Total de Registradores (Flip-Flops):** 24 (`8` do registrador de deslocamento + `4` do contador + `4` da saída + `8` flip-flops *one-hot* da FSM)
* **Pinos de I/O Utilizados:** 16 (`11` entradas, `5` saídas)

### Diagramas RTL e Máquina de Estados (Quartus Prime)

#### Interconexão RTL de Topo (`popcount_top`)
![Top-Level RTL Viewer](docs/rtl_viewer.png)

#### Arquitetura Interna do Datapath e Unidade de Controle
![Datapath RTL](docs/rtl_datapath.png)
![Control Unit RTL](docs/rtl_control.png)

#### Máquina de Estados Finitos (`s_S0` – `s_S7`)
![State Machine Diagram](docs/fsm_viewer.png)
![State Transition Table](docs/fsm_table.png)

---

## Verificação Funcional e Integração Contínua (CI)

O testbench autoverificável (`tb/testbench.vhd`) valida o comportamento do reset, as transições síncronas de estado, o *handshake* (`i_GO` / `o_RDY`) e checagens automáticas via `assert`:

1. **Vetor de Teste 1 (`i_X = 10110110` / `0xB6`):** Conta 5 bits em nível alto e apresenta `o_D = 0101` (`5`).
2. **Vetor de Teste 2 (`i_X = 01101010` / `0x6A`):** Mantém o resultado anterior durante o processamento, atualiza para `o_D = 0100` (`4`) ao concluir e ativa `o_RDY = '1'` após `i_GO` retornar a zero.

![ModelSim Simulation Waveform](docs/waveform_modelsim.png)

### Como Rodar a Simulação Localmente (ModelSim)

Abra o ModelSim na raiz do repositório e execute no console **Transcript**:

```tcl
vlib work
vcom -2008 src/mux2x1_8bits.vhd src/reg_8bit.vhd src/shifter_8bit.vhd src/compEq_8bit.vhd src/lsb_1bit.vhd src/adder_inc_4bit.vhd src/mux2x1_4bit.vhd src/reg_4bit.vhd src/popcount_datapath.vhd src/popcount_control.vhd src/popcount_top.vhd tb/testbench.vhd
vsim testbench
add wave *
run 90ns
