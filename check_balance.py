lines = open('C:/Users/hugot/OneDrive/Documentos/ANTIGRAVITY/WEB_MINIDRAMAS_REFACTOR/index.html', encoding='utf-8').readlines()
in_script = False
brace_count = 0
paren_count = 0
for i, line in enumerate(lines):
    if '<script>' in line:
        in_script = True
    if '</script>' in line:
        in_script = False
    if in_script:
        for ch in line:
            if ch == '{': brace_count += 1
            elif ch == '}': brace_count -= 1
            elif ch == '(': paren_count += 1
            elif ch == ')': paren_count -= 1
        if brace_count < 0 or paren_count < 0:
            print('NEGATIVE at line', i+1, 'brace=', brace_count, 'paren=', paren_count)
            print('Line:', line.rstrip()[:150])
            # Show context
            for j in range(max(0, i-5), min(len(lines), i+3)):
                print('  {0}: {1}'.format(j+1, lines[j].rstrip()[:120]))
            break
print('Final: brace=', brace_count, 'paren=', paren_count)