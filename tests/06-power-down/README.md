# Power-down and idle power states

Memory traffic comes in bursts with short idle gaps, and keeping the DRAM fully awake during those gaps wastes power. So the controller lets it nap: in power-down it lowers a control signal (CKE) and the DRAM stops listening but keeps its data; the controller can also stop the clock, and after longer idle periods put the DRAM into self-refresh while the system is still running (dynamic self-refresh). The DRAM must be woken in time for every refresh and every new request, and the standard forbids entering power-down in the middle of reads, writes or mode-register access. On this board these features are switched on in the controller register EMC_CFG (bits 31:28), and the controller reports per channel whether the DRAM is resting. The tests check that the features are on, that the DRAM really rests when idle, and that data stays correct across thousands of rest-and-wake transitions.
References: JEDEC JESD209-4 §4.36 Power-Down (page 143), §4.13 Self Refresh (page 76); Micron MT53D512M32D2 Power-Down (page 142).

## Tests

| ID | Name | Environment | Tags |
|---|---|---|---|
| [PD-01](PD-01/README.md) | Idle power-saving features are enabled | Kernel space | emctool |
| [PD-02](PD-02/README.md) | The DRAM really enters power-down and self-refresh when idle | Kernel space | emctool |
| [PD-03](PD-03/README.md) | Data is correct across thousands of idle-to-active transitions | User space | long |
