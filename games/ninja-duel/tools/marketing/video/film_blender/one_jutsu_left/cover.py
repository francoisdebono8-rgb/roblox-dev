"""thumbnail 1080 x 1920: python3 cover.py picture.jpg out.jpg"""
import sys
sys.argv, A = ['x', 'none'], sys.argv
sys.path.insert(0, '/home/claude/cm/real/edit')
from edkit import *
RD = (255, 92, 64)
f = cv2.imread(A[1])
f = vig(grade(f, 1.07, 1.12), .6)
t = words(['ONE JUTSU', '*LEFT.*'], size=170, big=270, col=RD)
over(f, t, (W - t.width) // 2, 1270)
cv2.imwrite(A[2], f, [1, 94])
