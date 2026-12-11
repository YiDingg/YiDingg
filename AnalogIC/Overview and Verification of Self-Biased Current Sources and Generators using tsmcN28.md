# Overview and Verification of Self-Biased Current Sources/Generators using tsmcN28

> [!Note|style:callout|label:Infor]
> Initially published by YiDingg (assistanted by AI agent) at 07:10 on 2026-12-02 in Beijing.
> Revised 2026-12-03: 按「问题 → 方法 → 结果 → 取流 → 讨论」重排，口径与符号统一。
> Revised 2026-12-05: 补 3.4 节: PDK 5 nm 网格落地、九解实际电流与 PVT/MC 复核。
> dingyi233@mails.ucas.ac.cn

## Introduction

0.9 V、10 µA 的自偏置电流源在 28 nm 上并不稀奇，难的是在几十一百平方微米里同时把电源线敏、温度系数和失配压住。过去一年里，我把能找到的电流源架构在 TSMC 28 nm 上逐个复现了一遍，也把自己手里的三个拓扑 (A: beta-multiplier, E: $\Delta V_{TH}/R$, F: Nagata) 重新做了尺寸优化。这两件事原先写在两份独立报告 [1][2] 里，合在一起看，问的其实是同一件事: 在 0.9 V 和 100 µm² 这两个约束下，到底哪种电流源值得留下。

文中把 A/E/F 这类由自身环路定电流、不含独立 BGR 或运放基准的结构称为自偏置电流源；D'/Ballo/Park 这类更复杂、通常带独立偏置或 trim 的结构仍按 current reference 称呼，只在对比里出现。

先把结论放在前面。把 11 个架构放到同一套 T28 口径下，只有 D'、Ballo 2022 和 Park 2024 的线敏低于 50 %/V；A/E/F 原版的线敏在 153–198 %/V，失配 $\sigma$ 在 29–37 %，按这个口径全部不合格。经过每个架构 100 次评估、统一阈值类型、面积放宽到 100 µm² 之后，A/E/F 的线敏降到 14–52 %/V，失配 $\sigma$ 降到 2–14 %。其中 F 的稳健解做到 19.57 %/V、TC 923 ppm/°C、44.3 µm²、$\sigma$ 3.96 %，是 100 µm² 这一档里最均衡的一个。它离 D'/Ballo/Park 的 0.06–1.5 %/V 仍差 10–900 倍，但面积小 50–780 倍。两条路线对应的面积预算不同，合到一张表里，比分开看两份报告更容易判断。

## 1. 问题: 0.9 V 下谁能活下来

### 1.1 约束与 11 个候选

约束有三个: 电源 0.9 V，目标电流 10 µA (文献架构多为 1 µA)，核心面积不超过 100 µm²。判据只有一条硬指标: 线敏低于 50 %/V。这是 0.9 V 电源下对静态电流源的最低要求，再高就意味着电源每动 1 %，电流跟着动 0.5 %，后级无法接受。

候选一共 11 个。7 个来自近几年的论文 (Park [3]、Ballo [4]、Jung [5]、Gagliardi [6]、TVLSI [7]、Casañas [8]、Lin [9])，4 个是手里已有的 A/E/D'/F。文献架构先做 quick + TC，只回答"能不能在 0.9 V 下工作"；A/E/D'/F 直接上全 PVT + MC。

### 1.2 第一轮: 只有 3 个通过

第一轮的对比在图 1，文献架构的具体数字在表 1。

<div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-12-02-07-12-23_t28-current-reference_t28_all_arch_compare.png"/></div>

> 图 1. T28 电流源架构综合对比。(a) 线敏 vs TC，A/E/D'/F 取全 PVT 最差角点，文献架构取 TT 值，绿色区域为线敏低于 50 %/V；(b) core 面积 (公式估算，对数坐标)，D' 的 2 pF 变体为待验证估算 (本文用 50 pF 基线)。A/E/D'/F 为全 PVT + MC，文献架构为 quick + TC；TVLSI/Casañas 为近似重建。

表 1. 文献架构的 quick + TC 结果 (1 µA 目标)

<div class='center'>

| 架构 | 类型 | $I_{ref}$ (µA) | 线敏 (%/V) | TC (ppm/°C) | 面积 (µm²) | 功耗 (µW) | 判定 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Park 2024 [3] | sub-ranging | 1.047 | 1.451 | −97.0 | 4,923 | 6.41 | 通过，TC 冠军 |
| Ballo 2022 [4] | $\Delta V_{GS}/R$, 28 nm | 1.013 | 0.165 | 1,912.5 | 5,357 | n/a | 通过，面积/线敏备选 |
| Lin 2024 [9] | SDMT/cascode | n/a | n/a | n/a | n/a | n/a | 全文闭源 |
| Jung 2025 [5] | DIBL | 0.743 | 714.9 | 10,630 | 53.5 | 3.14 | 失败 |
| Gagliardi 2025 [6] | geometry $V_{TH}$ | 0.816 | 403.5 | 18,140 | 297.9 | 1.65 | 失败 |
| TVLSI 2025 [7] | beta-multiplier | 0.996 | 1395.4 | 15,176.6 | 5.4* | 2.80 | 失败 (近似) |
| Casañas 2025 [8] | self-cascode | 0.999 | 1310.2 | 14,398.8 | 5.3* | 2.98 | 失败 (近似) |

</div>

注: 面积按公式估算。* TVLSI/Casañas 为 core-only 公式，原文版图分别为 6,900/32,000 µm²；Park 原文 0.08 mm² 含 RDAC/数字/PAD；Ballo 原文版图约 5,000 µm²。

7 个里 Park 2024 的 TC 最好，−97 ppm/°C，但线敏 1.451 %/V，而且论文原设计约 1.8 V，0.9 V 下 −40 °C 的余量很紧。Ballo 2022 是 28 nm 原生设计，0.165 %/V、5,357 µm²，TC 1,912 ppm/°C 是无 trim 的结果，原文加 6-bit trim 后能到 6.3 ppm/°C。Lin 2024 的全文拿不到，没有原理图和尺寸，无法验证。Jung、Gagliardi、TVLSI、Casañas 的线敏都在 400 %/V 以上，其中 TVLSI 和 Casañas 是全文被拦后按摘要重建的近似版，数字只能说明"标称 1 µA 可以实现"。

A/E/D'/F 做的是全 PVT + MC，结果在表 2。D' 的线敏 0.038/0.058 %/V (TT/worst) 是全场冠军，代价是 50 pF 补偿电容把面积推到约 25,250 µm²，TC −3695 ppm/°C 也是最差。A/E/F 三个原版全部失败，线敏 152.7–198.4 %/V，失配 29.25–36.50 %。

表 2. A/E/D'/F 的全 PVT + MC 200 结果

<div class='center'>

| 架构 | 类型 | $I_{ref}$ (µA) | 线敏 TT/worst (%/V) | TC TT/worst (ppm/°C) | 27 °C spread | MC $\sigma$ | 面积 (µm²) | 功耗 (µW) | 判定 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | beta-multiplier | 9.883 | 152.7 / 170.7 | 4791 / 5344 | 29.4 % | 32.86 % | ~50 | 17.8 | 失败 |
| E | $\Delta V_{TH}/R$ | 10.251 | 198.4 / 219.7 | 2700 / 2909 | 33.1 % | 36.50 % | ~40 | 18.14 | 失败 |
| D' | $V_{GS}/R$ CTAT | 0.988 | 0.038 / 0.058 | −3695 / −3999 | 23.7 % | 1.20 % | 25,250 | 2.62 | 通过，线敏冠军 |
| F | Nagata | 10.106 | 156.0 / 156.0 | 4323 / 4323 | 49.7 % | 29.25 % | ~50 | 18.19 | 失败 |

</div>

11 个结构里只有 3 个通过，这个结果本身说明 0.9 V 下的电流源不好做。D' 用大面积换线敏，Ballo 用 28 nm 原生设计和 trim 换 TC，Park 用更高电源换 TC；三个通过者各自付了不同的账。A/E/F 的 40–50 µm² 则是另一种账: 10 µA 下器件很小，失配自然大，线敏也没有被拓扑压住。

### 1.3 三个自建架构为什么失败

A 是经典 beta-multiplier [10]，靠电阻和 $V_{GS}$ 的差值定电流。它的线敏主要来自电阻和 $V_{GS}$ 对电源的依赖，原版 152.7 %/V。E 是 $\Delta V_{TH}/R$，原版网表混用了 `nch_mac` 和 `nch_lvt_mac`，靠两种阈值器件的 $V_{TH}$ 差产生电流；这在"所有管子统一阈值"的约束下不能再用。F 是 Nagata 结构，靠自偏置环路和 0-kick 启动，线敏 156.0 %/V，失配 29.25 %。

三个原版的共同点是面积小、器件小。10 µA 下，核心管子的 $W/L$ 只有几微米比零点几微米，失配 $\sigma$ 到了 30 % 量级；把失配压下去需要加大器件，面积优势会缩小。所以优化要回答的是: 在 100 µm² 的预算内，能不能把线敏和失配一起压下来，并且每个设计只用一种阈值。

## 2. 方法: 怎么搜、怎么验、怎么挑解

### 2.1 指标与口径

线敏衡量电源变化时电流的相对漂移。在 27 °C 下扫 0.81/0.90/0.99 V 三个点，取最大斜率:

$$
\mathrm{Line} = \max_{V\in\{0.81,0.90,0.99\}}\frac{|I(V)-I(0.9)|}{I(0.9)\,|V-0.9|}\times 100\ \ (\%/\mathrm{V})
$$

温度系数用 −40 °C 与 125 °C 两点:

$$
\mathrm{TC} = \frac{I(125)-I(-40)}{165\,I(27)}\times 10^6\ \ (\mathrm{ppm}/^\circ\mathrm{C})
$$

TC 的正负只表示电流随温度上升还是下降，表中正值不写 + 号，比较时取绝对值。

27 °C 五角 spread 则看 TT/SS/FF/SF/FS 五个工艺角在 27 °C 的极差，除以 TT 电流:

$$
\mathrm{Spread} = \frac{\max I_{27}-\min I_{27}}{I_{TT,27}}\times 100\ \ (\%)
$$

面积按公式估算，器件记 $W\times L\times m\times nf\times 3$，电阻记 $L\times W\times 2$，单位 µm²。这个口径只算核心，不含 PAD、guard ring、启动电路和输出镜像，也不含阈值类型带来的掩膜成本。功耗列按 0.9 V 乘电源总电流估算: A/E/F 有两条支路，约 2×$I_{ref}$×0.9 V；D' 的支路更多，2.62 µW 对应约 3 条支路；Park 的 sub-ranging 分支更多，功耗与 $I_{ref}$ 的比值不能跨架构直接比。

失配用 Spectre 原生统计模型跑 200 次，A 的统计段在 postfix 中修正为 `GlobalMC_LocalMC_MOS_MOSCAP` 加 `GlobalMC_LocalMC_RES_BIP_DIO_DISRES`，普通 `TTMacro` 段不带统计信息，直接用会得到零方差。

第 4 章还要用到两个输出端指标。Vout 范围取复制管漏压扫描中输出电流落在平台 (0.3–0.7 V 的中值) ±10 % 以内的连续区间；rout 在 0.3–0.7 V (NMOS 复制) 或 0.2–0.6 V (PMOS 复制) 内做线性拟合。两个窗口都落在器件饱和区，换窗口会让 rout 变化几十个百分点，所以同一张表里不混用。

### 2.2 验证深度与可比性

所有电路都在 TSMC 28 nm (crn28ull, 1.8 V 器件) 上做前仿，Spectre 25.1。文献架构那一轮用 quick + TC: TT/27 °C 扫三个电源点，0.90 V 扫三个温度点，只回答"能不能在 0.9 V 下工作"。

A/E/D'/F 这一轮做全 PVT + MC 200: 五个工艺角 (TT/SS/FF/SF/FS) 乘 −40/27/125 °C 三个温度，在 0.9 V 下共 15 个角点；线敏在每个角点的 27 °C 上另扫 0.81/0.90/0.99 V 三点。每个解再加 200 次失配。SF/FS 角缺电阻统计段，电阻用 TT 代替。

优化阶段的评估用更便宜的 quick 组合: TT/27 °C 的三个电源点、TT 的 −40/27/125 °C，再加 SS/FF 27 °C。只有最终选出的 9 个解才进全 PVT + MC。这样每个架构能在 100 次评估里覆盖足够多的参数点，又不至于把时间全花在角点上。

比较时要注意电流目标不同: A/E/F 是 10 µA，D' 和文献架构是 1 µA。线敏和 TC 会随工作点变化，跨组数字只作趋势判断，不能当成同一张签核表。所有结果都是前仿，没有硅片实测。

### 2.3 搜索空间与三类解

每个架构 100 次评估，变量包括 M1/M2 NMOS 和 M3/M4 PMOS 的 $W/L/m$、电阻的 $L/W$，F 还多一个 $nf$。单指宽度上限 2.7 µm，长度上限 0.9 µm。阈值类型从 SVT/LVT/HVT/ULVT/EHVT/UHVT 六种里选一种，同一个设计的所有管子必须相同，但同一架构的三个解可以用不同的阈值。

每次评估先跑 quick: TT/27 °C 下 0.81/0.90/0.99 V 的线敏，TT 的 −40/27/125 °C 的 TC，再加 SS/FF 27 °C 的最差角点。电流偏离 10 µA 超过 ±5 % 罚掉，面积超过 100 µm² 罚掉。100 次评估里，E 有 64 次可行，F 有 65 次可行，A 的可行点集中在少数几个阈值附近。

三个解按三种口径挑。**最优解 (best)** 把 100 次评估的线敏和 $|TC|$ 做 min-max 归一化，取 $0.5\times line_{norm}+0.5\times|TC|_{norm}$ 最小的 knee。**稳健解 (robust)** 取 quick 最差角点上 $\max(line,|TC|)$ 最小的点，优先看最差角而不是 TT。**极限解 (extreme)** 取线敏最小的点，TC 只记录、不加约束。三个解尽量来自不同参数点；如果重合，取 Pareto 上的次优。后文表格用 best/robust/extreme 三个标签，正文用中文名，指同一组结果。

选完之后，9 个解各跑全 PVT (15 角) + MC 200。这一步只做验证，不再改尺寸。

### 2.4 三个拓扑的机制调整

A 的结构不变，优化主要落在阈值和尺寸上: SVT 与 ULVT 分别对应低 TC 和低线敏两条路线，两条路线上的具体取值和代价见 3.2。

E 的改动最大。统一阈值之后，$V_{TH}$ 差只能从几何和体效应来。新机制让 M1 取长 L (0.45–0.9 µm) 落在 $V_{TH}(L)$ 峰值附近，M2 取短 L (0.1–0.2 µm) 拿低 $V_{TH}$；两者保持相同 $W/L$，使 $V_{ov}$ 相消，电流近似为 $\Delta V_{TH}/R$。M2 的源极电阻把 $v_{s2}$ 抬起来，body effect 再补一部分 $\Delta V_{TH}$，同时形成负反馈。这个机制把线敏从原来的 198.4 %/V 压到 31–38 %/V，但 M2 只能取短 L，它的 DIBL 和 PMOS 镜像的 $\lambda$ 成了剩余线敏的主要来源。

F 没有改拓扑，三个解都是靠阈值和尺寸调出来的。三个解都通过了 tran 自启动检查，末值分别是 10.00、10.00、9.91 µA，0-kick 启动没有停在零电流态。

## 3. 结果: 九个解

### 3.1 九解总表

9 个解的完整数据在表 3。每个解内部统一阈值，三个解之间可以不同。加粗的是该列 9 解最优，线敏和 TC 取绝对值比较。图 2 把线敏、TC 和面积画在一起，方便看整体分布。

表 3. A/E/F 的 9 个解 (全 PVT + MC 200；末两列为复制 M1 的 NMOS 镜像输出, TT/27 °C)

<div class='center'>

| 架构 | 解 | Vt | $I_{ref}$ (µA) | 线敏 TT/worst (%/V) | TC TT/worst (ppm/°C) | 面积 (µm²) | MC $\sigma$ | 27 °C spread | Vout 范围 (V) | rout (MΩ) | 定位 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | best | SVT | 10.000 | 52.5 / 57.3 | 617 / 634 | 44.7 | 5.7 % | 39.9 % | 0.11–0.90 | 2.25 | 低 TC/低 MC，线敏 >50 |
| A | robust | ULVT | 9.88 | 28.9 / 33.2 | 2691 / 2741 | **32.6** | 10.7 % | 42.6 % | 0.13–0.90 | 1.83 | 面积最小 |
| A | extreme | ULVT | 9.844 | 26.5 / 31.3 | 2271 / 2296 | 45.2 | 6.6 % | 45.2 % | 0.13–0.90 | 2.21 | 线敏优先 |
| E | best | ULVT | 10.01 | 38.0 / 42.9 | **55 / 74** | 54.6 | 9.39 % | 58.7 % | 0.09–0.90 | 1.65 | TC 冠军 |
| E | robust | ULVT | 9.92 | 34.2 / 36.3 | 132 / 178 | 67.6 | 12.01 % | 58.8 % | 0.09–0.90 | 1.59 | 均衡，MC 偏大 |
| E | extreme | LVT | 10.01 | 31.2 / 34.9 | 763 / 957 | 63.3 | 13.87 % | 74.9 % | 0.09–0.90 | 5.09 | 线敏优先 |
| F | best | LVT | 10.00 | 28.17 / 34.67 | 282 / 349 | 92.4 | 5.21 % | 23.1 % | 0.11–0.90 | 0.54 | 低 TC，面积接近上限 |
| F | robust | SVT | 10.00 | **19.57 / 21.62** | 923 / 1045 | 44.3 | **3.96 %** | **22.9 %** | 0.11–0.90 | 2.68 | 综合最佳 |
| F | extreme | SVT | 9.91 | **14.12 / 17.00** | 1735 / 1832 | 74.5 | **1.99 %** | **13.0 %** | 0.12–0.90 | 3.12 | 线敏/MC 冠军 |

</div>

<div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-12-02-07-10-00_t28-current-reference_aef_optimization.png"/></div>

> 图 2. A/E/F 9 个解的对比。(a) 线敏 vs TC，横轴对数坐标，绿色虚线为 50 %/V；实心为 best、半透明为 robust、空心为 extreme，颜色区分 A/E/F。(b) core 面积，灰色虚线为 100 µm² 上限。数据取 9 解全 PVT + MC 200 的 TT 值。

### 3.2 三个架构各看各的

先看 A。三个解把低 TC 和低线敏分得很开: best 的 TC 617 ppm/°C、失配 5.7 %，但线敏 52.5 %/V；robust 和 extreme 把线敏压到 28.9 和 26.5 %/V，TC 却升到 2691 和 2271 ppm/°C。robust 的 32.6 µm² 是 9 解里最小的。A 还有一个没入选的 alt67 (LVT, 30.8 µm², 线敏 39.9 %/V, TC 1428 ppm/°C) 是"线敏低于 50 且面积小于 35 µm²"的 Pareto 点，但没有跑 MC，不能直接当第四解用。

E 的强项是 TC，best 的 55 ppm/°C 比第二名低一个数量级，但失配 9.39 %、27 °C spread 58.7 %，统计稳健性明显不如 F。E 的三个解线敏都在 31–38 %/V，说明新机制已经到位，剩下的差距来自 M2 短 L 的 DIBL 和 PMOS 镜像的 $\lambda$，拓扑本身没有 cascode，再压需要改结构。

F 的三个解最整齐。robust 的 19.57 %/V、923 ppm/°C、3.96 %、44.3 µm² 都在 9 解前列；extreme 把线敏和失配压到 14.12 %/V 和 1.99 %，面积 74.5 µm²，TC 1735 ppm/°C；best 的 TC 282 ppm/°C 是 F 内部最低，代价是 92.4 µm² 贴着上限。

### 3.3 优化前后

把优化前后放在一起 (表 4)，线敏改善 3–11 倍，失配改善 4–15 倍。A 从 152.7 降到 52.5 %/V (best) 或 26.5 %/V (extreme)，E 从 198.4 降到 38.0 %/V，F 从 156.0 降到 14.12 %/V。TC 也都降了: A 4791→617、E 2700→55、F 4323→282 (best)。原版那 40–50 µm² 是靠 30 % 量级的失配换来的；F robust 在 44.3 µm² 把失配压到 3.96 %，面积反而更小。

表 4. 优化前后对比 (A/E 取 best, F 取 robust)

<div class='center'>

| 架构 | 版本 | 线敏 TT/worst (%/V) | TC TT/worst (ppm/°C) | MC $\sigma$ | 27 °C spread | 面积 (µm²) |
| --- | --- | --- | --- | --- | --- | --- |
| A | 原版 | 152.7 / 170.7 | 4791 / 5344 | 32.86 % | 29.4 % | ~50 |
| A | 优化 best | 52.5 / 57.3 | 617 / 634 | 5.7 % | 39.9 % | 44.7 |
| E | 原版 | 198.4 / 219.7 | 2700 / 2909 | 36.50 % | 33.1 % | ~40 |
| E | 优化 best | 38.0 / 42.9 | 55 / 74 | 9.39 % | 58.7 % | 54.6 |
| F | 原版 | 156.0 / 156.0 | 4323 / 4323 | 29.25 % | 49.7 % | ~50 |
| F | 优化 robust | 19.57 / 21.62 | 923 / 1045 | 3.96 % | 22.9 % | 44.3 |

</div>

### 3.4 从优化值到可落地值: PDK 网格的代价

上面的九解是优化器给出的值。把它们写回 Virtuoso 时，T28 的器件 CDF 会按 5 nm 网格重新取整: `l=597n` 变成 `595n`，`Wfg=1.693u` 变成 `1.695u`。53 处尺寸发生变化，单器件最多 3.2 %，看起来可以忽略。

实际不是。九个解在 Vout = 0.3 V 的镜像输出上重测，电流变化 −8.8 % ~ +26.9 % (表 8)。E 系三个解最大: 它们的 M2/M1 尺寸比接近 1，beta-multiplier 的电流与 $(1-1/\sqrt{K})^2$ 成正比，K 在 1 附近时对尺寸比很敏感，0.5 % 的宽度变化可以放大成 25 % 的电流。A 系 K 离 1 较远，只变 1.6~8.2 %；F 系介于两者之间。

表 8. PDK 网格落地前后的输出电流 (IOUT_PR, Vout = 0.3 V, TT/27 °C)

<div class='center'>

| 解 | 优化值 (µA) | 落地值 (µA) | Δ | 解 | 优化值 (µA) | 落地值 (µA) | Δ |
| --- | ---: | ---: | ---: | --- | ---: | ---: | ---: |
| A best | 7.83 | 7.96 | +1.6 % | E best | 7.49 | 9.42 | +25.9 % |
| A extreme | 8.62 | 9.33 | +8.2 % | E extreme | 7.71 | 9.60 | +24.5 % |
| A robust | 9.25 | 9.52 | +2.9 % | E robust | 7.43 | 9.43 | +26.9 % |
| F best | 8.40 | 7.66 | −8.8 % | F extreme | 9.18 | 9.55 | +4.0 % |
| F robust | 9.16 | 9.73 | +6.3 % | | | | |

</div>

线敏和 TC 没有跟着变差。按 5 角 × 3 温 × 3 电源 + MC 200 重新复核 (图 9)，最差角线敏在 7 个解上下降 3.6~6.8 %/V，最差 \|TC\| 在 8 个解上下降，MC σ 变化不到 1.4 个百分点。E best 的 TC 从 186 降到 95 ppm/°C，E robust 从 306 降到 198 ppm/°C。这组数据里，代价集中在绝对电流偏离 10 µA，比例指标反而略好。

<div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-12-05-21-17-19_t28-current-reference_pvt_mc_before_after.png"/></div>

> 图 9. PDK 落地前后的 PVT 与 MC 对比。(a) TT/27 °C/0.9 V 的 Iout；(b) 5 角中最差线敏；(c) 5 角中最差 |TC|；(d) MC 200 的相对标准差。蓝色为优化值网表，橙色为按 5 nm 网格落地后的网表，两路镜像输出接 0.3 V。

<div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-12-05-21-17-19_t28-current-reference_virtuoso_a_extreme_landed.png"/></div>

> 图 10. 落地后的 A extreme 原理图 (Virtuoso 画布)。器件旁标注为落地值: M1/M6 1.695u/595n，M2 2.37u/205n，M3/M4/M5 2.57u/615n；R1 不参与网格夹取，保持 15.6489u/1u。

优化器在 1 nm 级找解，工艺只能落 5 nm，这中间的差不是格式问题。做参数迭代前，搜索步长最好直接对齐网格；否则优化预算会花在落不了地的点上，落地后电流还要重新标定。

## 4. 输出怎么取: 环内源极不是电流输出端

前面所有 10 µA 的指标，都是在 iout 短接到地的条件下测的。这个端口能不能对外供流，要看它在环里的位置。先把四个解的原理图摆出来，后面的讨论都对着这四张图看。

### 4.1 四个解的原理图

图 3 到图 6 是四个 10 µA 解的 Canvas 原理图。器件宽度按 fW / mulW / totalW 三种口径标注，电阻按 L 与 W_R 标注；E 与 F 的图上还标出了镜像栅节点 nG1/nGp 与 vbn/vbp，也就是 4.3 节两条复制路径要接的栅压。图上的尺寸是优化规划值，落地后的实际值见 3.4 节，两者相差在 5 nm 网格上。

<div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-12-03-01-47-17_t28-current-reference_arch_A_extreme.png"/></div>

> 图 3. A extreme (beta-multiplier) 原理图。M1、M2 为 NMOS 对，M3、M4 为 PMOS 镜像，R1 为 9.155 kΩ 退化电阻；M1、M4 的栅节点 (网表中的 a、b) 即两条复制路径要接的栅压。

<div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-12-03-01-47-17_t28-current-reference_arch_E_best.png"/></div>

> 图 4. E best ($\Delta V_{TH}/R$) 原理图。nG1、nGp 分别为 M1、M4 的栅节点，对应 NMOS 与 PMOS 两条复制路径；R1 为 6.84 µm / 0.5 µm 的 rupolym 电阻。

<div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-12-03-01-47-17_t28-current-reference_arch_F_robust.png"/></div>

> 图 5. F robust (Nagata) 原理图。vbn、vbp 分别为 NMOS 与 PMOS 镜像的栅节点；R1 为 11.962 µm / 0.653 µm 的 rupolym 电阻。

<div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-12-03-01-47-17_t28-current-reference_arch_F_extreme.png"/></div>

> 图 6. F extreme (Nagata) 原理图。与图 5 同拓扑，M3 的 L 压到 0.107 µm，R1 加长到 34.487 µm，换取 14.12 %/V 的线敏。

### 4.2 环内节点不能直接取压

看这四张图，iout 都接在 M1 的源极上，而 M1 在反馈环内: 后级一旦给这个节点加电压，M1 的 Vgs 就被改变，环路电流跟着变。把 iout 换成一个理想电压源，从 0 扫到 0.9 V，三个结构 (F robust、F extreme、E best) 的曲线形状几乎一样: 0 V 时 10 µA，0.2 V 附近到 2.1~2.7 倍，0.5 V 以后塌到 0。图 7 是曲线，表 5 是关键点。

<div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-12-03-01-47-17_t28-current-reference_iout_vout.png"/></div>

> 图 7. iout 节点加电压后的电流与输出电导。(a) Iout 随 Vout 的变化，虚线为 10 µA；(b) 小信号输出电导 $g_{out}=dI_{out}/dV_{out}$，过零点对应 rout 无穷大。TT，27 °C，VDD = 0.9 V。

表 5. iout 节点加电压后的电流 (TT/27 °C)

<div class='center'>

| 结构 | Iout @ 0 V | 升到 11 µA 的 Vout | 峰值 | 降到 5 µA 的 Vout | rout @ 0.02~0.1 V |
| --- | --- | --- | --- | --- | --- |
| F robust | 10.00 µA | 9 mV | 26.7 µA @ 0.185 V | 0.384 V | 8.7~9.7 kΩ |
| F extreme | 9.91 µA | 23 mV | 20.8 µA @ 0.225 V | 0.377 V | 20.1~20.7 kΩ |
| E best | 10.01 µA | 8 mV | 27.3 µA @ 0.220 V | 0.471 V | 8.4~10.2 kΩ |

</div>

结论很直接: 这个端口没有"Vout 范围 / rout"这个指标，它只能接 VSS 或接一个虚地。要对外供流，得复制管。

### 4.3 复制 M1 还是 M4

把 iout 接 VSS，另加一个复制管: 复制 M1 (栅接 vbn，E best 为 nG1，源接 VSS) 得到 NMOS 灌电流；复制 M4 (栅接 vbp，E best 为 nGp，源接 VDD) 得到 PMOS 拉电流。扫复制管漏压，结果在图 8 和表 6。

<div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-12-03-01-47-17_t28-current-reference_mirror_iout.png"/></div>

> 图 8. 两种镜像的输出特性。(a) 复制 M1 的 NMOS 镜像；(b) 复制 M4 的 PMOS 镜像，纵轴对数，便于看清 F extreme 的 0.36 µA。

表 6. 两种镜像的输出电流与 rout (TT/27 °C)

<div class='center'>

| 指标 | F robust | F extreme | E best |
| --- | --- | --- | --- |
| 复制 M1: Iout @ 0.3 V | 9.96 µA | 9.95 µA | 9.95 µA |
| 复制 M1: Iout @ 0.7 V | 10.11 µA | 10.08 µA | 10.19 µA |
| 复制 M1: rout (0.3–0.7 V) | 2.68 MΩ | 3.12 MΩ | 1.65 MΩ |
| 复制 M1: Vout 范围 (±10 %) | 0.11–0.90 V | 0.12–0.90 V | 0.09–0.90 V |
| 复制 M4: Iout @ 0.3 V | 11.37 µA | 0.36 µA | 10.01 µA |
| 复制 M4: 与 10 µA 的偏差 | +13.7 % | −96 % | +0.1 % |
| 复制 M4: rout (0.2–0.6 V) | 0.63 MΩ | 30.9 MΩ | 3.75 MΩ |
| 复制 M4: Vout 范围 (±10 %) | 0–0.74 V | 0–0.82 V | 0–0.79 V |

</div>

> 注: 表 6 与表 7 的读数取自九解复跑；图 8 的曲线为同族的三结构快速扫描，同一偏置下相差 ≤1.5 %，不影响曲线形状与结论。

复制 M1 在三个结构上都成立: 9.8~10.2 µA，Vout 高于 0.09–0.12 V 后进入 ±10 % 平台，rout 1.6~3.1 MΩ。复制 M4 只在 E best 上成立，因为它的 M3/M4 是 1:1 镜像，PMOS 支路本身就是 10 µA；F robust 的 M2 在 nB = 0.387 V 下偏大，PMOS 支路约 11.4 µA (+13.7 %)；F extreme 的 nB 只有 0.256 V，M2 接近关闭，PMOS 支路只有 0.26 µA，复制出来就是 0.36 µA。

E 结构内部，M1 与 M4 的取舍如下:

1. M1 是 10 µA 的定义管，复制它只经过一级镜像；M4 本身是 M3 的镜像，再复制 M4 等于二级镜像，多一份失配。
2. M1 的输出覆盖约 0.1~0.9 V，M4 覆盖 0~0.79 V；前者高端余度更足，后者能贴近地。
3. M4 的 rout 3.75 MΩ，比 M1 的 1.65 MΩ 高约 1.3 倍；电源灵敏度两者都约 38 %/V，由核心的 line regulation 决定，换复制点解决不了。

所以默认选 M1；后级需要一个对地的 PMOS 电流源，或负载必须工作在近 0 V 时，再选 M4，并接受二级镜像的失配与 0.79 V 的电压上限。

A 结构同理。beta-multiplier 的支路电流在 M4/M1 上，iout 也必须接 VSS 后复制 M1 (栅接 a) 或 M4 (栅接 b)，不能直接从这个环内节点取电压。

### 4.4 九个解的两条输出

表 3 末两列已经给出每个解接成"iout 接 VSS + 复制 M1"的 NMOS 镜像后的 Vout 范围与 rout；把复制点换成 M4 (栅接 vbp，源接 VDD) 得到 PMOS 拉电流，同口径结果在表 7。两边的 Vout 范围都按 2.1 的定义取 ±10 % 平台。

表 7. 复制 M4 的 PMOS 镜像输出 (与表 3 同口径)

<div class='center'>

| 架构 | 解 | Vt | Iout (µA) | 线敏 TT/worst (%/V) | TC TT/worst (ppm/°C) | 面积 (µm²) | MC $\sigma$ | 27 °C spread | Vout 范围 (V) | rout (MΩ) | 定位 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A | best | SVT | 9.96 | 52.5 / 57.3 | 617 / 634 | 44.7 | 5.7 % | 39.9 % | 0–0.76 | 1.74 | PMOS 拉电流，可用 |
| A | robust | ULVT | 9.86 | 28.9 / 33.2 | 2691 / 2741 | 32.6 | 10.7 % | 42.6 % | 0–0.78 | 2.29 | PMOS 拉电流，可用 |
| A | extreme | ULVT | 9.83 | 26.5 / 31.3 | 2271 / 2296 | 45.2 | 6.6 % | 45.2 % | 0–0.78 | 2.81 | PMOS 拉电流，可用 |
| E | best | ULVT | 10.01 | 38.0 / 42.9 | 55 / 74 | 54.6 | 9.39 % | 58.7 % | 0–0.79 | 3.75 | PMOS 拉电流，可用 |
| E | robust | ULVT | 9.91 | 34.2 / 36.3 | 132 / 178 | 67.6 | 12.01 % | 58.8 % | 0–0.80 | 3.52 | PMOS 拉电流，可用 |
| E | extreme | LVT | 10.03 | 31.2 / 34.9 | 763 / 957 | 63.3 | 13.87 % | 74.9 % | 0–0.79 | 5.03 | PMOS 拉电流，可用 |
| F | best | LVT | 4.40 | 28.17 / 34.67 | 282 / 349 | 92.4 | 5.21 % | 23.1 % | 0–0.79 | 2.90 | PMOS 支路非 10 µA，不可用 |
| F | robust | SVT | 11.37 | 19.57 / 21.62 | 923 / 1045 | 44.3 | 3.96 % | 22.9 % | 0–0.74 | 0.63 | PMOS 支路非 10 µA，不可用 |
| F | extreme | SVT | 0.36 | 14.12 / 17.00 | 1735 / 1832 | 74.5 | 1.99 % | 13.0 % | 0–0.82 | 30.9 | PMOS 支路非 10 µA，不可用 |

</div>

> 注: 复制点不改变核心参考，线敏、TC、MC 与 27 °C spread 沿用表 3 的核心值；E 结构实测两种复制点的线敏差小于 1 %。F 的 PMOS 支路电流由 M2 的栅压 nB 决定，与 10 µA 输出不等，不能作为 10 µA 输出来用。

## 5. 讨论: 面积、取舍与边界

### 5.1 面积买到了什么

把两组结果放在一张表里 (表 8)，线敏和面积的关系就摆出来了。D' 用 50 pF 把线敏压到 0.038/0.058 %/V，面积 25,250 µm²；Ballo 用 28 nm 原生设计和 trim 做到 0.165 %/V、5,357 µm²；Park 用 sub-ranging 和更高电源做到 1.451 %/V、4,923 µm²。A/E/F 优化后的线敏 14–52 %/V，面积 32.6–92.4 µm²。F robust 44.3 µm²，面积约是 D' 的 1/570、Ballo 的 1/121、Park 的 1/111；线敏反过来，是它们的 337、119、13 倍。

表 8. 优化后的 A/E/F 与 D'/Ballo/Park 对照 (Ballo/Park 只有 TT 值)

<div class='center'>

| 架构 | 类型 | $I_{ref}$ (µA) | 线敏 TT/worst (%/V) | TC TT/worst (ppm/°C) | 面积 (µm²) | MC $\sigma$ | 验证深度 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| D' | $V_{GS}/R$ CTAT | 1 | **0.038 / 0.058** | −3695 / −3999 | 25,250 | 1.20 % | 全 PVT + MC |
| Ballo 2022 | $\Delta V_{GS}/R$, 28 nm | 1 | 0.165 / — | 1912 / — | 5,357 | — | quick + TC |
| Park 2024 | sub-ranging | 1 | 1.451 / — | −97 / — | 4,923 | — | quick + TC |
| F robust | Nagata | 10 | 19.57 / 21.62 | 923 / 1045 | 44.3 | 3.96 % | 全 PVT + MC |
| F extreme | Nagata | 10 | 14.12 / 17.00 | 1735 / 1832 | 74.5 | 1.99 % | 全 PVT + MC |
| E best | $\Delta V_{TH}/R$ | 10 | 38.0 / 42.9 | 55 / 74 | 54.6 | 9.39 % | 全 PVT + MC |
| A robust | beta-multiplier | 10 | 28.9 / 33.2 | 2691 / 2741 | 32.6 | 10.7 % | 全 PVT + MC |

</div>

看这张表，最容易问的是"谁更好"。如果线敏是硬指标，D'/Ballo/Park 仍然是唯一的选择，A/E/F 差 10–900 倍，没有补救空间。如果面积是硬指标，A/E/F 是唯一能进 100 µm² 的一档，D'/Ballo/Park 至少要大 50 倍。两者之间没有谁替代谁，只有预算不同。

### 5.2 九个解里怎么选

9 个解的有效前沿是 F robust (综合)、F extreme (线敏/失配)、E best (TC) 和 A robust (面积)。F best 的 TC 282 ppm/°C 和线敏 28.17 %/V 都还不错，只是面积 92.4 µm² 贴近上限；如果门槛放到 TC < 1000 ppm/°C、线敏 < 30 %/V，它也会进入备选。A extreme 在相近面积下被 F robust 全面支配: 线敏 26.5 对 19.57、TC 2271 对 923、失配 6.6 % 对 3.96 %、面积 45.2 对 44.3 µm²；A best 的线敏 52.5 %/V 超过 50，只能当 TC/失配优先的参考。

如果让我排优先级:

1. **综合首选 F robust (SVT)**: 19.57/21.62 %/V、923/1045 ppm/°C、44.3 µm²、$\sigma$ 3.96 %、spread 22.9 %。线敏、失配、面积三项都优于同面积的 A/E 解，TC 也在可接受范围。
2. **线敏/失配极限 F extreme (SVT)**: 14.12/17.00 %/V、$\sigma$ 1.99 %、spread 13.0 %、74.5 µm²；TC 1735/1832 ppm/°C。如果线敏和统计稳健性优先、TC 可以后面补偿，选它。
3. **TC 优先 E best (ULVT)**: 55/74 ppm/°C 是 9 解冠军，线敏 38.0/42.9 %/V、54.6 µm²；但 $\sigma$ 9.39 %、spread 58.7 %，选它要接受统计稳健性的代价。
4. **面积最小 A robust (ULVT)**: 32.6 µm²、线敏 28.9/33.2 %/V；TC 2691/2741 ppm/°C 偏高，面积最紧、TC 又能校准时用它。
5. **A best 只作 TC/失配参考**: 线敏 52.5 %/V 超过 50；如果必须用 A 且线敏低于 50，优先补测 alt67 (30.8 µm²、线敏 39.9 %/V、TC 1428 ppm/°C)。
6. **线敏低于 2 %/V 的硬指标**: A/E/F 都达不到，仍应选 D' 或 Ballo 2022，面积预算要放宽到 5,000–25,000 µm² 量级。

### 5.3 这些数字的边界

面积、功耗和失配的口径见 2.1，这里只列本文数字不能外推的部分。所有结果都是前仿，面积是公式估算，不是版图；F best 的 92.4 µm² 已经贴着 100 µm² 上限。A best 的线敏 52.5 %/V 超过 50，是按"三解都要"的要求保留并标注的，不是可行解；A alt67 没跑 MC，不能直接签核。表 3 与表 4 是优化规划值；按 PDK 5 nm 网格落地后的尺寸、电流与 PVT/MC 复核见 3.4 节，表 8 是两者之差。

失配只跑了 200 次 mismatch，工艺角由 PVT 覆盖，没有做全局工艺加失配的联合 MC。E 的 spread 58.7–74.9 % 明显大于 F 的 13.0–23.1 %，原因是 M2 短 L 的 DIBL 和 PMOS 镜像的 $\lambda$，不是搜索不够。Ballo 和 Park 仍是 quick + TC，选它们之前要补全 PVT + MC。A/E/F 是 10 µA，D'/Ballo/Park 是 1 µA，线敏和 TC 不能直接横比。

### 5.4 结论

1. 11 个架构在 T28 0.9 V 下只有 D'、Ballo 2022、Park 2024 的线敏低于 50 %/V，三者分别用大面积、28 nm 原生设计加 trim、更高电源换来的。
2. A/E/F 原版全部不合格 (153–198 %/V、29–37 % 失配)，根因是 10 µA 下器件太小，以及拓扑本身对电源的依赖。
3. 每架构 100 次评估、统一阈值、面积放宽到 100 µm² 后，9 个解把线敏降到 14–52 %/V、失配降到 2–14 %，改善 3–11 倍和 4–15 倍。
4. F robust (SVT) 是 100 µm² 档的综合最佳: 19.57/21.62 %/V、923/1045 ppm/°C、44.3 µm²、$\sigma$ 3.96 %；F extreme 是线敏/失配冠军，E best 是 TC 冠军，A robust 是面积冠军。
5. 与 D'/Ballo/Park 相比，A/E/F 的线敏仍差 10–900 倍，但面积小 50–780 倍；两条路线服务不同的面积预算。
6. 若线敏低于 2 %/V 是硬指标，仍应选 D'/Ballo/Park；若面积必须进 100 µm²，F robust 是当前最均衡的解。
7. iout 是反馈环内 M1 的源极，本身没有 Vout 范围与 rout；对外供流要把它接 VSS，再复制 M1 作镜像 (9.8~10.2 µA，Vout 高于 0.09–0.12 V 进入 ±10 % 平台，rout 1.6~3.1 MΩ)。F 结构不要复制 M4，它的 PMOS 支路电流与 10 µA 不一致。
8. PDK 的 5 nm 网格会把 1 nm 级的优化值夹到可落地值，单器件最多 3.2 %，但在 K≈1 的 beta-multiplier 上会放大成 27 % 的电流。参数迭代开始前先把搜索步长对齐工艺网格，迭代后按落地值重评指标。

## Reference

- [1] Y. Ding, “T28 电流基准架构综合对比,” ver. 2.0, Internal Report, Dec. 2026.
- [2] Y. Ding, “T28 A/E/F 三架构优化,” ver. 1.0, Internal Report, Dec. 2026.
- [3] P. Park, J. Lee, and S. H. Cho, “A PVT-Insensitive Sub-Ranging Current Reference Achieving 11.4-ppm/°C From −20 °C to 125 °C,” *IEEE Journal of Solid-State Circuits*, vol. 59, no. 12, pp. 4057–4067, Dec. 2024, doi: 10.1109/JSSC.2024.3450950.
- [4] A. Ballo, A. D. Grasso, and M. Privitera, “A 6.3-ppm/°C, 100-nA Current Reference With Active Trimming in 28-nm Bulk CMOS Technology,” *IEEE Access*, vol. 10, pp. 108342–108353, 2022, doi: 10.1109/ACCESS.2022.3213828.
- [5] M. Jung and Y. Ji, “A CMOS Voltage Reference with PTAT Current Using DIBL Compensation for Low Line Sensitivity,” *Sensors*, vol. 25, no. 21, Art. no. 6794, 2025, doi: 10.3390/s25216794.
- [6] F. Gagliardi, A. Ria, M. Piotto, and P. Bruschi, “A CMOS Current Reference with Novel Temperature Compensation Based on Geometry-Dependent Threshold Voltage Effects,” *Electronics*, vol. 14, no. 13, Art. no. 2698, 2025, doi: 10.3390/electronics14132698.
- [7] J. Liu, Y. Huang, W. Ge, W. Mo, Y. Wang, F. Yan, K. Sun, B. Xiong, Z. Li, and J. Guan, “A 3.7-nW 248-ppm/°C Subthreshold Self-Biased CMOS Current Reference,” *IEEE Transactions on Very Large Scale Integration (VLSI) Systems*, vol. 33, no. 7, pp. 2024–2028, Jul. 2025, doi: 10.1109/TVLSI.2025.3546730.
- [8] C. Casañas, A. Alvandpour, A. Saberkari, A. F. Ponchet, R. Moreno, O. Saotome, I. Söderquist, and L. Compassi-Severo, “An 1-μA, 25 ppm/°C, PVT Resilient Resistor-Less CMOS Current Reference,” *Microelectronics Journal*, vol. 166, Art. no. 106894, Dec. 2025, doi: 10.1016/j.mejo.2025.106894.
- [9] I.-F. Lin, Y.-C. Tsai, H.-L. Lin, and Y.-T. Liao, “An 18-nW CMOS Current and Voltage Reference Circuit With Low Line Sensitivity and Wide Temperature Range,” *IEEE Solid-State Circuits Letters*, vol. 7, pp. 179–182, 2024, doi: 10.1109/LSSC.2024.3407583.
- [10] B. Razavi, *Design of Analog CMOS Integrated Circuits*, 2nd ed. New York, NY, USA: McGraw-Hill, 2017, ch. 12.

早前那篇 [Reference Current Generation Methods](<AnalogIC/Reference Current Generation Methods.md>) 里整理了 beta-multiplier 的平方律推导和电源灵敏度表达式，本文的 A 架构就是那套结构的 T28 尺寸优化版，两篇可以对照着看。
