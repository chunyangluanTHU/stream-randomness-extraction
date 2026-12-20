"""Embed the MATLAB vector-PDF fonts; keep unprocessed PDFs for comparison."""
from pathlib import Path
import json
import os
import shutil
import subprocess

ROOT=Path(__file__).resolve().parents[1]
GS=shutil.which('rungs') or shutil.which('gswin64c') or shutil.which('gs')
if GS is None:
    GS='C:/texlive/2026/bin/windows/rungs.exe'
raw_dir=ROOT/'06_Verification/matlab_pdf_before_embedding'
raw_dir.mkdir(exist_ok=True)
records=[]
for rate in [50,80]:
    path=ROOT/f'05_Figures/runtime_alpha{rate}_vector.pdf'
    raw=raw_dir/path.name
    shutil.copy2(path,raw)
    result=subprocess.run([GS,'-dSAFER','-dBATCH','-dNOPAUSE',
        '-sDEVICE=pdfwrite','-dCompatibilityLevel=1.4','-dPDFSETTINGS=/prepress',
        '-dEmbedAllFonts=true','-dSubsetFonts=true','-dCompressFonts=true',
        f'-sOutputFile={path.name}','-c','<</NeverEmbed []>> setdistillerparams',
        '-f',os.path.relpath(raw,path.parent)],cwd=path.parent,capture_output=True)
    assert result.returncode==0,result.stdout+result.stderr
    fonts=subprocess.run(['pdffonts',str(path)],check=True,capture_output=True,text=True).stdout
    images=subprocess.run(['pdfimages','-list',str(path)],check=True,capture_output=True,text=True).stdout
    assert all('yes' in line.split()[3:6] for line in fonts.splitlines()[2:] if line.strip())
    assert not images.splitlines()[2:]
    before=subprocess.run(['pdftotext',str(raw),'-'],check=True,capture_output=True).stdout
    after=subprocess.run(['pdftotext',str(path),'-'],check=True,capture_output=True).stdout
    assert before.split()==after.split()
    records.append(dict(file=path.name,fonts=fonts,raster_images=0,text_preserved=True))
(ROOT/'06_Verification/figure_font_embedding.json').write_text(json.dumps(records,indent=2))
print('Both vector PDFs: all fonts embedded, no raster images, text unchanged.')
