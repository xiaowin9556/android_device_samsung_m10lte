# 3. Incompatibilidades e riscos

Gravidade: 🔴 impede o uso, 🟠 função perdida, 🟡 atenção.

## Partições

| | Problema | Tratamento |
|---|---|---|
| 🔴 | VENDOR tem 240 MiB. O vendor do a6lte ocupa ~299 MB | Retirada a cópia do recovery (patch em `build/make`). Na simulação sobraram 9,8 MB |
| 🟡 | SYSTEM tem 2,57 GB. O system do a6lte ocupa ~2,10 GB | Cabe com ~460 MB livres. **GApps completos não cabem**; só um pacote mínimo |
| 🟡 | Se o vendor estourar | Opções, não testadas: vendor em EROFS (o kernel tem o driver, mas o DT precisa mudar) ou o Repartitioner, que apaga tudo |
| 🟡 | Sem partições dinâmicas nem A/B | Suportado pelo LOS como dispositivo legado |

## Kernel e init

| | Problema | Tratamento |
|---|---|---|
| 🔴 | Android 15 exige eBPF; o 3.18 de fábrica não tem | Kernel da comunidade com backport + patches do `common-patches`. O kernel de fábrica **não** serve |
| 🟡 | Kernel 3.18 sem correções de segurança desde 2023 | Sem solução. O nível de patch do Android não reflete o do kernel |
| 🟡 | `fsmgr_flags = "wait,verify"` no DT | Igual ao do a6lte |
| 🟡 | ODM de fábrica é montada em `/odm` com apps da Samsung | Igual ao a6lte. O `init.rc` dela só monta a partição OMR e chama serviços da Samsung que não existem no LOS; não deve impedir o boot (**hipótese**) |

## HALs, Binder e VNDK

| | Problema | Tratamento |
|---|---|---|
| 🟡 | Vendor de fábrica é 32 bits; o LOS usa 64 bits | HALs recompiladas ou blobs de 64 bits da família |
| 🟡 | HALs HIDL antigas (keymaster 3.0, rádio 1.4, câmera 2.x) | Manifesto nível 5 e matriz própria do common |
| 🟡 | O manifesto herdado declara `tetheroffload` sem implementação | Mantido igual ao da build a6lte. Investigar se o tethering travar |
| 🟡 | Gatekeeper e keymaster por software | Chaves sem proteção de hardware |

## Funções

| | Área | Situação |
|---|---|---|
| 🔴/🟠 | **Modem** | RIL do SM-J720F, de 64 bits. Resolve os símbolos, mas **nunca foi testado com o modem da M105M**. É o maior risco funcional. O RIL próprio da M105M (32 bits) tem 7 símbolos ausentes no LOS e exigiria adaptação |
| 🟠 | VoLTE / VoWiFi | O IMS da Samsung não existe em AOSP. **Não espere que funcione.** Chamadas dependem de 2G/3G, em desligamento em algumas operadoras |
| 🟠 | Câmera | HAL da M105M com dependências trocadas. Os símbolos fecham; o funcionamento não está provado |
| 🟠 | SIM único | O aparelho é tratado sempre como dual SIM. O kernel não informa a contagem |
| 🟡 | GPU | Driver Mali r28 da família contra r29 de fábrica |
| 🟡 | Áudio | HAL da M105M. `libaudior7870` e `libalsa7870` são recompiladas da fonte |
| 🟡 | GPS | Binários do A600F; o `gpsd` da M105M é diferente |
| 🟡 | Bluetooth | SCO por I2S segue o A6 (**hipótese**). Afeta voz em fone Bluetooth |
| 🟠 | Netflix HD, bancos, Google Pay | Provável Widevine L3 e bootloader aberto (**hipótese**) |

## SELinux

O kernel de fábrica recebe `androidboot.selinux=permissive` no cabeçalho. A política vem do common, mais
duas regras locais. Falta uma rodada de coleta de `avc: denied` no aparelho.

## Inicialização, AVB e Knox

- Desbloquear o bootloader **apaga os dados** e queima o Knox (0x1) de forma irreversível.
- O ramdisk é cabeçalho v0 + DTBH da Samsung. `mkbootimg` comum gera uma imagem que não inicia.
- `/data` do One UI usa FDE: é preciso formatar ao trocar de ROM. No LOS, **`/data` fica sem criptografia**.
