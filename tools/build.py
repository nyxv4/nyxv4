#!/usr/bin/env python3
"""Bundles src/ into the flat layout NewMainScript.lua downloads (main.lua, loader.lua, games/, guis/, libraries/, assets/)."""
import os
import re
import shutil

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, 'src')
CATEGORY_ORDER = ['Combat', 'Blatant', 'Render', 'Utility', 'World', 'Inventory', 'Minigames', 'Legit']
OVERLAY_ORDER = ['TextGUI', 'TargetInfo']


def read(path):
	with open(path, encoding='utf-8') as f:
		return f.read().rstrip('\n')


def write(path, text):
	os.makedirs(os.path.dirname(path), exist_ok=True)
	with open(path, 'w', encoding='utf-8', newline='\n') as f:
		f.write(text)


def indent(text, depth=1):
	return '\n'.join(('\t' * depth + line) if line.strip() else line for line in text.split('\n'))


def bundle_game(folder):
	out = read(os.path.join(folder, 'base.lua'))
	categories = [c for c in os.listdir(folder) if os.path.isdir(os.path.join(folder, c))]
	categories.sort(key=lambda c: (CATEGORY_ORDER.index(c) if c in CATEGORY_ORDER else len(CATEGORY_ORDER), c))
	for category in categories:
		for name in sorted(os.listdir(os.path.join(folder, category)), key=str.lower):
			if not name.endswith('.lua'):
				continue
			body = read(os.path.join(folder, category, name))
			if re.search(r'^run\(function\(\)', body, re.M):
				out += '\n' + body
			else:
				out += '\n\nrun(function()\n' + indent(body) + '\nend)'
	return out


def bundle_gui(folder):
	base = read(os.path.join(folder, 'base.lua'))
	init = read(os.path.join(folder, 'init.lua'))

	libnames = sorted(f[:-4] for f in os.listdir(os.path.join(folder, 'libraries')) if f.endswith('.lua'))
	libs = '\n\n'.join(read(os.path.join(folder, 'libraries', n + '.lua')) for n in libnames)
	libs += '\n\nvape.Libraries = {\n' + ''.join('\t%s = %s,\n' % (n, n) for n in libnames) + '}'

	overlays = [f[:-4] for f in os.listdir(os.path.join(folder, 'overlays')) if f.endswith('.lua')]
	overlays.sort(key=lambda n: (OVERLAY_ORDER.index(n) if n in OVERLAY_ORDER else len(OVERLAY_ORDER), n))
	overlay_text = '\n\n'.join('run(function()\n' + indent(read(os.path.join(folder, 'overlays', n + '.lua'))) + '\nend)' for n in overlays)
	init = replace_marker(init, '--Overlays', overlay_text)

	components = sorted(f[:-4] for f in os.listdir(os.path.join(folder, 'components')) if f.endswith('.lua'))
	component_text = 'components = {\n' + '\n'.join(
		'\t%s = function(props, children, api)\n%s\n\tend,' % (n, indent(read(os.path.join(folder, 'components', n + '.lua')), 2))
		for n in components
	) + '\n}'

	base = replace_marker(base, '--Libraries', libs)
	base = replace_marker(base, '--Init', indent(init))
	base = replace_marker(base, '--Components', component_text)
	return base


def replace_marker(text, marker, replacement):
	token = '\n' + marker + '\n'
	if text.count(token) != 1:
		raise SystemExit('expected exactly one %s marker' % marker)
	return text.replace(token, '\n' + replacement + '\n', 1)


def main():
	for name in ('games', 'guis', 'libraries', 'assets'):
		shutil.rmtree(os.path.join(ROOT, name), ignore_errors=True)

	for game in os.listdir(os.path.join(SRC, 'games')):
		game_dir = os.path.join(SRC, 'games', game)
		entries = [game_dir] + [os.path.join(game_dir, e) for e in os.listdir(game_dir)]
		for entry in entries:
			place = re.match(r'(\d+|universal)\b', os.path.basename(entry))
			if not place:
				continue
			target = os.path.join(ROOT, 'games', place.group(1) + '.lua')
			if os.path.isdir(entry) and os.path.isfile(os.path.join(entry, 'base.lua')):
				write(target, bundle_game(entry))
			elif entry.endswith('.lua') and os.path.isfile(entry):
				write(target, read(entry))

	for gui in os.listdir(os.path.join(SRC, 'guis')):
		write(os.path.join(ROOT, 'guis', gui + '.lua'), bundle_gui(os.path.join(SRC, 'guis', gui)))
		assets = os.path.join(SRC, 'guis', gui, 'assets')
		if os.path.isdir(assets):
			shutil.copytree(assets, os.path.join(ROOT, 'assets', gui))

	for name in os.listdir(os.path.join(SRC, 'libraries')):
		write(os.path.join(ROOT, 'libraries', name), read(os.path.join(SRC, 'libraries', name)))
	for name in ('main.lua', 'loader.lua'):
		write(os.path.join(ROOT, name), read(os.path.join(SRC, name)))


if __name__ == '__main__':
	main()
