"""Execute a fixed-weight seven-coordinate parity CANDIDATE on local CPU.

The candidate has no new Lean proof here. Its positional rule explicitly includes
parity; numerical results are not a training or task-independent-encoding claim.
"""
from pathlib import Path
import importlib.util
import argparse
import hashlib
import itertools
import json
import platform
import time

HERE=Path(__file__).resolve().parent
GENERIC=HERE.parent/'matrix/matrix_lookup.py'
GENERIC_SHA='7159f652b85986a543f93d7e0d1d3c341b9f783a76a945d3b6c36b8a883caf0a'
assert hashlib.sha256(GENERIC.read_bytes()).hexdigest()==GENERIC_SHA
spec=importlib.util.spec_from_file_location('checked_matrix_execution',GENERIC)
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
import numpy as np


def constant_heads(dtype):
    bottom={k:np.zeros(shape,dtype=dtype) for k,shape in [('WQ',(2,7)),('WK',(2,7)),('WV',(2,7)),('WO',(7,2))]}
    bottom['WQ'][0,2]=8
    bottom['WK'][0,0]=1
    bottom['WV'][0,1]=1
    bottom['WO'][5,0]=1
    top={k:np.zeros(shape,dtype=dtype) for k,shape in [('WQ',(2,7)),('WK',(2,7)),('WV',(2,7)),('WO',(7,2))]}
    top['WQ'][0,1]=12
    top['WQ'][1,5]=-8
    top['WK'][0,2]=1
    top['WK'][1,3]=1
    top['WV'][0,4]=1
    top['WO'][6,0]=1
    return bottom,top


def matrix_hash(dtype):
    return hashlib.sha256(b''.join(a[k].tobytes() for a in constant_heads(dtype) for k in ['WQ','WK','WV','WO'])).hexdigest()


def embedded(x,dtype):
    n=len(x)
    tok=np.zeros((n+1,7),dtype=dtype)
    tok[:n,0]=np.asarray(x,dtype=dtype)
    tok[-1,0]=1;tok[-1,1]=1
    pos=np.zeros_like(tok)
    r=np.arange(1,n+2,dtype=np.int64)
    assert n<2**20,'Integer-cube storage convention bounds this implementation, not the candidate theorem'
    # Exact integer powers, then one conversion to the state dtype.
    pos[:,2]=r*r
    pos[:,3]=r*r*r
    pos[:,4]=np.where((r-1)%2,1,-1)
    return tok+pos


def full_forward(x,dtype,mask='full',block_size=128):
    bottom,top=constant_heads(dtype)
    state=embedded(x,dtype)
    state,b=m.layer_all(state,bottom,1.,mask,block_size)
    t=state[-1,5].copy()
    state,tr=m.layer_all(state,top,1.,mask,block_size)
    w=np.zeros(7,dtype=dtype);w[6]=1
    return state[-1]@w,dict(t=t,**tr)


def query_pruned(x,dtype):
    bottom,top=constant_heads(dtype)
    state=embedded(x,dtype)
    q=state[-1:]@bottom['WQ'].T;k=state@bottom['WK'].T;v=state@bottom['WV'].T
    weights=m.masked_softmax(q@k.T)
    state[-1:]+=(weights@v)@bottom['WO'].T
    t=state[-1,5].copy()
    q=state[-1:]@top['WQ'].T;k=state@top['WK'].T;v=state@top['WV'].T
    logits=q@k.T;weights=m.masked_softmax(logits)
    final=state[-1:] + (weights@v)@top['WO'].T
    w=np.zeros(7,dtype=dtype);w[6]=1
    return final[0]@w,dict(t=t,query=q[0],logits=logits[0],weights=weights[0])


def reciprocal_reference(n,k):
    return 1/(k+1+(n-k)*np.exp(-8.*(n+1)**2))


def ideal_cubic_reference(n,k):
    # Algebraically relative to the ideal maximum, not the implemented arithmetic.
    center=k+1
    delta=np.arange(1,n+2,dtype=np.float64)-center
    logits=-12*delta**2-8*delta**3/center
    w=np.exp(logits);w/=w.sum()
    nu=np.where(np.arange(n+1)%2,1.,-1.)
    return float(w@nu)


def record(n,k,kind,dtype,score,tr,scope,mask=None):
    sign=1 if k%2 else -1
    maxima=np.flatnonzero(tr['logits']==np.max(tr['logits'])).tolist()
    return dict(n=n,k=k,input_pattern=kind,dtype=np.dtype(dtype).name,mask=mask,
                execution_scope=scope,score=float(score),signed_margin=sign*float(score),
                correct=sign*float(score)>0,t=float(tr['t']),
                reciprocal_reference=reciprocal_reference(n,k),
                implied_count=(1/float(tr['t']))-1,
                query=[float(v) for v in tr['query']],maximum_indices=maxima,
                target_attention_weight=float(tr['weights'][k]),
                ideal_reciprocal_cubic_reference=ideal_cubic_reference(n,k),
                matrix_bytes_sha256=matrix_hash(dtype))


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--output',type=Path,required=True)
    args=ap.parse_args();args.output.mkdir(parents=True,exist_ok=False)
    start=time.monotonic()
    result=dict(status='Numerical experiment on a candidate construction; no new formal proof',
                implementation_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                generic_layer_implementation_sha256=GENERIC_SHA,
                python=platform.python_version(),numpy=np.__version__,blas_threads=1,
                embeddings='Coordinates [b,q,r²,r³,(-1)^r,t,out], r=j+1. Input b=x,q=0; query b=q=1. Exact int64 powers then dtype conversion once.',
                beta=1,matrix_bytes={np.dtype(d).name:matrix_hash(d) for d in [np.float32,np.float64]},
                matrices={layer:{k:v.tolist() for k,v in h.items()} for layer,h in zip(['bottom','top'],constant_heads(np.float64))})
    small=[]
    for dtype in [np.float64,np.float32]:
      for mask in ['full','causal']:
        for n in range(11):
          count=0;fails=0;minimum=1.;max_t_error=0.;max_score_error=0.
          for bits in itertools.product([0,1],repeat=n):
            score,tr=full_forward(bits,dtype,mask);k=sum(bits);sign=1 if k%2 else -1
            signed=sign*float(score);count+=1;fails+=signed<=0;minimum=min(minimum,signed)
            max_t_error=max(max_t_error,abs(float(tr['t'])-reciprocal_reference(n,k)))
            max_score_error=max(max_score_error,abs(float(score)-ideal_cubic_reference(n,k)))
          row=dict(n=n,dtype=np.dtype(dtype).name,mask=mask,full_forwards=count,failures=fails,
                   minimum_signed_margin=minimum,max_t_error=max_t_error,
                   max_score_error_vs_ideal_reciprocal=max_score_error,matrix_bytes_sha256=matrix_hash(dtype))
          small.append(row)
          assert not fails and minimum>.5,row
    result['exhaustive_small']=small
    print('Exhaustive parity inputs n0..10 done',flush=True)
    long=[]
    for n in [32,128,512,2048,4096]:
      for k in sorted({0,1,2,n//4,n//2,n-1,n}):
       for kind in ['prefix','suffix','spread']:
        x=m.pattern(n,k,kind)
        for dtype in [np.float64,np.float32]:
          score,tr=query_pruned(x,dtype)
          long.append(record(n,k,kind,dtype,score,tr,'query-dependency-pruned matrix forward'))
    result['selected_query_pruned']=long
    failed=[r for r in long if not r['correct']]
    select=[]
    if failed:select.append(min(failed,key=lambda r:(r['n'],r['k'],r['input_pattern']!='prefix')))
    for n,k in [(2048,1024),(4096,4096)]:
       r=next(r for r in long if (r['n'],r['k'],r['input_pattern'],r['dtype'])==(n,k,'prefix','float32'))
       if not any((x['n'],x['k'],x['input_pattern'])==(r['n'],r['k'],r['input_pattern']) for x in select):select.append(r)
    (args.output/'partial_results.json').write_text(json.dumps(result,indent=2)+'\n')
    print('Selected sweep done; full-token confirmations',len(select),flush=True)
    full=[]
    for seed in select:
      n,k,kind=[seed[x] for x in ['n','k','input_pattern']];x=m.pattern(n,k,kind)
      for dtype in [np.float64,np.float32]:
       for mask in ['full','causal']:
        tick=time.monotonic();score,tr=full_forward(x,dtype,mask)
        row=record(n,k,kind,dtype,score,tr,'full all-token two-layer matrix forward',mask)
        row.update(block_size=128,elapsed_seconds=round(time.monotonic()-tick,3))
        row['near_target']=[dict(j=j,r=j+1,logit=float(tr['logits'][j]),weight=float(tr['weights'][j]))
                            for j in range(max(0,k-5),min(n+1,k+6))]
        full.append(row)
    result['full_all_token_confirmations']=full
    result['elapsed_seconds']=round(time.monotonic()-start,3)
    for dtype in ['float32','float64']:
        assert {r['matrix_bytes_sha256'] for r in small+long+full if r['dtype']==dtype}=={result['matrix_bytes'][dtype]}
    result['identical_matrix_bytes_across_all_tested_lengths']=True
    (args.output/'uniform_matrix_results.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(dict(elapsed_seconds=result['elapsed_seconds'],full_small=sum(r['full_forwards'] for r in small),
                         small_minimum=min(r['minimum_signed_margin'] for r in small),
                         selected_cases=len(long),failures=[{k:r[k] for k in ['n','k','input_pattern','dtype','score','signed_margin','maximum_indices']} for r in failed],
                         full_confirmations=[{k:r[k] for k in ['n','k','dtype','mask','score','signed_margin']} for r in full]),indent=2))


if __name__=='__main__':main()
