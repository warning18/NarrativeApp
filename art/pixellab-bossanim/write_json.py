import json,sys,os
for foe in sys.argv[1:]:
    O='art/handoff/boss-anim/'
    from PIL import Image
    w,h=Image.open(f'assets/visuals/boss_south/{foe}.png').size
    json.dump({"foe":foe,"facing":"south","frame_size":[w,h],"destination":"assets/visuals/boss_south/","clips":{"idle":{"file":f"{foe}_idle_8f.png","frames":8,"fps":6,"loop":"ping-pong (0..7 then 6..1)","frame0":"the current south still"},"attack":{"file":f"{foe}_attack_8f.png","frames":8,"fps":10,"loop":False,"note":"frame 0 is the current south still; back to idle after frame 7"}}},open(f'{O}{foe}_south.json','w'),indent=1)
