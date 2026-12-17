lines = open('C:/Users/hugot/OneDrive/Documentos/ANTIGRAVITY/WEB_MINIDRAMAS_REFACTOR/index.html', encoding='utf-8').readlines()
# start=1564 (0-indexed line 1565 is }; after GENRE_TEMPLATES)
# end=1649 (0-indexed, line 1650 is createDefaultHerenciaSeries)
# Replace lines[1564:1649] (1565 to 1649 inclusive in 1-indexed)
new_code = '''      };

function createEmptySeries(templateKey) {
  const tpl = templateKey ? GENRE_TEMPLATES[templateKey] : null;
  return {
    id: 'series-empty-' + Date.now(),
    title: tpl ? 'Proyecto ' + tpl.label : 'Proyecto vacío',
    activePartIndex: 0,
    activeStep: 'inicio',
    batchIndex: 0,
    flowProgressiveMode: true,
    ideas: [],
    completedSteps: {},
    config: {
      aspectRatio: '9:16',
      clipDuration: tpl ? tpl.clipDuration : 8,
      maxWords: 18,
      voiceLocale: 'Español Latinoamericano neutro',
      noNarrator: true,
      flowFooter: 'Sin música. Sin texto ni subtítulos.'
    },
    style: {
      preset: tpl ? tpl.preset : 'cinematic',
      lighting: tpl ? tpl.mood : STYLE_PRESETS.cinematic.lighting,
      camera: STYLE_PRESETS.cinematic.camera,
      palette: STYLE_PRESETS.cinematic.palette,
      customRules: ''
    },
    locations: [],
    story: { premise: '', moralQuestion: '', coverPrompt: '', coverImageData: null },
    characters: [],
    parts: [{
      id: 'parte-1', number: 1, title: 'Parte 1', summary: '',
      titleIdeas: [], coverBadge: 'PARTE 1', coverHeadline: tpl ? tpl.label.toUpperCase() : 'PROYECTO VACÍO',
      caption: '', hashtags: '', publishStatus: 'Borrador',
      capcutChecklist: [], scenes: []
    }]
  };
}

function createDefaultHerenciaSeries() {
'''
lines[1564:1649] = [new_code + '\n']
open('C:/Users/hugot/OneDrive/Documentos/ANTIGRAVITY/WEB_MINIDRAMAS_REFACTOR/index.html', 'w', encoding='utf-8').write(''.join(lines))
print('Fixed!')