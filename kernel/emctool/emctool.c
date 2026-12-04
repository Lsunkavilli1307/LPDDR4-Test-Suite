// SPDX-License-Identifier: GPL-2.0-only
// emctool: read-only helper for the LPDDR4 test suite (Jetson Nano, Tegra210, L4T R32.7.1)
// Mode 1 (default): read 32-bit registers.   insmod emctool.ko addr=0x7001B070[,0x...] [count=N] [delay_us=D] [mask=M]
// Mode 2: read a DRAM mode register (MRR).   insmod emctool.ko mr=5 [count=N] [delay_us=D]
// It never writes any setting. The only write is the MRR request in mode 2, done exactly as the Linux
// Tegra210 EMC driver does it (tegra210_emc_mrr_read): device 0, register number in EMC_MRR bits 23:16.
#include <linux/module.h>
#include <linux/io.h>
#include <linux/delay.h>
#include <linux/bitops.h>

#define EMC_BASE        0x7001B000UL
#define EMC_CH0         0x7001E000UL
#define EMC_CH1         0x7001F000UL
#define EMC_MRR         0xEC
#define EMC_EMC_STATUS  0x2B4
#define MRR_DIVLD       BIT(20)

static unsigned long addr[16];
static unsigned int naddr;
static unsigned int count = 1;
static unsigned int delay_us;
static unsigned long mask;
static int mr = -1;
module_param_array(addr, ulong, &naddr, 0444);
module_param(count, uint, 0444);
module_param(delay_us, uint, 0444);
module_param(mask, ulong, 0444);
module_param(mr, int, 0444);

static void pause_between(void)
{
	if (!delay_us)
		return;
	if (delay_us >= 1000)
		msleep(delay_us / 1000);
	else
		udelay(delay_us);
}

static int do_mrr(void)
{
	void __iomem *b = ioremap(EMC_BASE, 0x1000);
	void __iomem *ch[2] = { ioremap(EMC_CH0, 0x1000), ioremap(EMC_CH1, 0x1000) };
	unsigned int n, i, t;
	int ret = 0;

	if (!b || !ch[0] || !ch[1]) {
		ret = -ENOMEM;
		goto out;
	}
	for (n = 0; n < count; n++) {
		writel(((u32)mr & 0xff) << 16, b + EMC_MRR);
		for (i = 0; i < 2; i++) {
			for (t = 0; t < 1000; t++) {
				if (readl(ch[i] + EMC_EMC_STATUS) & MRR_DIVLD)
					break;
				udelay(1);
			}
			if (t == 1000)
				pr_info("emctool MR%d read%u ch%u TIMEOUT\n", mr, n, i);
		}
		for (i = 0; i < 2; i++)
			pr_info("emctool MR%d read%u ch%u = 0x%04x\n", mr, n, i,
				readl(ch[i] + EMC_MRR) & 0xffff);
		pause_between();
	}
out:
	if (b)
		iounmap(b);
	for (i = 0; i < 2; i++)
		if (ch[i])
			iounmap(ch[i]);
	return ret;
}

static int do_read(void)
{
	unsigned int i, n, hits;
	u32 v;

	for (i = 0; i < naddr; i++) {
		void __iomem *p = ioremap(addr[i], 4);

		if (!p)
			return -ENOMEM;
		hits = 0;
		for (n = 0; n < count; n++) {
			v = readl(p);
			if (mask) {
				if (v & mask)
					hits++;
			} else {
				pr_info("emctool 0x%lx = 0x%08x\n", addr[i], v);
			}
			pause_between();
		}
		if (mask)
			pr_info("emctool 0x%lx mask 0x%lx set in %u of %u reads\n",
				addr[i], mask, hits, count);
		iounmap(p);
	}
	return 0;
}

static int __init emctool_init(void)
{
	if (mr >= 0)
		return do_mrr();
	return do_read();
}

static void __exit emctool_exit(void)
{
}

module_init(emctool_init);
module_exit(emctool_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Read-only EMC register and DRAM mode-register reader for LPDDR4 tests");
