# TR-069 Speed Test Server (Flashman-style)

Servidor nginx para medição de velocidade em ONTs via TR-069 DownloadDiagnostics.

Compatível com **TECH ACS** e outros ACS que usam arquivos `file_{KB}KB.bin`.

## Requisitos

- Ubuntu 20.04/22.04 ou Debian 10/11 (CentOS/RHEL com yum também)
- Placa de rede gigabit (10 Gbps recomendado para planos > 500 Mbps)
- ~500 MB RAM livres + ~500 MB disco para os arquivos de teste
- Porta **80** liberada no firewall (ou outra via `HTTP_PORT`)

## Instalação rápida (como root)

```bash
curl -fsSL https://cdn.jsdelivr.net/gh/erickbenezar218/techacs-speedtest-server@main/setup-speedtest-server.sh | bash
```

Alternativa (URL fixa por commit):

```bash
curl -fsSL https://raw.githubusercontent.com/erickbenezar218/techacs-speedtest-server/ae64232/setup-speedtest-server.sh | bash
```

Com usuário normal (requer sudo):

```bash
curl -fsSL https://cdn.jsdelivr.net/gh/erickbenezar218/techacs-speedtest-server@main/setup-speedtest-server.sh | sudo bash
```

## Instalação manual

```bash
git clone https://github.com/erickbenezar218/techacs-speedtest-server.git
cd techacs-speedtest-server
sudo bash setup-speedtest-server.sh
```

## Porta customizada

```bash
HTTP_PORT=25752 sudo bash setup-speedtest-server.sh
```

## Verificar

```bash
curl -I http://SEU_IP/measure/tr069/file_64000KB.bin
wget http://SEU_IP/measure/tr069/
```

Deve listar arquivos de `file_512KB.bin` até `file_1920000KB.bin`.

## Configurar no ACS

No **TECH ACS** → **Configurações → Speed Test**:

```
URL base: http://SEU_IP/measure/tr069
```

Arquivo padrão recomendado: `64000` (~62 MB).

## Tamanhos dos arquivos (KB)

512, 1920, 6400, 19200, 32000, 64000, 192000, 320000, 448000, 640000, 1920000

## Variáveis de ambiente

| Variável       | Padrão                          | Descrição                    |
|----------------|---------------------------------|------------------------------|
| `MEASURE_ROOT` | `/etc/nginx/flash-measure-data` | Pasta dos arquivos de teste  |
| `HTTP_PORT`    | `80`                            | Porta HTTP do nginx          |

## Licença

MIT
