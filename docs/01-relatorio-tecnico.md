# 1. Relatório técnico

Data da pesquisa: 28/12/2026. **[C]** = confirmado por mim nos arquivos. **[F]** = afirmado
por terceiros, não testado. **[H]** = hipótese.

## 1.1 Conclusões

- **[C]** O codinome da SM-M105M é **`m10lte`** (produto `m10lteub`), não `m10`. Por isso os
  diretórios são `device/samsung/m10lte` e `vendor/samsung/m10lte`. O build do Android
  usa esse nome, e os pacotes OTA o conferem no aparelho.
- **[C]** Não encontrei LineageOS oficial nem árvore pública específica da SM-M105M.
- **[C]** Existe LineageOS 22.2 não oficial para irmãos do mesmo SoC (A6, A3 2017, J5 2017).
  Usei a do A6 (`a6lte`) como modelo.
- **[C]** O maior bloqueio é o tamanho da partição VENDOR (240 MiB). Está resolvido no papel,
  com folga de cerca de 10 MB.

## 1.2 Firmware oficial

| Campo | Valor (lido do próprio firmware) |
|---|---|
| Modelo / codinome | SM-M105M / m10lte (m10lteub) |
| Build (AP) | **M105MUBSACWB1** |
| CSC | M105MOWOACWB1 (OWO; contém ARO, CHO, GTO, MXO, ZTO) |
| Modem (CP) | M105MUBSACWB1 |
| Bootloader | M105MUBSACWB1, binário 10 (letra "A") |
| Android / patch | 10 (QP1A.190711.020) / fevereiro de 2023 |
| Compilado em | 09/02/2023 |
| Fingerprint | `samsung/m10lteub/m10lte:10/QP1A.190711.020/M105MUBSACWB1:user/release-keys` |
| Arquivo | `SM-M105M_M105MUBSACWB1_M105MOWOACWB1.zip`, 2.502.684.066 bytes |
| SHA-1 | `d78f6577313692c83607a0ac6a9d61a6410ef4e0` (conferido) |
| MD5 | `a859499f3bc8d3363eb1c4635113555e` (conferido) |
| Link | https://archive.org/details/fwatlas-samsung-sm-m105m-m105mubsacwb1 |

É a versão mais nova que achei para o Brasil (ZTO). **[F]** Sites de firmware listam uma mais
nova só para o México: **M105MUBUACWC2** (MXO, março/2023):
[firmwarefile](https://firmwarefile.com/samsung-sm-m105m-ds),
[samfw](https://samfw.com/firmware/SM-M105M),
[samfrew](https://samfrew.com/firmware/model/SM-M105M/upload/Desc/0/10). Não consegui baixá-la:
o samfw e o servidor da Samsung responderam 403.

**Rollback:** com binário 10 no aparelho, firmwares de binário menor são recusados pelo bootloader.

Para extrair: descompacte o zip, `tar xf AP_*.tar.md5`, `lz4 -d vendor.img.lz4`,
`simg2img vendor.img vendor.raw` e monte `vendor.raw` como somente leitura.

## 1.3 Partições (PIT `M10LTE_SWA_OPEN`) [C]

| Partição | Bytes | Partição | Bytes |
|---|---|---|---|
| BOOT | 33.554.432 | SYSTEM | 2.566.914.048 |
| RECOVERY | 39.845.888 | VENDOR | 251.658.240 |
| CACHE | 92.274.688 | ODM | 218.103.808 |
| HIDDEN | 53.477.376 | USERDATA | restante |

Sem partições dinâmicas, sem A/B, sem VBMETA separada.

## 1.4 A SM-M105M é igual às outras variantes?

Não presumi: comparei com o firmware da SM-M105G (M105GDXSACWA1).

| Item | Resultado |
|---|---|
| Device tree (`dt.img`) | idêntico byte a byte |
| Configuração do kernel (4.879 linhas) | idêntica |
| Ramdisk do boot | idêntico |
| Sensores, câmera, Wi-Fi, Bluetooth, áudio | idênticos |
| **RIL, GPS (`gpsd`, HAL), `mtu-conf.xml`, efeitos `libmyspace`/`libswdap`** | **diferentes** |

Portanto kernel e recovery de M105G valem para a M105M; **modem e GPS, não**. Não comparei M105F
nem M105Y arquivo por arquivo.

Hardware da M105M: sem impressão digital, NFC, giroscópio, bússola, sensor de luz ou contador de
passos. Wi-Fi só 2,4 GHz (BCM43436L). Câmeras S5K3L2 (traseira) e S5K5E9 (frontal). Áudio COD3026 +
TFA9896. Touch `sec_incell_ts`.

## 1.5 Repositórios

| Repositório | Licença | O que serve | O que não serve |
|---|---|---|---|
| [samsungexynos7870/…universal7870-common](https://github.com/samsungexynos7870/android_device_samsung_universal7870-common) `lineage-22.2` | Apache-2.0 | base da ROM | tamanhos de partição |
| [samsungexynos7870/…a6lte](https://github.com/samsungexynos7870/android_device_samsung_a6lte) | Apache-2.0 / BSD | modelo desta árvore | digital, NFC, FM, Wi-Fi 5 GHz, amplificador cs35l40 |
| [samsungexynos7870/…kernel](https://github.com/samsungexynos7870/android_kernel_samsung_exynos7870) `lineage-22.2` | GPL-2.0 | kernel com eBPF; tem DTS do M10 | defconfig do M10 (refeito em patch) |
| [samsungexynos7870/…vendor-common](https://github.com/samsungexynos7870/android_vendor_samsung_universal7870-common) | proprietário | GPU, DRM, áudio `sec_tfa` (é o da M105M) | RIL é do SM-J720F |
| [slsi-linaro_exynos7870](https://github.com/samsungexynos7870/android_hardware_samsung_slsi-linaro_exynos7870) | Apache-2.0 | HALs em código aberto | câmera: não conhece o S5K5E9 |
| [Exynos7870-Revived-Beta/…m10lte](https://github.com/Exynos7870-Revived-Beta/android_device_samsung_m10lte) | Apache-2.0 | referência; kernel do TWRP | ver abaixo |
| [Repartitioner](https://github.com/Exynos7870-Revived-Beta/Exynos7870-Repartitioner) | Apache-2.0 | plano alternativo de partições | apaga todos os dados |
| [a6lte LOS 22.2 (OTA)](https://github.com/Exynos7870-labs/lineage_release/releases/tag/a6lte-22_R1) | mista | imagem real usada nas validações | não instalar no M10 |

A árvore `m10lte` da Revived-Beta é a mais próxima, mas tem dados do J6: só reconhece bootloader
`J600*`, densidade 280 (certo: 320), recorte de tela, bateria de 3000 mAh (certo: 3300 nominal, 3400 típica) e blob de
sensores diferente do de fábrica, sem o sensor de grip.

Árvores mais antigas, só consultadas: AndVer2 (18.1), AndVer9 e youssefnone (17.1), JamalNiga,
batuhantrkgl, physwizz (TWRP 11). Várias trazem tamanhos de partição errados. XDA:
[crDroid Q para M105G/F](https://xdaforums.com/t/crdroid-q-10-for-sm-m105g-sm-m105f.4548889/),
[TWRP m10lte não testado](https://xdaforums.com/t/recovery-3-7-0-teamwin-recovery-project-twrp-for-m10lte-untested.4622165/).
