# ds 对于 Ansys 声学仿真辅助

> 含**模型排查与修复**（几何检查、坏面/坏几何定位、修复建议）、空气域提取、Ansys 谐波声学全流程。

给一个 STEP/STP 模型（如消音器），按本仓库的 **手册 (SKILL.md) + 脚本** 完成 Ansys 2024 R2 **谐波声学** 仿真：
几何诊断 → 空气域提取(OpenCASCADE) → Workbench 导入 → 材料/网格/分析设置 → 声学边界条件 → 求解 → 结果。

## 内容
| 文件 | 说明 |
|---|---|
| `SKILL.md` | 端到端作业手册（流程 / 命令 / 验收 / 避坑）。给 AI agent 或人照着做都行 |
| `scripts/extract_air.py` | **通用**空气域提取：自动识别壳体（圆柱面/轴/半径/长度）→ 造 R_in 圆柱 → 布尔减去内件体 → 写 STEP |
| `scripts/_wk_*.ps1` | Windows UI 自动化小工具：点击/右键/滚轮/键盘/窗口 rect/PrintWindow/截图裁切/枚举窗口/置前 等 |

## 快速开始
```
pip install cadquery-ocp          # OCP (OpenCASCADE) 8.x
python scripts/extract_air.py in.stp out_air.stp
```
输出会打印：每个 solid 面数/体积、识别出的壳体（bore R、轴向、长度 L、起点）、布尔结果（solids/faces/volume/valid）。
验收：BRepCheck valid；体积 ≈ πR²L − 内件体积；结果里有 R 的圆柱面（壳内壁）。

然后按 SKILL.md 第 4~6 节进 Workbench / Mechanical：
- Workbench 右键几何结构 → 替换几何结构 → 浏览到 out_air.stp
- 材料 = Air；网格尺寸按 λ/6（例如 f_max 2000 Hz → 5e-3 m）
- 分析设置勾 范围最小/范围最大/求解间隔
- 入口面 声学→压力 1 Pa；出口面 声学→辐射边界
- ★ 声学区域：几何结构 = 所有几何体（不设会报 "至少需要一个物理区域/需要选择几何结构"）
- 求解 → 声压云图 / 频率响应 声压级

## 注意
- 这是 **Windows + Ansys 2024 R2** 环境写的；SKILL.md / 脚本里的路径（`D:\ansys\ANSYS Inc\v242`、Python 路径、`D:\dsh\ansys_work`）是作者本机路径，换机器请改。
- `extract_air.py` 不依赖具体模型尺寸：轴/半径/长度从几何读取。
- 踩过的坑已写进 SKILL.md 第 8 节（例如：不要用 SpaceClaim GUI 做布尔/抽取/填缝——用 OCP）。

## License
MIT
