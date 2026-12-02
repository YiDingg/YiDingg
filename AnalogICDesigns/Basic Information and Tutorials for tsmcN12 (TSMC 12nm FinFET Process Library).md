# Basic Information and Tutorials for tsmcN12 (TSMC 12nm FinFET Process Library)

> [!Note|style:callout|label:Infor]
> Initially created by YiDingg at 00:50 on 2026-10-10 in Beijing.
> dingyi233@mails.ucas.ac.cn

## 1. 资料总览与学习指引

2026-10 TSMC 12nm 教程：
- 123 云盘：
- 百度网盘：https://pan.baidu.com/s/1sxMXg_6bL5Y6n9AHII5gwA?pwd=8888
- 注：123 云盘中我们可能仅了分享整理后的、需要看的、需要用到的资料，其它原始资料以及尺寸较大的教学视频仅在百度网盘链接中有


``` bash
通过网盘分享的文件：2026-10 TSMC 12nm 教程
链接: https://pan.baidu.com/s/1sxMXg_6bL5Y6n9AHII5gwA?pwd=8888 提取码: 8888 
--来自百度网盘超级会员v3的分享
```


组里提供的资料 (主要来自张老师)：
- FinFET 12nm 版图教程：
    - 18 个 `.mp4` 教学视频：
    - 一个示例 library `tsmc12nm.zip` (不是 PDK)：
    - 三个教学文档
        - `1-基础知识.docx`
        - `2-器件基础知识.docx`
        - `3-DRC规则经验.docx`
- 12nm 56G SerDes IP GDS from Synopys (版图示例):
    - `sb_txrx_aup3ple.gds.gz`：TOP TRX 版图
    - `sb_cm_agp1p5e.gds.gz`：外围公共模块 (PLL, 基准, 偏置)


## 2. T12 版图杂谈


### 2.1 必读 check list


我们先给 mos 管原理图/版图中必调整设置的 check list，然后再逐项解读作用/效果。

原理图中晶体管的设置，以 `nch_svt_mac` 为例 (未提到的一般保持默认即可)：
- 打开 `Display DFM Options = ON`
    1. `DFM_options = DFM` (不选 minRule)
- 打开 `Display Layout Related Parameters = ON`
    2. `leftCnt/rightCnt/innerCnt = ON` (OD 自动连接到 M1)
    3. `polyCnt = (Both/Top/Bottom)` (一般 Both 即可，可按需设置，但必须启用 ON)
        - `polyCntType = nonstaggered`
        - `Connected M1 layer = ON`
    4. `P96 layer = ON` (能开则开)
    5. `CPO layer = Both` (能开则开)
    6. `Symmetry M1 Switch = ON`
    7. `Contact Type = rectangular` (能开则开)


版图：
1. 最小分辨率: 0.001um (已确定)



### 2.2 各条目的具体作用/效果

结合 `MyLib_tutorials_tsmcN12` 中的 cell `tutorial_layout_basic` 来看各层、晶体管各设置的作用/效果：
- **最小分辨率: 0.001um (已确定)**
- DFM: 孔的 DFM (Design for Manufacturability) 要打开，DFM 规则也要打开：打开 DFM 时，包围孔的金属面积会变大，边缘会扇出更多，提高良率 (这里放图)
- fin: 可理解为绝缘竖层，2 个 fin = 1 个有效沟道，4 个 fin = 3 个有效沟道；如图 <div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-10-10-02-17-54_(AAA) Basic Information and Tutorials for tsmcN12 (TSMC 12nm FinFET Process Library).png"/></div>
- M0OD/M0PO layer：当作 M0 看待，只不过一个是连接 OD，另一个是连接 PO
- polyCnt ON > polyCntType = staggered (default) 或者 nonstaggered (推荐)：俯视图中，前者 staggered 是将 via0 打在 PO 上方，后者是将 via0 打在 PO 之间；如图 <div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-10-10-02-34-53_(AAA) Basic Information and Tutorials for tsmcN12 (TSMC 12nm FinFET Process Library).png"/></div>
- polyCnt ON > nonstaggered > connected M1 layer ON/OFF：暂时不知道区别
- P96 layer ON/OFF：能开则开，利于良率 <div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-10-10-02-48-27_(AAA) Basic Information and Tutorials for tsmcN12 (TSMC 12nm FinFET Process Library).png"/></div>
- leftCnt/rightCnt/innerCnt：OD 自动连接到 M1，推荐打开 ON (默认 MD) <div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-10-10-03-03-22_(AAA) Basic Information and Tutorials for tsmcN12 (TSMC 12nm FinFET Process Library).png"/></div>
- CPO: only necessary for fL<=20n, 大于此值也可以 ON 但不知道是好是坏；Cut Poly，poly 切割层，也即一层专门用来 "把多余 poly 切断" 的掩模层 <div class="center"><img src="https://imagebank-0.oss-cn-beijing.aliyuncs.com/VS-PicGo/2026-10-10-03-23-40_(AAA) Basic Information and Tutorials for tsmcN12 (TSMC 12nm FinFET Process Library).png"/></div>
- Symmetry M1 Switch：推荐打开 ON (默认 OFF)，打开后 OD 上下两侧 M1 才对称
- length 可选值：
    - `nch/pch_svt_mac`: 16n/18n/20n/36n 以及 72n~240n 的任意值 (step_min = 1nm)
    - `nch/pch_lvt_mac`: 

### 2.3 AI 解释各条目的具体作用/效果

下面是 AI 的解释 (2026.12.03)：

这一块是 pcell 的 `layout_display` 参数 (标题就是 "Display Layout Related Parameters")。它本身是**总显示开关**：OFF 时整块参数隐藏、按默认值画；ON 时才显示下面的逐项开关。**只要字段有值，就在版图里生效**，开关只决定你能不能看到和改。

下面按功能分组，逐条说明作用和改动后果。

## A. OD 端头的过渡 dummy poly

| 条目 | 作用 | 改了的影响 |
|---|---|---|
| `Left_Pode` / `Right_Pode` | 在左/右 OD 立边盖 PODE 假栅 | 关掉后该侧 OD 立边没有 poly 覆盖，违反 PODE.R.1 (OD 立边必须被 PO 与 PODE/CPODE 完整包住)；与邻胞对接时若对方已画，关掉可避免重复/间距冲突 |
| `First_Left_Dummy` / `First_Right_Dummy` | PODE 外侧第一根 dummy poly | 少一根假栅，改变端头 poly 图形与密度，可能触发 PODE.R.12 / CPODE 间距规则 |
| `Second_Left_Dummy` / `Second_Right_Dummy` | 第二根 dummy poly | 同上，影响更外圈；对寄生和图形密度影响很小 |
| `Left_Dummy_MD_Num` / `Right_Dummy_MD_Num` (默认 2) | dummy poly 区上画几根 MD (M0_OD) 条 | 减少会改变端头 OD/MD 图形、密度与局部电容；一般保持 2 |

这几项纯版图图形，不影响器件模型与网表，但会影响 DRC、PEX 寄生和 CMP/密度。

**B. 源漏接触**

| 条目 | 作用 | 改了的影响 |
|---|---|---|
| `leftCnt` / `rightCnt` (ON / OFF / MD) | 左/右端的源漏接触形态：ON = 完整接触 (MD + VIA0 + M1)，MD = 只画 MD 局部互连、不打孔不上 M1，OFF = 该侧不画接触 | 最危险的一类。OFF 掉唯一接触 → LVS 开路/错连；改 MD 只影响 Rc 与金属层，但会让该端的 M1 连接断开 |
| `Contact Placement` (distribute / minimum) | 接触在源漏上均布，还是只放最少数量 | minimum 减少接触数 → Rc 升高、EM 余量变差、电容略降；distribute 是默认稳妥选择 |
| `Contact Type` (square / rectangular) | VIA0 用方孔还是长方孔 | 长方孔接触面积大、Rc 低，但要满足矩形孔的包边/间距规则 (M1.EN.5.5 等)，DRC 需重跑 |
| `md_stretch(M)` | 把 MD 在默认长度上再拉长 | 改变 MD 与栅/OD 的套准余量和 Rc；留空为默认 |
| `S D swap` | 交换源漏 | 只对非对称器件 (大漏) 有意义；会改变 LVS 报出的 S/D 端序，某些规则检查 (如 ESD) 依赖它 |

**C. 栅接触与端帽**

| 条目 | 作用 | 改了的影响 |
|---|---|---|
| `polyCnt` (OFF / Top / Bottom / Both) | 栅极从哪一端打接触接出 (PO→接触→M1) | OFF 且别处也没接 → 栅极悬空，LVS 直接错；Both 会多占面积、多一份栅电容 |
| `polyCntType` (Staggered / NonStaggered) | 上下都打接触时，两侧接触错开还是对齐 | 影响 M1 走线与匹配对称性；错开利于布线，对齐利于对称 |
| `Upper_PO_ENDCAP` / `Lower_PO_ENDCAP` (默认 0) | 在上/下端额外加的 PO 端帽长度 | 加长会改变 CPODE/PODE 间距与栅电容，且更容易和邻胞冲突；默认 0 通常最省面积 |

**D. 工艺层的画/不画**

| 条目 | 画的层 | 改了的影响 |
|---|---|---|
| `Imp layer` (ON) | 注入层 (LDD/halo 等) | 关掉版图上就没有注入图形，DRC 可能报缺层；不建议关 |
| `Vt layer` (ON) | VT 调整注入层 | LVS 可能靠它识别器件 flavor；关掉有认错器件的风险 |
| `LVS Dummy layer` (OFF) | 208/1 "Dummy layer for compact model devices" | 打开等于告诉 LVS"这是紧凑模型器件"，普通管子打开会干扰提取，只在特殊结构用 |
| `P96 layer` (OFF) | PO_P96 标记层 | 只给 P96 宽 poly 特殊图形用；普通管子打开会造成误标 |
| `Fin Boundary layer` | FINFET_boundary 标记 | 与 fin 相关 DRC/PEX 检查有关；关掉可能漏检 |
| `CPO layer` (None / Both / Top / Bottom / Auto) | 连续 poly 在 OD 上的 CPO/CPODE | 决定与邻胞拼接处是否补 CPO；选错会违反 CPODE.S.1 系列，Auto 交给 pcell 判断 |
| `CMD layer` (OFF / Auto) | MD 切断层 | Auto 按需画；手动改容易造成 MD 图形与 DRC 不符 |

**E. LVS 标记、对称与杂项**

| 条目 | 作用 | 改了的影响 |
|---|---|---|
| `Poly Pin Connection` (Strong / Weak) | 栅 pin 的连接强度：Strong = 直接相接，Weak = 通过弱连接识别 | 改 Weak 可能让 LVS 把栅当成未接或弱接，出现 mismatch；匹配/大阵列里才按需用 |
| `Finger Layer Switch` (OFF/ON) | 画 208/2 "multi-finger devices" 标记层 | 给 LVS/寄生工具标记多指器件；多指大管需要时打开，普通管打开是多余图形 |
| `Symmetry M1 Switch` (ON/OFF) | 强制 M1 关于器件中心对称 | 匹配对有用；会改变走线和面积，也可能引入新的 M1 间距问题 |
| `Change DMYPO type` | 选 dummy poly 的类型/形态 | 一般留空用默认；改错会与 DRC 的 dummy poly 规则不符 |
| `Text size` (0.02) | 版图文字标注的字高 (µm) | 纯显示，改大改小都不影响 DRC/LVS/寄生 |

**三条通用结论**

1. **A、B、C 三组是真实几何**，改了就会动 DRC、LVS 连通性和 PEX 寄生；D、E 两组多数只是"画不画某一层/标记"，主要影响 DRC/LVS 识别。
2. 最不该随手动的是 `leftCnt` / `rightCnt`、`polyCnt`、`Poly Pin Connection` 和 `Vt layer`，这四项直接决定 LVS 能不能认对。
3. 任何一项改完，DRC、LVS、PEX 都要重跑；pcell 只影响版图，原理图网表不变。

以上层号 (208/1、208/2、PO_P96 等) 取自 22124 上 `Calibre/lvs/calibre.lvs` 的 `LAYER MAP` 段，参数取值与默认值取自 `iPDK_Patch.../tsmcN12/<cell>/data.dm`；pcell 内部对个别开关的具体画法 (如 Weak 连接的具体几何) 属于编译代码，未逐形状实测。




## 3. INV 反相器版图教程




## 4. 常见 DRC/LVS 问题








