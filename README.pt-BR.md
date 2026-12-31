# Host de Futebol 3D

[Español](README.md) · [English](README.en.md) · **Português (Brasil)**

Mantém uma sala de **Futebol 3D** do [PdP HaxApp](https://github.com/Luis8a3010/PdP-HaxApp) aberta 24 horas em um servidor Linux, sem deixar um PC ligado.

- Um único arquivo de cerca de 8 MB, sem dependências.
- O servidor só conduz a partida; cada jogador a desenha no próprio PC, com o motor normal ou com o Unreal.
- Entra-se com o [PdP HaxApp 1.5.3](https://github.com/Luis8a3010/PdP-HaxApp/releases/latest). Pelo site do HaxBall não é possível.

Os comandos e as mensagens do programa estão em espanhol; este guia explica cada um.

**Conteúdo:** [Requisitos](#requisitos) · [1. Contratar a VPS](#1-contratar-a-vps) · [2. Abrir a porta](#2-abrir-a-porta) · [3. Instalar](#3-instalar) · [4. Configurar a sala](#4-configurar-a-sala) · [5. Abrir a sala](#5-abrir-a-sala) · [Uso diário](#uso-diário) · [Atualizar](#atualizar) · [Problemas](#problemas) · [Desinstalar](#desinstalar)

## Requisitos

| | |
|---|---|
| **Servidor** | VPS com 1 núcleo e 512 MB de memória. O plano mais barato basta |
| **Processador** | x86 de 64 bits (Intel ou AMD). Planos ARM não servem |
| **Sistema** | Ubuntu 22.04 ou 24.04, ou Debian 12 |
| **Rede** | IP público e uma porta UDP aberta: a 47000 |
| **Localização** | A mais próxima de quem vai jogar: o ping de todos depende dela |

## 1. Contratar a VPS

Ao criar o servidor, escolha **Ubuntu 24.04**, arquitetura **x86** e a região mais próxima. O provedor fornece um **IP** e uma senha de `root` (ou pede uma chave SSH). Nos passos seguintes, troque `IP` pelo seu.

## 2. Abrir a porta

Muitos provedores têm um firewall próprio no painel web, além do que existe no servidor. Se o seu tiver, adicione uma regra de entrada:

| Protocolo | Porta | Origem |
|---|---|---|
| UDP | 47000 | Qualquer (`0.0.0.0/0`) |

Costuma se chamar *Firewall*, *Security Group* ou *Security List*. Não feche a porta 22 TCP: é a que você usa para entrar.

## 3. Instalar

No seu PC, abra o PowerShell e entre no servidor:

```powershell
ssh root@IP
```

Na primeira vez ele pergunta se você confia no servidor: digite `yes`. Ao digitar a senha nada aparece na tela; é normal. Se o provedor der outro usuário, por exemplo `ubuntu`, use `ubuntu@IP`.

Já dentro, copie e cole:

```bash
curl -fLO https://github.com/Luis8a3010/PdP-HaxApp-Host/releases/latest/download/host-futbol3d-linux-x64.tar.gz
tar xzf host-futbol3d-linux-x64.tar.gz
cd host-futbol3d
sudo bash instalar.sh
```

O instalador copia o programa para `/opt/sala`, cria um usuário sem privilégios para executá-lo, registra o serviço e abre a porta no `ufw` se estiver ativo.

## 4. Configurar a sala

```bash
sala ajustes
```

| Ajuste | Para que serve |
|---|---|
| `NOMBRE` | Nome da sala |
| `CLAVE` | Senha para entrar. Vazia, entra quem tiver o link |
| `ADMIN` | Chave de administrador. Recomenda-se definir uma longa |
| `PLAZAS` | Quantas pessoas cabem |
| `ARBITRO` | Árbitro: `paciente`, `normal` ou `estricto` (rigoroso) |
| `ENTRADA` | `si` para as equipes entrarem em campo antes de cada partida, `no` para pular |
| `PUERTO` | Porta UDP. Se mudar, abra também a nova |

Valores com espaços vão entre aspas. Nas senhas, use só letras e números. Deixe `TOKEN` como está: o próximo passo o preenche. Salve com **Ctrl + O**, **Enter**, e saia com **Ctrl + X**.

## 5. Abrir a sala

```bash
sala abrir
```

1. Ele pede um token. Obtenha em <https://www.haxball.com/headlesstoken>, resolvendo o captcha. Expira em poucos minutos, então use logo.
2. Cole (clique direito no PowerShell) e pressione **Enter**.
3. Aparece o link da sala. Compartilhe.

Cada jogador entra pelo aplicativo, em **Jogar → Por link**. A sala continua aberta mesmo depois de fechar o PowerShell.

### Ser administrador

Com `ADMIN` definida, escreva no chat da sala `!admin` e a sua chave. Ninguém mais vê essa mensagem. Sem `ADMIN`, manda a primeira pessoa que entrar.

O administrador distribui as equipes, inicia as partidas e escolhe os goleiros pelo aplicativo. «Servidor» aparece como espectador e não ocupa vaga.

## Uso diário

| Comando | O que faz |
|---|---|
| `sala abrir` | Abre a sala com um token novo |
| `sala enlace` | Mostra o link de novo |
| `sala cerrar` | Fecha a sala |
| `sala estado` | Diz se está aberta |
| `sala registro` | Mostra quem entra, os gols e os avisos. Saia com **Ctrl + C** |
| `sala ajustes` | Muda a configuração |

O HaxBall exige um token novo cada vez que uma sala é aberta. Se a VPS reiniciar, use `sala abrir` outra vez; o link muda.

## Atualizar

A sala e o aplicativo precisam ser de versões compatíveis. Quando sair uma nova, repita o [passo 3](#3-instalar) e use `sala abrir`. Os ajustes são mantidos.

## Problemas

| O que acontece | O que fazer |
|---|---|
| Pede captcha ou fecha ao abrir | O token expirou ou já foi usado. Obtenha outro |
| Não se chega ao anfitrião ao entrar | A porta UDP está fechada. Revise o [passo 2](#2-abrir-a-porta) |
| Na Oracle Cloud ninguém consegue entrar | As imagens de Ubuntu deles bloqueiam as portas por dentro. Execute `sudo iptables -I INPUT -p udp --dport 47000 -j ACCEPT` |
| Avisa que a sala usa outra versão | Atualize o aplicativo ou a sala, para que sejam a mesma |
| `Exec format error` | O servidor é ARM. É preciso um x86 |
| Ping alto para todos | O servidor está longe. Escolha uma região mais próxima |
| Qualquer outra coisa | `sala registro` mostra o motivo |

## Desinstalar

```bash
sala cerrar
sudo rm -rf /opt/sala /usr/local/bin/sala /etc/systemd/system/sala.service
sudo userdel sala
sudo systemctl daemon-reload
```

Também apaga os ajustes.

## Segurança

- `sala.env` guarda o token e as chaves, e só o `root` pode lê-lo. Não o compartilhe nem o envie a lugar nenhum.
- O programa roda com um usuário próprio, sem permissões de administrador e sem poder modificar o servidor.
- Quem joga pode ver o IP da VPS, como em qualquer sala do HaxBall.
- Mantenha o servidor atualizado: `sudo apt update && sudo apt upgrade`.

---

O Futebol 3D é de código fechado: este repositório contém o instalador e a documentação, não o código-fonte. Problemas podem ser comunicados em [Issues](../../issues), sem incluir o token nem as chaves. Projeto não oficial, sem relação com o HaxBall nem com seu autor. As licenças de terceiros estão em `LICENSES.txt`, dentro do download.
