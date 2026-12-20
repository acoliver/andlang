"""Alternate the uninstrumented compilers on branch-heavy ownership MIR dumps."""
import sys, subprocess, time, statistics, tempfile, pathlib
a,b=sys.argv[1:]
with tempfile.TemporaryDirectory() as d:
    p=pathlib.Path(d)/'wide.and'
    for size in [64,256,512]:
        p.write_text('fn main() {\n    var owner = "x".to_string()\n    const v = owner.as_str()\n    const flag = owner.len() > 0\n' +
                     '    if flag { println(v) }\n'*size+'    println(v)\n}\n')
        expected=None
        samples={a:[],b:[]}
        for i in range(6):
            for exe in ([a,b] if i%2==0 else [b,a]):
                t=time.perf_counter()
                out=subprocess.run([exe,'oc-mir',p],check=True,capture_output=True,timeout=60).stdout
                elapsed=time.perf_counter()-t
                if expected is None: expected=out
                assert out==expected and out.count(b'branch ')==size
                if i: samples[exe].append(round(1000*elapsed,2))
        print(size,'branches, ms',samples,'medians',*[statistics.median(x) for x in samples.values()],flush=True)
