import sys
from playwright.sync_api import sync_playwright

GLYPH = '''
<path d="M512 236 L822 486 L822 764 Q822 806 780 806 L244 806 Q202 806 202 764 L202 486 Z"
      fill="#FFFFFF" stroke="#FFFFFF" stroke-width="44" stroke-linejoin="round"/>
<path d="M446 828 V636 a66 66 0 0 1 132 0 V828 Z" fill="#D8A64E"/>
<path d="M262 892 Q512 996 762 892" fill="none" stroke="#D8A64E" stroke-width="38" stroke-linecap="round"/>
'''

def svg(full, scale=1.0):
    bg = '''
    <defs>
      <linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0" stop-color="#12857A"/><stop offset="1" stop-color="#0B3B36"/>
      </linearGradient>
      <radialGradient id="h" cx="0.25" cy="0.15" r="0.7">
        <stop offset="0" stop-color="#FFFFFF" stop-opacity="0.22"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/>
      </radialGradient>
    </defs>
    <rect width="1024" height="1024" fill="url(#g)"/>
    <rect width="1024" height="1024" fill="url(#h)"/>
    ''' if full else ''
    t = f'translate({512*(1-scale)} {540*(1-scale)}) scale({scale})'
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">{bg}<g transform="{t}">{GLYPH}</g></svg>'

with sync_playwright() as p:
    b = p.chromium.launch()
    for name, full, scale, transparent in (
        ('staynest_icon.png', True, 1.0, False),
        ('staynest_icon_foreground.png', False, 0.82, True),
    ):
        pg = b.new_page(viewport={'width':1024,'height':1024})
        pg.set_content(f'<html><body style="margin:0;background:transparent">{svg(full, scale)}</body></html>')
        pg.screenshot(path=name, omit_background=transparent, clip={'x':0,'y':0,'width':1024,'height':1024})
    b.close()
