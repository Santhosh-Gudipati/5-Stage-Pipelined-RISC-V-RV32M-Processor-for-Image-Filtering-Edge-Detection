# Documentation/comment audit

Production is 256×256 grayscale, 65536 bytes per image, three 64 KiB banks,
32 KiB IMEM/DMEM, RV32IM and streaming 65802-cycle frames. The root/integrated
READMEs, contract internal ports, driver/firmware/architecture/testing guides,
contributions, board acceptance, change logs and copied-code/unchanged-file
reports now describe this delivery. WIDTH/HEIGHT and software-image RAM comments
were corrected. Scalar MAC/neighbor primitives are explicitly marked legacy reuse.

The old copied full-code listing was replaced with direct source pointers.
The original archived report data are retained and explicitly scoped; no old
resource/timing/board result is presented as verification of new RTL.

| Retained reference | Why it remains valid |
|---|---|
| `standalone/**` 64×64, 4096-byte frames, tap schedules | Legacy independent packages; every package README and the standalone index identify this scope |
| `image_buffer`/`frame_controller` legacy defaults | Reusable defaults; production fabric explicitly selects 16-bit addresses/8-bit coordinates |
| `generate_frames.py` source image and `filter_oracle.py` default | Legacy seed/default intentionally retained; production passes width/height 256 |
| `tb_cpu` 64 KiB model / page tests / 4096-byte stack | Unrelated memory/test/page sizes; production DMEM bounds separately verified |
| `MUL_UPGRADE.md`, old patches/manifests, `reports/upgrade` | Historical earlier upgrade, explicitly labeled; not current preservation claims |
| 776232 and 12-clock schedule in comparison docs | Uploaded baseline, explicitly compared against streaming 65802 |
| `host/sim_endpoint.py` 46632 placeholder timing | Historical arbitrary protocol-test values, labeled as unmeasured |
| Imported `reports/vivado`, `reports/xsim`, `results`, `output_256` | Prior runs from the upload; not current synthesis/board evidence |

`scripts/audit_documentation.py` checks required current guides and obsolete
claims/ports, and writes `reports/streaming/legacy_reference_inventory.json`
with every relevant text match, line and scope classification. This inventory
supports review; it does not replace reading technical claims in context. No
blanket replacement of 64/4096 or data files is performed.
