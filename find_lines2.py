lines = open('C:/Users/hugot/OneDrive/Documentos/ANTIGRAVITY/WEB_MINIDRAMAS_REFACTOR/index.html', encoding='utf-8').readlines()
for i, line in enumerate(lines):
    if i > 1500 and line.strip() == '};':
        context = ''.join(lines[max(0,i-40):i])
        if 'GENRE_TEMPLATES' in context:
            print('Line {0}: FOUND GENRE_TEMPLATES end'.format(i+1))
            start = i
    if 'function createDefaultHerenciaSeries()' in line:
        print('Line {0}: createDefaultHerenciaSeries'.format(i+1))
        end = i
    if '        return {' in line and i > 1600:
        print('Line {0}: return {{'.format(i+1))
print('start={0}, end={1}'.format(start, end))