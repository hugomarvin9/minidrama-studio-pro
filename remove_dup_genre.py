lines = open('C:/Users/hugot/OneDrive/Documentos/ANTIGRAVITY/WEB_MINIDRAMAS_REFACTOR/index.html', encoding='utf-8').readlines()
# Remove my duplicate GENRE_TEMPLATES (starts at line 1568, ends before createEmptySeries)
# Find the second GENRE_TEMPLATES (mine)
my_start = None
my_end = None
for i, line in enumerate(lines):
    if i > 1550 and 'const GENRE_TEMPLATES = {' in line and '        familia:' not in lines[i-5:i+5]:
        # This is my second definition (the one with romance, thriller, etc.)
        my_start = i
        break

if my_start:
    # Find the end (the }; before createEmptySeries)
    for i in range(my_start, len(lines)):
        if lines[i].strip() == '};' and 'createEmptySeries' in ''.join(lines[i+1:i+10]):
            my_end = i
            break

print('my_start={0}, my_end={1}'.format(my_start, my_end))

# Remove my duplicate
if my_start is not None and my_end is not None:
    lines[my_start:my_end+1] = ['\n']
    open('C:/Users/hugot/OneDrive/Documentos/ANTIGRAVITY/WEB_MINIDRAMAS_REFACTOR/index.html', 'w', encoding='utf-8').write(''.join(lines))
    print('Removed duplicate GENRE_TEMPLATES')
else:
    print('Could not find duplicate')