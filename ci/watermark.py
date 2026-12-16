import sys, re, os
fox = sys.argv[1]
TXT = sys.argv[2]
ok = {}

def patch(path, fn, key):
    p = os.path.join(fox, path)
    if not os.path.isfile(p):
        ok[key] = "file missing"; return
    s = open(p, encoding="utf-8", errors="surrogateescape").read()
    n = fn(s)
    if n is None or n == s:
        ok[key] = "anchor not found"; return
    open(p, "w", encoding="utf-8", errors="surrogateescape").write(n)
    ok[key] = "ok"

def inst(s):
    a = 'ui_print "***   |Installer V:$MOD_DATE|      ***"\n'
    m = re.search(r'^[ \t]*ui_print "\*\*\*   \|Installer V:\$MOD_DATE\|[^\n]*\n', s, re.M)
    if not m: return None
    i, a = m.start(), m.group(0)
    ind = re.match(r'[ \t]*', s[i:]).group(0)
    line = ind + 'ui_print "*** |Unofficial: %s| ***"\n' % TXT
    return s[:i + len(a)] + line + s[i + len(a):]

def splash(s):
    if 'name="wm"' in s: return None
    a = '<font name="recovery" filename="InterDisplay-Regular.ttf" size="52"/>'
    b = '<variable name="rec" value="%screen_h%-320"/>'
    c = '\t\t</page>'
    if a not in s or b not in s or c not in s: return None
    s = s.replace(a, a + '\n\t\t<font name="wm" filename="InterDisplay-Regular.ttf" size="40"/>', 1)
    s = s.replace(b, b + '\n\t\t<variable name="wmy" value="%screen_h%-230"/>', 1)
    t = ('\t\t\t<text style="menu_text">\n'
         '\t\t\t\t<placement x="540" y="%wmy%" placement="4"/>\n'
         '\t\t\t\t<font resource="wm" color="#ffffff"/>\n'
         '\t\t\t\t<text>Unofficial - ' + TXT + '</text>\n'
         '\t\t\t</text>\n')
    i = s.rfind(c)
    return s[:i] + t + s[i:]

patch("vendor/recovery/installer/META-INF/com/google/android/update-binary", inst, "installer")
patch("bootable/recovery/gui/theme/portrait_hdpi/splash.xml", splash, "splash")
for k, v in ok.items():
    print("WM", k, v)
    if v != "ok":
        print("::warning::watermark %s: %s" % (k, v))
