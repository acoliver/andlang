import subprocess, pathlib, os, sys, collections, re
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0,'/tmp'); 
R=pathlib.Path('/Users/acoliver/projects/andlang'); M=pathlib.Path('/tmp/angle')
exec(open('/tmp/angle_convert.py').read().split('def real(')[0].split("os.chdir(R)")[1])  # programs()
os.chdir(R)
progs=programs()
def run(p):
    a=subprocess.run(['/tmp/andc','ir','--error-format=short',p],cwd=R,capture_output=True,text=True)
    b=subprocess.run(['/tmp/andc_angle','ir','--error-format=short',p],cwd=M,capture_output=True,text=True,env=dict(os.environ,ANDLANG_ANGLE='1',ANDLANG_ANGLE_STATS='1'))
    stats=[l for l in b.stderr.splitlines() if l.startswith('angle-stats')]
    berr='\n'.join(l for l in b.stderr.splitlines() if not l.startswith('angle-stats'))
    tries=sum(int(re.search(r'tries=(\d+)',l).group(1)) for l in stats); bt=sum(int(re.search(r'backtracks=(\d+)',l).group(1)) for l in stats)
    same=a.returncode==b.returncode and a.stdout==b.stdout and a.stderr.strip()==berr.strip()
    return p,same,a,b,berr,tries,bt
with ThreadPoolExecutor(12) as ex: res=list(ex.map(run,progs))
same=sum(1 for r in res if r[1]); acc=sum(1 for r in res if r[1] and r[2].returncode==0)
print(f'programs {len(res)} identical {same} (accepted {acc}) different {len(res)-same}')
print('angle tries', sum(r[5] for r in res), 'backtracks (read as comparison)', sum(r[6] for r in res))
for p,s,a,b,berr,_,_ in [r for r in res if not r[1]][:int(sys.argv[1]) if len(sys.argv)>1 else 10]:
    al=(a.stdout+a.stderr).split('\n'); bl=(b.stdout+berr).split('\n')
    i=next((k for k in range(min(len(al),len(bl))) if al[k]!=bl[k]),min(len(al),len(bl)))
    print('==',p,'rc',a.returncode,b.returncode); print('  br:',al[i][:170] if i<len(al) else '<end>'); print('  an:',bl[i][:170] if i<len(bl) else '<end>')
