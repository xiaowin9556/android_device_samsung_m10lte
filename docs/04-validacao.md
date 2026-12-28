# 4. Validação

**Nada foi iniciado em um aparelho real.** Compilar ou passar nestes testes não prova que
funciona.

## 4.1 O que foi testado

| # | Teste | Resultado |
|---|---|---|
| 1 | SHA-1 e MD5 do firmware M105MUBSACWB1 | ✅ conferem |
| 2 | `dt.img`, kernel config e ramdisk da M105M contra M105G | ✅ idênticos |
| 3 | `samsung_bootimg.py` desmonta e remonta o boot de fábrica | ✅ DTBH idêntico. O cabeçalho difere em 2 bytes (`second_addr`, sem uso) e o rodapé de 528 bytes, possivelmente uma assinatura, não é reproduzível |
| 4 | Kernel do LOS 22.2 (Image + DTBs) com os patches | ✅ compila (GCC 4.9) |
| 5 | Os 5 DTBs compilados contra os de fábrica | ✅ mesmo conteúdo (ignorando `phandle`) |
| 6 | `patches/apply.sh` | ✅ aplica, e a segunda execução não muda nada |
| 7 | Makefiles expandidos com GNU make e o common real | ✅ sem arquivo ausente nem destino duplicado |
| 8 | `extract-files.sh` com o firmware real | ✅ 20 arquivos; só os 3 de câmera mudam de dependência |
| 9 | Símbolos dos 7 blobs `.so` contra bibliotecas reais do LOS 22.2 | ✅ zero pendências |
| 10 | Áudio da M105M contra o LOS 22.2 | ✅ com ressalva: 26 símbolos vêm de libs compiladas da fonte; conferi os nomes no código |
| 11 | RIL da família contra o LOS 22.2 | ✅ símbolos fecham (não prova que fala com o modem) |
| 12 | Tamanho do vendor: simulação em ext4 de 240 MiB | ✅ 9,8 MB livres, só com o patch do recovery |
| 13 | Tamanho do system: medido na build a6lte | ✅ ~2,10 GB de 2,57 GB |
| 14 | Overlay contra o `framework-res.apk` do LOS 22.2 | ✅ 14 recursos, todos existem |
| 15 | `init_m10lte.cpp`, XML, JSON, shell | ✅ sintaxe |
| 16 | Validador: imagens M105M | ✅ aceita |
| 17 | Validador: imagens do a6lte | ✅ rejeita |
| 18 | TWRP 12.1: `recoveryimage` | ✅ compila; 28,6 MB de 39,8 MB |
| 19 | TWRP: `dt.img` contra o do recovery de fábrica | ✅ idêntico byte a byte |
| 20 | TWRP: ramdisk aberto e conferido | ✅ fstab, init, adbd, MTP no kernel, ferramentas f2fs/ext4/exFAT presentes. Só `keystore_cli_v2`, sem uso aqui, tem bibliotecas ausentes |

## 4.2 O que NÃO foi testado

- **Build completa do LineageOS.** Precisa de ~300 GB; este ambiente tinha menos de 20 GB livres. Podem
  aparecer erros de Soong, SELinux (`neverallow`) ou VINTF.
- Tudo que depende do aparelho: boot, tela, touch, modem, câmera, áudio, Wi-Fi, consumo.

Defeitos que os testes acharam e já foram corrigidos:

| Defeito | Correção |
|---|---|
| Vendor não cabia na partição | patch em `build/make` |
| `libhwjpeg` do LOS sem `ExynosJpegEncoder::setOutBuf(int,int,int)`: a câmera não carregaria | `libhwjpeg` da M105M com outro nome |
| HAL de câmera em código aberto não conhece o S5K5E9 | HAL da M105M |
| Kernel não compilava com `O=` | patch 0001 |
| TWRP: kernel permitia CPU a 343 MHz; a de fábrica para em 546 | patch de DTS |
| TWRP: o `init.rc` padrão trocava os IDs USB pelos do Google | IDs gravados a cada troca de modo |
| TWRP: `Can't read seed configuration` ao juntar a config | regra em `build/tasks/dt_image.mk` |

## 4.3 Validar uma imagem para a SM-M105M

`tools/validate_m105m.py` só lê arquivos; nunca grava nada.

```bash
python3 tools/validate_m105m.py boot|recovery|system|vendor <imagem raw>
```

Confere tamanho contra o PIT, endereços do cabeçalho, DTBH v2, IDs de chip/placa, cobertura de todas as
revisões de hardware, modelo no device tree e codinome. Qualquer `FAIL` = **não grave**.

**O validador não distingue M105M de M105G/F**, porque o hardware descrito é o mesmo.

## 4.4 Validar os blobs após uma build completa

```bash
O=out/target/product/m10lte
python3 tools/elfdeps.py $O/vendor/lib/libexynoscamera*.so $O/vendor/lib/hw/camera.vendor.exynos7870.so \
  $O/vendor/lib/hw/{sensors.universal7870,audio.primary.exynos7870}.so \
  -d $O/vendor/lib -d $O/system/lib -d $O/system/lib/bootstrap \
  -d $O/apex/com.android.runtime/lib/bionic
```

## 4.5 Roteiro no aparelho

Só com sua decisão explícita, sabendo que desbloquear **apaga tudo e queima o Knox**. Tenha antes o
firmware completo e o Odin prontos para voltar.

1. Confirme em *Sobre o telefone*: modelo SM-M105M e bootloader com binário 10.
2. TWRP: teste tela, touch, ADB, MTP, microSD. Pare aqui se algo falhar.
3. **Faça backup de EFS, CPEFS, BOOT, RECOVERY, SYSTEM, VENDOR e copie para o PC.** EFS guarda o IMEI.
4. LOS: primeiro boot até a tela inicial. Se travar, reinicie no recovery e colete
   `/proc/last_kmsg` ou `/sys/fs/pstore`.
5. Colete `adb logcat -b all`, `dmesg`, `adb shell lshal`, `adb shell dumpsys SurfaceFlinger`.
6. Nesta ordem: IMEI e chamada nos dois chips, dados, Wi-Fi, Bluetooth, alto-falante e microfone, câmeras,
   sensores, GPS, suspensão durante a noite.
7. Só depois trate SELinux: `adb shell getenforce` e `dmesg | grep avc`.
