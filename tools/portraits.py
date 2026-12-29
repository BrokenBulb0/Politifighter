"""Build a source index for Pages and a separate, local-only photo study."""
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import re
import shutil
from urllib.parse import urlsplit
import zipfile

ROOT = Path(__file__).resolve().parents[1]
REF = ROOT / 'references'
LOCAL = ROOT / 'builds/referencias'
INDEX = REF / 'FOTOS.md'
TEMPLATE = ROOT / 'web/references.html'


def read(path):
    return json.loads((ROOT / path).read_text(encoding='utf8'))


def catalog():
    roster = {p['id']: p for p in read('data/roster.json')}
    fighters = {p['roster_id']: p['id'] for p in read('data/league.json')['kits']}
    records = read('references/PORTRAITS.json')
    assert len(records) == len(roster) == 71
    assert {r['id'] for r in records} == set(roster)
    views, files, countries = set(), set(), Counter()
    result = []
    for item in records:
        key = item['id']
        p = roster[key]
        countries[p['iso3']] += 1
        assert len(item['study']) >= 75 and item['period']
        assert len(item['views']) >= 2 and len({v['page'] for v in item['views']}) >= 2, key
        links = []
        for i, view in enumerate(item['views'], 1):
            url = urlsplit(view['page'])
            assert url.scheme == 'https' and url.hostname and not url.username
            assert not any(c in view['page'] for c in '<> "\r\n')
            assert re.fullmatch(rf'{key}-{i:02d}\.(jpg|png|webp)', view['file'])
            assert view['label'].strip() and re.fullmatch('[0-9a-f]{64}', view['sha256'])
            assert view['file'] not in files and view['sha256'] not in views
            views.add(view['sha256'])
            files.add(view['file'])
            links.append(dict(view, source=url.hostname.removeprefix('www.')))
        result.append(dict(item, name=p['name'], country=p['country'], iso=p['iso3'],
                           game=fighters.get(key), views=links))
    assert len(countries) == 35 and min(countries.values()) == 2
    return result


def markdown(records):
    count = sum(len(p['views']) for p in records)
    parts = ['# Archivo visual de las Américas', '',
             f"{count} referencias para {len(records)} personas y 35 países. "
             'La época orienta el diseño y puede diferir del momento de la toma. '
             'Las notas son observaciones de dibujo. Se conserva por separado la referencia escultórica de Vere Bird.',
             '', 'La fuente enlazada es la publicación. La autoría de la foto y sus condiciones de uso '
             'se consultan en cada origen. No se presupone una licencia para distribuir, transformar o '
             'animar las imágenes. El directorio público contiene enlaces e ilustraciones propias. '
             'Las imágenes de consulta quedan fuera del repositorio, los ejecutables y el precaché.',
             '', 'El [inventario](PORTRAITS.json) vincula cada archivo local a su publicación y a la huella SHA-256 '
             'de los bytes que se revisaron. El medio puede modificar o retirar el material.',
             '', '[Abrir el índice interactivo](https://brokenbulb0.github.io/Politifighter/referencias/)']
    country = ''
    for p in records:
        if p['country'] != country:
            country = p['country']
            parts.extend(['', '## ' + country])
        parts.extend(['', f"### {p['name']} · {p['period']}", '', p['study'], ''])
        for view in p['views']:
            url = view['page'].replace('(', '%28').replace(')', '%29')
            parts.append(f"- [{view['label']} · {view['source']}]({url})")
    return '\n'.join(parts) + '\n'


def edition(records, images, local=False):
    atlas = read('data/atlas.json')
    indexed = []
    for entry in records:
        person = dict(entry)
        fighter = person.get('game')
        if fighter:
            data = atlas[fighter]
            key = data.get('sheet', fighter)
            person['art'] = {'src': images[key], 'clip': data['face']}
        fields = ['label', 'page', 'source']
        if local:
            fields.append('file')
        person['views'] = [{k: v[k] for k in fields} for v in entry['views']]
        indexed.append(person)
    payload = json.dumps(indexed, ensure_ascii=False, separators=(',', ':')).replace('<', r'\u003c')
    page = TEMPLATE.read_text(encoding='utf8')
    assert page.count('__FICHAS__') == 1 and page.count('__LOCAL__') == 1
    page = page.replace('__LOCAL__', str(local).lower()).replace('__FICHAS__', payload)
    return page


def public(art):
    records = catalog()
    images = {k:'../'+v for k,v in art.items()}
    return edition(records, images)


def private(records):
    # The folder is top-level gitignored. Never copy it into builds/web or release assets.
    inventory = read(LOCAL / 'procedencia.json')
    images = {}
    atlas = read('data/atlas.json')
    output = ROOT / 'builds/Politifighter-referencias.zip'
    (LOCAL / 'arte').mkdir(exist_ok=True)
    members = [LOCAL / 'procedencia.json', LOCAL / 'index.html', LOCAL / 'inventario.json']
    for person in records:
        for photo in person['views']:
            path = LOCAL / 'fotos' / photo['file']
            assert inventory[photo['file']].startswith('https://')
            assert sha256(path.read_bytes()).hexdigest() == photo['sha256'], path
            members.append(path)
        fighter = person['game']
        if fighter:
            key = atlas[fighter].get('sheet', fighter)
            if key not in images:
                source = ('sur/' + key + '.png' if key != fighter else person['id'] + '/portrait.png')
                images[key] = 'arte/' + key + '.png'
                shutil.copyfile(ROOT / 'assets/fighters' / source, LOCAL / images[key])
                members.append(LOCAL / images[key])
    assert len(inventory) == sum(len(p['views']) for p in records)
    shutil.copyfile(REF / 'PORTRAITS.json', LOCAL / 'inventario.json')
    (LOCAL / 'index.html').write_text(edition(records, images, True), encoding='utf8')
    with zipfile.ZipFile(output, 'w') as archive:
        for path in members:
            archive.write(path, 'Politifighter-referencias/' + path.relative_to(LOCAL).as_posix())
    with zipfile.ZipFile(output) as archive:
        assert len(archive.namelist()) == len(members) and archive.testzip() is None
    print(f'Álbum local verificado · {len(members)} archivos · {output.stat().st_size:,} bytes')


if __name__ == '__main__':
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true', help='rebuild the Markdown source index')
    parser.add_argument('--private', action='store_true', help='verify existing local photos and generate the private album')
    args = parser.parse_args()
    data = catalog()
    if args.write:
        INDEX.write_text(markdown(data), encoding='utf8')
    assert INDEX.read_text(encoding='utf8') == markdown(data), 'python3 tools/portraits.py --write'
    print(f"{len(data)} fichas · {len({p['iso'] for p in data})} países · {sum(len(p['views']) for p in data)} referencias")
    if args.private:
        private(data)
