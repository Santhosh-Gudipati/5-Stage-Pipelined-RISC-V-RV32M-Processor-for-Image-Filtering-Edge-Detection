# Retained legacy subsystem fixtures

These five owner packages preserve earlier independent test environments,
generally 64×64 images and external contract v1.0. They are not current production
sources and must not be mixed with the integrated streaming controller/datapath,
256×256 firmware or host. Their old 4096-byte images, tap schedules, timing reports
and copied comments are valid only within these legacy packages. The original
stored image here is an intentional fixture input for the integrated generator.
The Santhosh multiplier was already synchronized to one-cycle MUL before this
upload; the current task does not change it.

The current system is `../integrated/`; its documentation and tests take priority
for production. Package READMEs below retain their historical commands only.
