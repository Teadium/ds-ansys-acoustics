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
