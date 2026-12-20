---
name: ansys-harmonic-acoustics
description: "Ansys 2024 R2 谐波声学(声学)仿真的端到端能力: 给 STEP/STP 自动诊断并修复模型(几何检查/问题排查)、OpenCASCADE 提空气域、Workbench/Mechanical 自动设置(材料/网格/分析设置/声学边界/声学区域)、求解并取结果。"
---

# Ansys 谐波声学 端到端手册

## 0. 原则
- 自己动手做完，不要让用户点 UI。
- 几何/布尔 用 Python + OpenCASCADE (cadquery-ocp / OCP)。**不要**用 SpaceClaim GUI 做布尔/抽取/填缝 —— 会卡死。
- Workbench / Mechanical 的 UI 操作用 run_code 里的 win_bash 调 PowerShell 点击脚本 + PrintWindow 验证。
- 每一步先截图确认状态；求解失败第一时间看 Mechanical 的「消息」面板（错误原文）。

## 1. 环境
- Ansys 2024 R2: `D:\ansys\ANSYS Inc\v242`
  - Workbench: AnsysFWW.exe；Mechanical: AnsysWBU.exe；SpaceClaim 尽量不用
- Python: `C:\Users\ASUS\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\python\python.exe`
- 已安装 `cadquery-ocp`（OCP 8.0.1.1）；缺了就先 `python -m pip install cadquery-ocp`
- 工作目录: `D:\dsh\ansys_work`
- 辅助 PowerShell 脚本（随 skill 附带 scripts/ 或仍在 D:\dsh\ 下）：
  `_wk_rect.ps1 <hwnd>` 取窗口 rect；`_wk_printwin.ps1 <hwnd> <out.png>` 抓窗口；`_wk_shot.ps1 <out.png>` 全屏；
  `_wk_click.ps1 x y` / `_wk_rclick.ps1` / `_wk_ctrlclick.ps1` / `_wk_dblclick.ps1` / `_wk_hover.ps1 x y ms` /
  `_wk_key.ps1 <vk> <n>` / `_wk_ctrla.ps1` / `_wk_wheel.ps1` / `_wk_fg2.ps1 <hwnd>` / `_wk_enum.ps1 <pid>` / `_wk_crop.ps1`
- **坐标换算**: 屏幕坐标 = 窗口 rect 左上 + 局部像素。窗口会被拖动/缩放，每次操作前重新 `_wk_rect.ps1 hwnd`。

## 2. 几何诊断 (OCP)
- STEPControl_Reader → OneShape() → 枚举 SOLID：每个 solid 打印 面数、体积、圆柱半径列表。
- 典型消音器：内件体(数百面) + 壳体(面少：两个半径成对的圆柱面 R_out/R_in + 端面平面)。
- 若只有 1 个 solid 或没有壳 → 可能模型本身就是封闭空气域，直接进第 4 步；不要硬套。
- 若面几何有问题（SpaceClaim Check Geometry 报错 / 网格卡死/检查边数字暴涨）→ 是几何问题不是网格参数，先修几何。

## 3. 空气域提取 — scripts/extract_air.py
用法: `python extract_air.py in.stp out.stp`
逻辑(通用，不写死尺寸):
  - 找壳体 solid：面数少、圆柱半径恰为 2 个大半径；
  - 从圆柱面的 axis (BRepAdaptor_Surface→Cylinder→Axis) 取轴心位置与方向；bbox 投影得长度 L；内半径 R=min(两半径)
  - `BRepPrimAPI_MakeCylinder(gp_Ax2(p0, dir), R, L)` 造实心圆柱 → 对每个内件体 `BRepAlgoAPI_Cut`
  - STEPControl_Writer 写 out.stp；打印 solids/faces/volume/valid
验收: BRepCheck valid；结果体积 ≈ πR²L − 内件体积；结果里应含 R 的圆柱面(壳内壁)。

## 4. Workbench 导入/替换
- 若已有 project + 谐波声学系统：右键 C 几何结构 cell →「替换几何结构」→「浏览…」→ 选 out.stp → 弹 `Upstream data needs to be re-read` 点「是」。
- 然后双击 D 的「模型」进 Mechanical（窗口标题 D: 谐波声学 - Mechanical）。
- 在 Mechanical: 右键「几何结构」→「更新」; 视口应显示空气体；用 F7(进行适当尺寸缩放) 适合窗口。
- 确认几何: 树里几何结构下 2 个 body；尺度(比例条)应正确（m）。

## 5. Mechanical 设置（谐波声学）

> 下面的数字(20 Hz / 2000 Hz / 10 点 / 5e-3 m / 2 个 body)都是示例，按模型和需求调整；脚本不依赖本模型的具体尺寸。
1) 材料: 选中体 → 详细信息→材料→赋值 = Air。
2) 网格: 右键 网格 → 插入 尺寸，单元尺寸按 λ/6: 340/f_max/6，例如 2000 Hz → ≤28mm，取 5e-3 m；右键 网格 → 生成网格。
3) 分析设置（谐波声学）:  Frequency spacing 线性；**勾选** 范围最小(20 Hz) / 范围最大(2000 Hz) / 求解间隔(10，想密就 30~50)。未勾不生效。
   ⚠ 谐波声学没有「大变形/非线性效应」字段（那属于结构分析）。
4) 边界条件: 右键 谐波声学 → 插入 → 声学 → 「压力」(Acoustic Pressure)=1 Pa 选入口面；「辐射边界」选出口面。其余面默认刚性壁。
5) ★ 声学区域(Acoustic Region): 它的「几何结构」必须选上，否则求解报错：
   `您至少需要一个物理区域才能继续执行求解。` / `这种声学载荷应在声学区域上定义。` / `需要选择几何结构。`
   修法: 选择过滤器切到「体」(工具栏 模式▾ 右边那排小立方体图标里的绿色立方体) → Ctrl+A → 显示 `已选择 2 几何体 体: ...m³` → 详细信息点「应用」→ 变成「所有几何体」。
6) 求解: 右键 谐波声学 → 求解。成功 = 求解(D5) 绿勾、消息 0 错误。

## 6. 结果
- 云图: 右键 求解 → 插入 → 声学 → 声压；详细信息「频率」默认最后的 → 勾选频率改成 1000 → 右键 评估所有结果。
- 曲线: 右键 求解 → 插入 → 频率响应 → 声学 → 声压级 → 几何结构选出口面(先把过滤器切到「面」) 或 所有几何体 → 评估 → 频率曲线。
- 「频率响应」里的 频率范围=使用父级，自动跟随分析设置。
- 消声量 TL: 需出口声功率与入射功率比；先看出口面 SPL。

## 7. UI 自动化要点
- Mechanical 右键菜单: 先在 PrintWindow 图里量像素 → +rect 原点 → screen。菜单项坐标相对光标。
- 选择过滤器图标在工具栏「模式▾」右侧(若干小立方体；蓝框=当前激活)。要选面/体切换相应图标。
- 树节点/细节行 可以在 PrintWindow(1440x753 或 960x1032 — 窗口大小会变) 中量取，再 + rect。
- 文本输入(文件对话框)用 clipboard 或 SendKeys；路径中的反斜杠要用 [char]92。

## 8. 已确认的坑（别走）
- ❌ SpaceClaim「组合」选切割器 / 填充补片 / 拼接 / 体积抽取 —— 数小时无稳定结果，改用 OCP。
- ❌ 依赖用户手动点 UI。
- ❌ 在谐波声学里找大变形/非线性效应。
- ❌ 声学区域几何未设就求解。
- ❌ 网格卡死时反复调网格参数 (根因是几何)。
- ⚠ 替换几何后 旧 BC 的 scoping 可能丢 (警告: 几何结构更新过程中...丢失范围附件) → 检查 压力/辐射边界 的面。
- ⚠ 长度单位警告 (更新后的模型使用的长度单位与原始模型不同...) → 确认尺寸比例。

## 附錄: extract_air.py 全文 (scripts/extract_air.py)

```python
# -*- coding: utf-8 -*-
"""Extract the inner air domain from a muffler-like STEP: inner cylinder
   (the shell bore) minus all internal solids.  Needs cadquery-ocp.
   usage: python extract_air.py in.stp out.stp
"""
import sys, math
from OCP.STEPControl import STEPControl_Reader, STEPControl_Writer, STEPControl_AsIs
from OCP.IFSelect import IFSelect_RetDone
from OCP.TopExp import TopExp_Explorer
from OCP.TopAbs import TopAbs_SOLID, TopAbs_FACE, TopAbs_EDGE, TopAbs_VERTEX
from OCP.TopoDS import TopoDS
from OCP.GProp import GProp_GProps
from OCP.BRepGProp import BRepGProp
from OCP.BRepAlgoAPI import BRepAlgoAPI_Cut
from OCP.BRepPrimAPI import BRepPrimAPI_MakeCylinder
from OCP.gp import gp_Ax2, gp_Pnt, gp_Dir, gp_Trsf, gp_Vec
from OCP.BRepCheck import BRepCheck_Analyzer
from OCP.BRepAdaptor import BRepAdaptor_Surface
from OCP.GeomAbs import GeomAbs_Cylinder
from OCP.Bnd import Bnd_Box
from OCP.BRepBndLib import BRepBndLib

def solids_of(sh):
    ex = TopExp_Explorer(sh, TopAbs_SOLID); out = []
    while ex.More():
        out.append(TopoDS.Solid(ex.Current())); ex.Next()
    return out

def faces_of(s):
    n = 0; ex = TopExp_Explorer(s, TopAbs_FACE)
    while ex.More(): n += 1; ex.Next()
    return n

def volume(s):
    p = GProp_GProps(); BRepGProp.VolumeProperties_s(s, p); return p.Mass()

def cyl_faces(s):
    """return list of (radius, axis_location, axis_dir) for cylindrical faces"""
    out = []
    ex = TopExp_Explorer(s, TopAbs_FACE)
    while ex.More():
        f = TopoDS.Face(ex.Current())
        ad = BRepAdaptor_Surface(f)
        if ad.GetType() == GeomAbs_Cylinder:
            c = ad.Cylinder()
            ax = c.Axis()
            loc = ax.Location(); d = ax.Direction()
            out.append((c.Radius(), (loc.X(), loc.Y(), loc.Z()), (d.X(), d.Y(), d.Z())))
        ex.Next()
    return out

def bbox(s):
    b = Bnd_Box(); BRepBndLib.Add_s(s, b)
    mn = b.CornerMin(); mx = b.CornerMax()
    return mn.X(), mn.Y(), mn.Z(), mx.X(), mx.Y(), mx.Z()

def main():
    src, dst = sys.argv[1], sys.argv[2]
    rd = STEPControl_Reader(); rd.ReadFile(src); rd.TransferRoots()
    shape = rd.OneShape()
    ss = solids_of(shape)
    print('solids', len(ss))
    for i, s in enumerate(ss):
        print(' ', i, 'faces', faces_of(s), 'vol %.1f' % volume(s))

    # pick the shell: the solid whose faces are mostly 2 big cylinder radii
    def radii(s):
        return sorted(set(round(r, 4) for r, _, _ in cyl_faces(s)))
    shells = [s for s in ss if faces_of(s) <= 20 and len(radii(s)) == 2]
    if not shells:
        print('no shell-like solid found; radii per solid:',
              [(i, radii(s)) for i, s in enumerate(ss)])
        sys.exit(1)
    shell = shells[0]
    inner = [s for s in ss if s is not shell]

    rr = cyl_faces(shell)
    # group radii; take biggest two
    uniq = sorted(set(round(r, 4) for r, _, _ in rr))
    R = min(uniq[-2:])                      # bore radius (inner)
    # axis: from the largest-radius cylinder face
    r0, loc, d = max(rr, key=lambda t: t[0])
    dx, dy, dz = d
    # bbox extent along the axis
    xmin, ymin, zmin, xmax, ymax, zmax = bbox(shell)
    # project the 8 bbox corners on the axis direction to get extent
    corners = [(x, y, z) for x in (xmin, xmax) for y in (ymin, ymax) for z in (zmin, zmax)]
    proj = [ (c[0]-loc[0])*dx + (c[1]-loc[1])*dy + (c[2]-loc[2])*dz for c in corners]
    tmin, tmax = min(proj), max(proj)
    L = tmax - tmin
    p0 = (loc[0] + dx*tmin, loc[1] + dy*tmin, loc[2] + dz*tmin)
    print('shell: bore R=%.4f  axis=(%.3f,%.3f,%.3f)  L=%.3f  start=(%.3f,%.3f,%.3f)'
          % (R, dx, dy, dz, L, p0[0], p0[1], p0[2]))

    ax2 = gp_Ax2(gp_Pnt(*p0), gp_Dir(dx, dy, dz))
    cyl = BRepPrimAPI_MakeCylinder(ax2, R, L).Shape()
    print('cyl vol %.1f faces %d' % (volume(cyl), faces_of(cyl)))

    arg = cyl
    for s in inner:
        cut = BRepAlgoAPI_Cut(arg, s); cut.Build()
        print('cut done', cut.IsDone())
        arg = cut.Shape()

    res = solids_of(arg)
    print('result solids', len(res))
    for i, s in enumerate(res):
        print(' ', i, 'faces', faces_of(s), 'vol %.1f' % volume(s),
              'valid', BRepCheck_Analyzer(s).IsValid())
    wr = STEPControl_Writer(); wr.Transfer(arg, STEPControl_AsIs)
    print('write', wr.Write(dst) == IFSelect_RetDone, dst)

if __name__ == '__main__':
    main()

```
