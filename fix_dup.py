lines = open('C:/Users/hugot/OneDrive/Documentos/ANTIGRAVITY/WEB_MINIDRAMAS_REFACTOR/index.html', encoding='utf-8').readlines()
# Find the duplicate createDefaultHerenciaSeries
for i, line in enumerate(lines):
    if i > 1640 and 'function createDefaultHerenciaSeries()' in line and '      function' in line:
        # Check if next line is also the same function
        if i+1 < len(lines) and 'function createDefaultHerenciaSeries()' in lines[i+1]:
            print('Found duplicate at line', i+1)
            # Remove the extra line (the first one)
            lines.pop(i)
            open('C:/Users/hugot/OneDrive/Documentos/ANTIGRAVITY/WEB_MINIDRAMAS_REFACTOR/index.html', 'w', encoding='utf-8').write(''.join(lines))
            print('Fixed duplicate!')
            break