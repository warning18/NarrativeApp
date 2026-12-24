"""Pop-up frame families A and B by code (Apollo exact), nine-slice 24x24 (slice 8) + buttons. python3 build.py"""
import numpy as np, os
from PIL import Image
H=lambda s:tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
INK=H('090A14'); N0=H('10141F'); N1=H('151D28'); N2=H('202E37'); G1=H('394A50'); G2=H('577277'); G3=H('819796'); G4=H('A8B5B2'); G5=H('C7CFCC'); G6=H('EBEDE9')
R0=H('411D31'); R1=H('752438'); R2=H('A53030'); R3=H('CF573C'); T=(0,0,0,0)
# Take button red: the app's inkRed C1121A (documented exception to Apollo), lighter edge, darker shadow of the same red
K2=H('C1121A'); K3=H('E2353B'); K1=H('82101A'); KP=H('9B0E15'); K0=H('5C0A10')
def canvas(w,h,c=T): 
    a=np.zeros((h,w,4),np.uint8); a[:]=c; return a
def put(a,x,y,c):
    if 0<=y<a.shape[0] and 0<=x<a.shape[1]: a[y,x]=c
def rect(a,x0,y0,x1,y1,c):  # inclusive
    a[y0:y1+1,x0:x1+1]=c
def outline(a,x0,y0,x1,y1,c):
    a[y0,x0:x1+1]=c; a[y1,x0:x1+1]=c; a[y0:y1+1,x0]=c; a[y0:y1+1,x1]=c
def chamfer(a,c=T):  # cut the 4 outermost corner pixels
    h,w=a.shape[:2]
    for x,y in [(0,0),(w-1,0),(0,h-1),(w-1,h-1)]: a[y,x]=c
def save(a,p): Image.fromarray(a).save(p)
# ---------------- A: plain dark frame, pale line, worked corners
def frame_A():
    a=canvas(24,24); rect(a,0,0,23,23,INK); rect(a,1,1,22,22,N0)
    outline(a,2,2,21,21,G4)            # the pale line
    outline(a,3,3,20,20,N1)            # soft inner shade
    # worked corners: a notch in the pale line and an L-shaped double line
    for (cx,cy,sx,sy) in [(2,2,1,1),(21,2,-1,1),(2,21,1,-1),(21,21,-1,-1)]:
        for k in range(1,6): put(a,cx+sx*k,cy-sy*0,G4) 
        put(a,cx-sx,cy,INK); put(a,cx,cy-sy,INK)            # outer notch
        put(a,cx+sx*2,cy+sy*2,G5); put(a,cx+sx*3,cy+sy*2,G3); put(a,cx+sx*2,cy+sy*3,G3)  # inner jewel L
        put(a,cx+sx*1,cy+sy*1,G6)
    chamfer(a); return a
# ---------------- B: dark iron with corner plates and rivets (no rust)
def frame_B():
    a=canvas(24,24); rect(a,0,0,23,23,INK); rect(a,1,1,22,22,G1)
    rect(a,2,2,21,21,N2)                      # 3 px band: light top-left edge, dark bottom-right
    a[1,1:23]=G3; a[1:23,1]=G3; a[22,1:23]=N1; a[1:23,22]=N1
    rect(a,4,4,19,19,INK); rect(a,5,5,18,18,N0)  # inner ink line + dark centre
    # corner plates 8x8 with a rivet
    for (x0,y0) in [(0,0),(16,0),(0,16),(16,16)]:
        rect(a,x0,y0,x0+7,y0+7,INK); rect(a,x0+1,y0+1,x0+6,y0+6,G2); a[y0+1,x0+1:x0+7]=G4; a[y0+1:y0+7,x0+1]=G4
        a[y0+6,x0+1:x0+7]=G1; a[y0+1:y0+7,x0+6]=G1
        put(a,x0+3,y0+3,G6); put(a,x0+4,y0+4,INK)
    chamfer(a); return a
# ---------------- buttons (16x14, slice 4): red take, white outline second, grey disabled; same for every family
def btn_red(pressed=False):
    a=canvas(16,14); rect(a,0,0,15,13,INK); rect(a,1,1,14,12,K2 if not pressed else KP)
    if not pressed: a[1,1:15]=K3; a[1:13,1]=K3; a[12,1:15]=K1; a[1:13,14]=K1
    else: a[12,1:15]=K2; a[1,1:15]=K0; a[1:13,1]=K0
    chamfer(a); return a
def btn_white():
    a=canvas(16,14); rect(a,0,0,15,13,INK); rect(a,1,1,14,12,N0); outline(a,1,1,14,12,G6); chamfer(a); return a
def btn_grey():
    a=canvas(16,14); rect(a,0,0,15,13,INK); rect(a,1,1,14,12,G1); a[1,1:15]=G2; a[12,1:15]=N2; chamfer(a); return a
def close_mark():
    a=canvas(11,11); rect(a,0,0,10,10,INK); rect(a,1,1,9,9,N1); outline(a,1,1,9,9,G3); chamfer(a)
    for i in range(3,8): put(a,i,i,G6); put(a,i,10-i,G6)
    return a
if __name__=='__main__':
    for fam,fr in (('A',frame_A),('B',frame_B)):
        d=f'art/pixellab-popups/{fam}/'; save(fr(),d+'frame_9slice_24.png')
        for n,f in [('btn_take',btn_red),('btn_take_pressed',lambda:btn_red(True)),('btn_second',btn_white),('btn_disabled',btn_grey),('close',close_mark)]: save(f(),d+n+'.png')

# ---------------- C: dark stone blocks with an ember thread line, carved corner blocks
def frame_C():
    a=canvas(24,24); rect(a,0,0,23,23,INK)
    S1=H('2B3B45')  # between G1 and N2 would not be Apollo: use exact Apollo only
    face=G1; hi=G2; lo=N2
    # band: rows/cols 1..4 are stone (4 px). edge slice is columns 8..15, period 8: one block per period.
    def block_h(x0,x1,y0,y1):   # horizontal block
        rect(a,x0,y0,x1,y1,face); a[y0,x0:x1+1]=hi; a[y1,x0:x1+1]=lo
    def block_v(x0,x1,y0,y1):
        rect(a,x0,y0,x1,y1,face); a[y0:y1+1,x0]=hi; a[y0:y1+1,x1]=lo
    # top and bottom edges (mortar = ink at x=8 and x=15 inside the 8..15 slice, so one block repeats)
    for y0 in (1,19): 
        block_h(9,15,y0,y0+3); a[y0:y0+4,8]=INK
        a[y0+1:y0+3,12]=face  # stone grain
        put(a,11,y0+2,G3) 
    for x0 in (1,19):
        block_v(x0,x0+3,9,15); a[8,x0:x0+4]=INK
        put(a,x0+2,12,G3)
    # corner blocks 8x8 with a boss
    for (x0,y0) in [(0,0),(16,0),(0,16),(16,16)]:
        rect(a,x0,y0,x0+7,y0+7,INK); rect(a,x0+1,y0+1,x0+6,y0+6,face); a[y0+1,x0+1:x0+7]=hi; a[y0+1:y0+7,x0+1]=hi
        a[y0+6,x0+1:x0+7]=lo; a[y0+1:y0+7,x0+6]=lo
        put(a,x0+3,y0+3,G4); put(a,x0+4,y0+3,G3); put(a,x0+3,y0+4,G3); put(a,x0+4,y0+4,INK)
    # ink line and ember thread, then the dark centre
    outline(a,5,5,18,18,INK); outline(a,6,6,17,17,R2); rect(a,7,7,16,16,N0)
    for (x,y) in [(6,6),(17,6),(6,17),(17,17)]: put(a,x,y,R3)   # thread bright at its corners
    chamfer(a); return a
def stone_buttons(d):
    # same buttons as the others, in stone: red take with a stone rim
    for n,f in [('btn_take',btn_red),('btn_take_pressed',lambda:btn_red(True)),('btn_second',btn_white),('btn_disabled',btn_grey),('close',close_mark)]: save(f(),d+n+'.png')
def iron_buttons(d):
    def rivet(a):
        for (x,y) in [(2,2),(13,2),(2,11),(13,11)]: put(a,x,y,G5)
        return a
    save(rivet(btn_red()),d+'btn_take.png'); save(rivet(btn_red(True)),d+'btn_take_pressed.png'); save(rivet(btn_white()),d+'btn_second.png'); save(rivet(btn_grey()),d+'btn_disabled.png')
if __name__=='__main__':
    save(frame_C(),'art/pixellab-popups/C/frame_9slice_24.png'); stone_buttons('art/pixellab-popups/C/'); iron_buttons('art/pixellab-popups/B/')

# ================= family B, the finished set (the user's choice, 24 Dec) =================
def sheet_B():
    """Bottom sheet: top corners + top edge + side edges, open bottom. 24x16: slice 8 on the top, 8 left and right, none at the bottom."""
    f=frame_B(); a=f[:16].copy()      # rows 0..15: top corners/edge, then the side edges and centre
    # the bottom row of the crop is a normal middle row (stretchable), so nothing closes the sheet
    return a
def notice_B():
    """Thin one-line notice, 16x12, slice 4: ink line, iron band lit top-left and shaded bottom-right (both ends read), dark centre."""
    a=canvas(16,12); rect(a,0,0,15,11,INK); rect(a,1,1,14,10,G2); a[1,1:15]=G4; a[1:11,1]=G4; a[10,1:15]=G1; a[1:11,14]=G1
    rect(a,2,2,13,9,INK); rect(a,3,3,12,8,N0)
    put(a,1,1,G5); put(a,14,10,N2)
    chamfer(a); return a
def tooltip_B():
    """Tooltip body, 16x16, slice 5: ink line, a 1 px iron line, dark centre; tail is separate."""
    a=canvas(16,16); rect(a,0,0,15,15,INK); rect(a,1,1,14,14,G2); a[1,1:15]=G4; a[1:15,1]=G4
    rect(a,2,2,13,13,N0); put(a,1,1,G5); put(a,14,1,G2); put(a,1,14,G2); put(a,14,14,G1)
    chamfer(a); return a
def tooltip_tail_B():
    """The pointer, 9x5, points down; its top row sits on the tooltip's bottom edge. Ink outside, the frame's light edge (A8B5B2) along both slants, dark inside."""
    a=canvas(9,5)
    for y in range(5):
        x0,x1=y,8-y
        a[y,x0]=INK; a[y,x1]=INK
        if x1-x0>=2: a[y,x0+1]=G4; a[y,x1-1]=G4
        if x1-x0>=4: a[y,x0+2:x1-1]=N0
    return a
def btn_second_pressed_B():
    a=canvas(16,14); rect(a,0,0,15,13,INK); rect(a,1,1,14,12,N2); outline(a,1,1,14,12,G4); chamfer(a)
    for (x,y) in [(2,2),(13,2),(2,11),(13,11)]: put(a,x,y,G5)
    return a
def close_pressed_B():
    a=close_mark(); rect(a,2,2,8,8,N2)
    for i in range(3,8): put(a,i,i,G6); put(a,i,10-i,G6)
    return a
if __name__=='__main__':
    d='art/pixellab-popups/B/'
    save(sheet_B(),d+'sheet_9slice_24x16.png'); save(notice_B(),d+'notice_9slice_16x12.png'); save(tooltip_B(),d+'tooltip_9slice_16.png'); save(tooltip_tail_B(),d+'tooltip_tail_9x5.png')
    save(btn_second_pressed_B(),d+'btn_second_pressed.png'); save(close_pressed_B(),d+'close_pressed.png')
