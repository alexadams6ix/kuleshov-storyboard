# uv run --with typst python3 tests/run.py: compiles the template and the test pages with the package of this folder.
import pathlib, shutil, sys, tempfile, typst
here = pathlib.Path(__file__).resolve().parent.parent
with tempfile.TemporaryDirectory() as home:
    place = pathlib.Path(home, 'preview/kuleshov-storyboard/0.1.0')
    shutil.copytree(here, place, ignore=shutil.ignore_patterns('.git', 'docs', 'tests'))
    out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else home); out.mkdir(exist_ok=True)
    for name, source in (('template', here / 'template/main.typ'), ('cases', here / 'tests/cases.typ')):
        pages = typst.compile(str(source), format='png', ppi=110, package_path=home, root=str(source.parent))
        pages = pages if isinstance(pages, list) else [pages]
        for number, page in enumerate(pages, 1): (out / f'{name}-{number}.png').write_bytes(page)
        print(name, len(pages), 'pages')
