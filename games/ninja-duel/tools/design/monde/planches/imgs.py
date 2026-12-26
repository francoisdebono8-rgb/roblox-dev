import cv2,glob,os
for f in glob.glob('/tmp/mon/s/*.jpg'):
    a=cv2.imread(f);a=a[46:];cv2.imwrite('i/'+os.path.basename(f),cv2.resize(a,(1300,int(a.shape[0]*1300/a.shape[1])),interpolation=cv2.INTER_AREA),[1,88])
D='/home/claude/roblox-dev/games/ninja-duel/docs/design/systeme/maquettes/a-integrer/'
for n in ('creation','choix-maitre','choix-maitre-leaf','choix-maitre-lion','choix-maitre-arrivee','choix-maitre-telephone'):
    cv2.imwrite(f'i/m_{n}.jpg',cv2.imread(D+n+'.jpg'),[1,90])
g=cv2.imread('/tmp/claude-tool-results/9addf9dd-2fba-5cc6-9c14-efcdcc255262/mcp-remote-devices-blob-1798327462236-kz9b3i-f1fc2b0c.jpg');cv2.imwrite('i/dlg.jpg',g[4:456,1026:2044],[1,92])
