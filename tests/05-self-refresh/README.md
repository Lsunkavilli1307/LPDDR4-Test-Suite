# Self-refresh during system sleep

When the board goes to sleep (suspend to RAM), the memory controller is switched off and can no longer send refresh commands. In self-refresh mode the DRAM keeps its data on its own: it uses an internal timer to refresh every row and adjusts it to its temperature, while the clock from the controller can be stopped completely, like a plant in a self-watering pot while you are away. On wake-up the controller is set up again and takes the DRAM out of self-refresh, and every byte must be exactly as before, because Linux and all programs continue where they stopped. On this board Linux sleeps through the 'mem' state, and rtcwake can put the board to sleep and wake it automatically. The tests check data after sleeps of different lengths, after many sleep cycles, when sleeping hot, and when a speed change is requested just as the board goes to sleep.
References: JEDEC JESD209-4 §4.13 Self Refresh (page 76); Micron MT53D512M32D2 Self Refresh (pages 135–136).

## Tests

| ID | Name | Environment | Tags |
|---|---|---|---|
| [SR-01](SR-01/README.md) | Sleep and wake at each speed | User space |  |
| [SR-02](SR-02/README.md) | Data retention for different sleep durations | User space | long |
| [SR-03](SR-03/README.md) | Repeated sleep and wake cycles | User space | long |
| [SR-04](SR-04/README.md) | Sleep while the board is hot | User space | heat |
| [SR-05](SR-05/README.md) | Speed changes requested while the system goes to sleep | User space |  |
