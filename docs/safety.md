# Safety notes

These tests push the memory system to its limits on purpose. Read this before running them.

## Use a dedicated board and SD card

* Run the suite on a board that is not doing anything else. Tests lock the memory clock,
  fill most of RAM, suspend the system, and in the boot tests cut power.
* Keep a backup image of the SD card. Repeated hard power cuts (BT-01, BT-02, BT-04) can
  corrupt the file system. Run `sync` before every manual power cut and consider a spare card.
* Results are written to `results/` on the SD card. Copy them off after each run.

## Power and cooling

* Use the 5 V / 4 A barrel-jack supply (with the J48 jumper fitted), not micro-USB. Stress
  and soak tests draw more than a micro-USB supply can deliver, and brown-outs look like
  memory failures.
* Keep the fan on except where a test asks for heat. The thermal tests (TMP-02, TMP-03,
  SR-04, BT-03, PT-01, PT-02) heat the board on purpose: stay with the board, watch
  `tegrastats`, and stop if the SoC thermal zone approaches the thermal shutdown point.
  Never heat the board with anything that can exceed the component ratings.

## Memory clock override

* Tests lock the EMC clock through debugfs (`/sys/kernel/debug/clk/override.emc`). Every test
  releases the lock on exit, even on Ctrl+C. If a test is killed hard (`kill -9`, power loss),
  release it yourself:

  ```sh
  echo 0 | sudo tee /sys/kernel/debug/clk/override.emc/clk_state
  ```

* Only the trained rates (204 and 1600 MHz) are requested, except FSP-05, which checks that
  the driver refuses unsupported rates.

## emctool kernel module

* emctool is read-only except for the mode-register read request, done exactly like the
  EMC driver. It is still a kernel module: a wrong physical address can hang the board.
  Use only the addresses in `config/board.conf` and the test procedures.
* The EMC driver polls MR4 (temperature) itself. An emctool MRR can collide with it and
  return a disturbed value. Tests read several times and require identical reads; a single
  odd read is a known artifact, not a DRAM failure.
* Never load emctool on a production system.

## Sleep tests

* SR tests use `rtcwake -m mem`. If the board does not wake by itself, the test is BLOCKED.
  Use a serial console so you can see what happened, and power-cycle to recover.

## What the suite does not do

* It does not change DRAM timings, drive strength, termination or training values, and it
  does not flash anything. It observes the configuration NVIDIA's boot software created.
