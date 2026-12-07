# EG617(r=12) 独立交付审计

**结论：PASS。** 对任意从完全图 K145 的边到十二元颜色集合的函数，存在恰好 13 个顶点和一种颜色，该顶点集内部的每条边都没有这种颜色。Lean 根定理没有参数或额外假设。两次新的干净 Linux 构建分别检验了固定提交的源码导出和最终 ZIP 的确切字节。本报告是自动化审计；外部数学家同行评审仍属未验证。

## 验收记录

| 项目 | 结果 | 固定输入、实测结果与证据 |
|---|---|---|
| 原命题和量词 | PASS | 证明提交 `144a197af947420a0ef57d2bfe0866abe2d67d0f`。根类型及正向命题均经实际 elaboration，正向表述另以显式类型的 Lean example 检验。[根输出](evidence/root-output.txt) |
| 整表及其适用性 | PASS | 同一提交的图归纳与有限网格共同证明 soundness。独立 Python 重算全部 1,752 格及 144 个外层组合，差异 0。[整表记录](evidence/replay.json) |
| 根公理与源码 | PASS | 原项目审计 557 项。根传递公理恰为 propext、Classical.choice、Quot.sound。115 个原项目输入与 Git blob 相同，109 个项目源码及配置 SHA-256 与独立 runner 的输出相同。原脚本检查 Lean 注释和字符串之外的禁项；额外逐文件扫描检查显式 sorryAx、ofReduceBool、trustCompiler、extern、mkSorry、addDecl、run_tac 等路径。唯一额外词法匹配是注释中的英文 constant。[扫描](evidence/source-audit.json) · [逐文件 SHA-256](evidence/SOURCE_SHA256) |
| 原始仓库构建 | PASS | 首次与第二次分别确认 job 成功，后者多出根类型和公理步骤。另从固定 Git 树导出，在无项目 .lake/.olean 的 Ubuntu 24.04.5 x86_64 runner 执行原 build-linux.sh，退出 0。[首次 job](evidence/47799668675-jobs.json) · [二次 job](evidence/47801519091-jobs.json) · [新导出构建原始输出](evidence/clean-build.log.gz) |
| 最终 ZIP 解压复建 | PASS | 第二台 runner 校验外部 ZIP 哈希，解压到新建临时目录；verify.sh 校验内部全部文件，再独立执行全套构建、审计、表重算与根依赖遍历。日志末尾 EG617_ARCHIVE_REBUILD_PASS 557、AUDIT_EXIT_CODE=0。[原始输出](evidence/exact-zip-rebuild.log.gz) · [步骤](evidence/47804038413-jobs.json) |
| 论文编译 | PASS | 从最终论文源 ZIP 解压，核对内部校验表，再运行 pdfLaTeX、BibTeX、三遍 pdfLaTeX，五次退出码均为 0。38 页，10 条参考文献。最终 LaTeX 日志无未定义、重复引用或 overfull box；检查全部页面渲染和五个数学表格。署名保持 Qiankai Tong。[编译记录](evidence/latex-build.txt) · [TeX 日志](evidence/main.log) · [BibTeX 日志](evidence/main.blg) · [数值记录](evidence/manuscript-tables.json) |
| 论文与 Lean 对齐 | PASS（所列范围） | 九节原稿逐节比对；核心结论、不同证明路线和未逐句形式化的主张在映射表分别注明。映射逐声明链接到固定源码和行号，标示是否在根依赖闭包中。[论文映射](PAPER_LEAN_MAP.md) · [修订记录](CHANGELOG.md) |
| 所有依赖全源码重编、历史手稿每一行的形式化、优先权、出版与外部同行评审 | 未验证 | 使用了官方预编译依赖缓存。审计对象是固定 r=12 根命题及所列路线，没有为这些其他事项作认证。 |

## 版本与实际执行

工作分支读回 HEAD 为 `d991fbee1bd1541263111f26b3c87ec41e3c45b4`。相对第二次复验只新增 ROOT_REPRODUCTION.md 和 lean_root_reproduction.json。采用用户指定的第二次复验提交，从而使交付精确对应已运行的工作流。相比首次证明提交 `7e2cd9003b0acb82b72cdf26da9300a130963d5f`，第二次仅新增 32 行 CI 验收步骤和 15 行说明；原数学输入相同。[首次至复验](evidence/diff-144a197a.json) · [复验至分支 HEAD](evidence/diff-d991fbee.json)

原始两个实际 runner 的完整 **job 日志** 已保留。其旧流程成功时只把重定向构建日志的末尾输出到 job；本轮两次新构建则保存完整构建标准输出和错误输出。新 runner 在临时目录执行 git archive 或 unzip，并执行 bash build-linux.sh 或 bash verify.sh。Linux CI 通过原始输出分块保留原始字节，本地解码后与 runner 打印的 SHA-256 逐一核对。

| 运行 | 检出提交 | 实际结果 |
|---|---|---|
| [原始首次](https://github.com/Icarus-K-Laplace/EG617-r12-proof/actions/runs/47799668675) | 7e2cd9003b0acb82b72cdf26da9300a130963d5f | [成功 job 全日志](evidence/47799668675-job.log.gz) |
| [原始复验](https://github.com/Icarus-K-Laplace/EG617-r12-proof/actions/runs/47801519091) | 144a197af947420a0ef57d2bfe0866abe2d67d0f | [成功 job 全日志](evidence/47801519091-job.log.gz) |
| [独立源码导出](https://github.com/Icarus-K-Laplace/EG617-r12-proof/actions/runs/47802568479) | 1732010b7a401c8a6b2636039caa87bf64c0b072 | 对固定证明提交构建。原始构建输出 SHA-256 `f6d89eaffd91d8b206d62c8dba587db2b7d790c82188f8c3747f0fdd3db52da6` |
| [最终 ZIP 复建](https://github.com/Icarus-K-Laplace/EG617-r12-proof/actions/runs/47804038413) | 7b6dca78c0938f6abb4268b5ae7b3bc3fb9a3e89 | 原始构建输出 SHA-256 `25a54c7169f931cb99f44f3d4b17c7a203aefec5fedfd5b13d127d75f0a4b55c` |

Linux 编译器为 Lean 4.35.0，commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`；下载的官方 Linux tar.zst SHA-256 为 `7289597a44543246c9227b8cae501767e095ce17f6d448b95fc4a8dc97268f6d`。Mathlib 为 `56a005855ea17e0b0958f73ec801ae140b0a1679`。九个依赖 HEAD 均与 lake-manifest.json 一致。官方 Mathlib cache 工具按锁定输入取得所需预编译导入。信任边界包括 Lean 发布二进制及其内核、已取得的依赖对象与运行环境；EG617 工程自身两次均从源码编译。ZIP 内 README、LEAN_GUIDE、依赖图和 verify.sh 给出完整复跑入口。

## 从根逆查

1. **题意。** 在原题取 r=12 得到 145、12、13。Vertex 与 Color 分别是 Fin 145、Fin 12，边是无序非对角二元组。Inside 要求两个端点都在所选集合中。EdgeColoring 允许任意赋色函数，无满射、正则性、颜色等分或其他图条件。ValidColoring 对每个 13 集及每种颜色要求存在该色内部边。根定理否定存在这种染色，originalProblem_iff_missingColor 把它变为用户要求的正向形式。[原题表述](https://www.erdosproblems.com/search_bib/Er99?sources_only=1) · [原文](https://www.renyi.hu/~gyarfas/Cikkek/92_splitandbalanced.pdf) · [Lean 实际输出](evidence/root-output.txt)
2. **染色归约。** 从最少色的 870 上限和每个诱导子集的 D 上限出发。一般分支按度和不交 12 团打包。12-正则时，有 12 团则将其补集送入普通索引 11 的预算；无 12 团时，132 点、独立数至多 11、边数至多 781。表给出同一类至少 787 边。
3. **表的数学含义。** simpleTableSoundOfChecks 对独立数上界作强归纳。front_context_transport 将诱导子图重新嵌回原染色，因此阶数门槛，特别是 contextual_R449_empty，适用于真实顶点集。闭壳缺边与度过量给精确总账。缺边对或缺边三角形使公共非邻域分别降两级或三级；三角形还受扩充核心的遗传 cap。无三角形的两个不交对，其四端点由 Mantel 至多有四条缺边。35 点 211 下限来自 cover_R335_edges_ge_211。每个量均由实际图的假设导出。
4. **有限网格。** 0≤a≤11、0≤n≤145。所有非零秩的 n 和 h<n 均接受行检查。数字表是候选数据。零、顺序、逐行及外层条件在 Lean 用核归约检查并应用于归纳。域内 none 表示某实际图若存在，则归纳给其核心一个已定义条目，父行强制超过 D(n) 或违反已证阶数门槛。域外访问也会返回 none，域外没有此数学结论。独立程序以公式生成整表后再与字面量比较，共 924 个有限值、828 个不可行值，核对 64,619 个有定义核心的候选行。唯一普通存活项为 (d,j,a,n)=(11,6,5,61)，下界 397、预算 408。没有把外部程序结果作为 Lean 前提。
5. **61 点终局。** 根只需 408 上界。cover_61_low_degree 分度 12 和度至少 13，后者再分 ≤407 与 =408。等于 408 的证明实际使用正则点的团和三点行几何。随后从低度顶点选 49 个真实非邻点，以同一原染色的 contextual_R449_empty 矛盾。具名 COVER_verified 是两种指定能量下的推论。单根项目常量闭包记录 1,748 个常量（其中 1,207 个 private），包含声明类型及实际证明体；公理命令另跨越 Mathlib 检查传递公理。[完整 ROOT_EDGE 记录](evidence/exact-zip-rebuild.log.gz)
6. **原稿与替代路线。** 全九节原稿入口为 `PAPER/main.tex`，源自 `03ba14ecc2bc34c0ae2e0141dedc953755d02521`。已逐项映射 35/36/37 门槛、47/48 边数下限、E286、壳层账、终局与根定理。原稿的 Brooks、79 边 second-Turán 估计、直接低边数排除、charge-20 分类和 COVER 中部分枚举保留各自范围。逐项复核 §2 的 cap、§5 的团大小与 §6 的十轨道、七个标量极小值及等号、§8 的 q27/q28 表；重跑历史有限检查得到 2 和 8 个规范状态、81,920 次子集检查。有限重播不替代这些历史证明中未逐句审查的解析论证。[标量和轨道](evidence/manuscript-tables.json) · [COVER 记录](evidence/cover-replay.json) · [h12 记录](evidence/h12-replay.json)

## 交付校验

| 文件 | SHA-256 |
|---|---|
| EG617_r12_Lean_Verified_144a197af947420a0ef57d2bfe0866abe2d67d0f.zip | `c4fda1341be4d356532c603a8bcdd4aef200263b7ff39b20ce5a91e5c2301972` |
| PAPER.pdf | `8c7dd3a3d51e2c6cda556541de6997f242895524b02f2ebbff325f73d5734e6a` |
| EG617_r12_Paper_Source_144a197a.zip | `9281070e834088c82fa72ac12e1f2c4fb7589f905f1d7ac3b8817efe64a15adf` |

本报告自身的校验值见同目录 SHA256SUMS。交付只写入新分支 `workstream/r12-final-independent-audit-144a197a-20261207`。
