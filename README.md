# Device tree LineageOS 22.2 — Samsung Galaxy M10 SM-M105M (`m10lte`)

> **Estado: nunca iniciada em aparelho e nunca compilada por inteiro.** Foi
> verificada peça por peça contra o firmware M105MUBSACWB1 e contra uma imagem
> LineageOS 22.2 publicada do a6lte. Veja `docs/04-validacao.md`.

| | |
|---|---|
| Codinome | `m10lte` (`ro.product.vendor.device` do firmware; produto `m10lteub`) |
| SoC / kernel | Exynos 7870, 3.18.140 arm64 |
| Base | `device/samsung/universal7870-common`, branch `lineage-22.2` |
| Modelo coberto | só SM-M105M. Outras variantes geram um aviso no log do init |

## Uso

1. `repo init -u https://github.com/LineageOS/android.git -b lineage-22.2 --git-lfs`
2. Copie `manifests/m10lte.xml` para `.repo/local_manifests/` e rode `repo sync`.
3. Coloque esta árvore em `device/samsung/m10lte`.
4. Rode `device/samsung/m10lte/patches/apply.sh` na raiz. **Obrigatório.**
5. Gere o vendor: `./extract-files.sh <pasta que contém vendor/ do firmware M105M>`.
6. `source build/envsetup.sh && breakfast m10lte && mka bacon`

## Patches em outros projetos

| Projeto | Por quê |
|---|---|
| `build/make` | O LineageOS embute uma cópia do recovery (~33 MB) no vendor; sem isso a imagem não cabe nos 240 MiB da M105M |
| `kernel` 0001 | O firmware do touch (`.ihex`) não compila com `O=`, o modo que o Android usa |
| `kernel` 0002 | O defconfig original do M10 não gera nenhum DTB do M10 e não tem eBPF |
| `kernel` 0003 | Volta a frequência mínima da CPU para a de fábrica (546 MHz) |

## Origem e licença

Derivada de
[`android_device_samsung_a6lte`](https://github.com/samsungexynos7870/android_device_samsung_a6lte)
(Apache-2.0; `init/` BSD-3-Clause), com os valores trocados pelos do firmware
SM-M105M. Os `.conf` de Wi-Fi vêm do firmware. Os patches de kernel são GPL-2.0.
