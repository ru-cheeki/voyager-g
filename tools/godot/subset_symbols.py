# Voyager — rebuilds godot/assets/fonts/UnifontSymbols.otf: the symbols the game uses as icons, cut from GNU Unifont.
#   python3 tools/godot/subset_symbols.py   (needs fonttools and the unifont package: apt install fonts-unifont)
import os
from fontTools.ttLib import TTFont
from fontTools import subset
root = os.path.join(os.path.dirname(__file__), '..', '..')
txt = ''
for f in ['godot/data/data.json'] + [os.path.join('godot/scripts', d, n) for d in ('core', 'ui') for n in os.listdir(os.path.join(root, 'godot/scripts', d))]:
    txt += open(os.path.join(root, f), encoding='utf8').read()
chars = set(c for c in txt if ord(c) > 0x2000)
src = '/usr/share/fonts/opentype/unifont/unifont.otf'
font = TTFont(src)
opts = subset.Options(); opts.layout_features = []; opts.name_IDs = ['*']; opts.notdef_outline = True
s = subset.Subsetter(opts); s.populate(unicodes=[ord(c) for c in chars]); s.subset(font)
font.save(os.path.join(root, 'godot/assets/fonts/UnifontSymbols.otf'))
print(len(chars), 'symbols')
