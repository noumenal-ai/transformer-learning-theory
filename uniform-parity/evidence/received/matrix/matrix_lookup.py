"""Literal Fin7/Fin2 count-and-lookup attention: CPU exploratory diagnostics.

Source: HeadDepthRefinement.ConstantWidth (Lean source hash recorded in results).
This is numerical execution, not a finite-precision proof or training experiment.
"""
import os
os.environ['OPENBLAS_NUM_THREADS'] = '1'
os.environ['OMP_NUM_THREADS'] = '1'

from pathlib import Path
import argparse
from fractions import Fraction
import hashlib
import itertools
import json
import platform
import time
import numpy as np

SOURCE = Path('/workspace/scratch/72b46a5b00a8/rc4_audit/received/RC4-review/evidence/theorem-review/reproducible/proofs/lean431/ConstantWidthLookup.lean')
SOURCE_SHA = '842c5e1e74a02f5f0058215f1d899b6cf9c76bb87630c6841babec24273b79e1'
SEED = 20261212


def matrices(n, dtype, beta=1., lam=2.):
    """Store the eight source matrices, with shapes (2,7) and (7,2)."""
    d = np.dtype(dtype).type
    bottom = dict(WQ=np.zeros((2,7),dtype=d), WK=np.zeros((2,7),dtype=d),
                  WV=np.zeros((2,7),dtype=d), WO=np.zeros((7,2),dtype=d))
    bottom['WV'][0,0] = d(1)
    bottom['WO'][1,0] = d(1)
    top = dict(WQ=np.zeros((2,7),dtype=d), WK=np.zeros((2,7),dtype=d),
               WV=np.zeros((2,7),dtype=d), WO=np.zeros((7,2),dtype=d))
    top['WQ'][0,1] = d(2*lam*(n+1)/beta)
    top['WQ'][1,5] = d(-lam/beta)
    top['WK'][0,2] = d(1)
    top['WK'][1,3] = d(1)
    top['WV'][0,4] = d(1)
    top['WO'][6,0] = d(1)
    return bottom, top


def embeddings(x, nu, dtype):
    d = np.dtype(dtype).type
    n = len(x)
    # Token embeddings and positional embeddings are constructed separately.
    tok = np.zeros((n+1,7), dtype=d)
    tok[:n,0] = np.asarray(x,dtype=d)
    pos = np.zeros_like(tok)
    j = np.arange(n+1,dtype=d)
    pos[:,2] = j
    pos[:,3] = j*j
    pos[:,4] = np.asarray(nu,dtype=d)
    pos[:,5] = d(1)
    return tok + pos


def masked_softmax(logits, query_indices=None, causal=False):
    z = logits.copy()
    if causal:
        assert query_indices is not None
        z[np.arange(z.shape[1])[None,:] > np.asarray(query_indices)[:,None]] = -np.inf
    z -= np.max(z,axis=1,keepdims=True)
    np.exp(z,out=z)
    z /= np.sum(z,axis=1,keepdims=True,dtype=z.dtype)
    return z


def layer_all(state, head, beta, mask, block_size=128):
    """Compute every token output; query blocking limits memory only."""
    q = state @ head['WQ'].T
    k = state @ head['WK'].T
    v = state @ head['WV'].T
    out = np.empty_like(state)
    final = None
    for start in range(0,len(state),block_size):
        end = min(start+block_size,len(state))
        logits = (q[start:end] @ k.T) * state.dtype.type(beta)
        weights = masked_softmax(logits,np.arange(start,end),mask=='causal')
        out[start:end] = state[start:end] + (weights @ v) @ head['WO'].T
        if end == len(state):
            final = dict(query=q[-1].copy(), logits=logits[-1].copy(), weights=weights[-1].copy())
    return out, final


def full_model(x, nu, dtype, mask='full', beta=1., lam=2., block_size=128):
    """The actual two-layer, all-token residual matrix program."""
    bottom,top = matrices(len(x),dtype,beta,lam)
    state = embeddings(x,nu,dtype)
    state,bottom_trace = layer_all(state,bottom,beta,mask,block_size)
    mean = state[-1,1].copy()
    state,top_trace = layer_all(state,top,beta,mask,block_size)
    w = np.zeros(7,dtype=dtype); w[6]=1
    score = state[-1] @ w
    return score, dict(mean=mean, **top_trace)


def query_pruned_model(x, nu, dtype, beta=1., lam=2.):
    """Only final-query dependencies; still executes Q/K/V/O projections.

    Keys/values in layer two ignore every first-layer mean. Only the last
    query mean is needed. Both allowed masks give the same dependency graph
    because their final query sees all positions. This is not an all-token run.
    """
    bottom,top=matrices(len(x),dtype,beta,lam)
    state=embeddings(x,nu,dtype)
    q=state[-1:] @ bottom['WQ'].T
    k=state @ bottom['WK'].T
    v=state @ bottom['WV'].T
    weights=masked_softmax((q @ k.T)*state.dtype.type(beta))
    state[-1:] += (weights @ v) @ bottom['WO'].T
    mean=state[-1,1].copy()
    q=state[-1:] @ top['WQ'].T
    k=state @ top['WK'].T
    v=state @ top['WV'].T
    logits=(q @ k.T)*state.dtype.type(beta)
    weights=masked_softmax(logits)
    result=state[-1:] + (weights @ v) @ top['WO'].T
    w=np.zeros(7,dtype=dtype);w[6]=1
    score=result[0] @ w
    return score,dict(mean=mean,query=q[0],logits=logits[0],weights=weights[0],values=v,output_matrix=top['WO'])


def centered_query_control(trace,dtype,beta=1.):
    """Changed arithmetic: complete the square before forming large products.

    Uses the matrix-computed query, not the true count. This is not ordinary
    QK dot-product evaluation and is labeled separately in every result.
    """
    d=np.dtype(dtype).type
    q=trace['query']
    center=-q[0]/(d(2)*q[1])
    j=np.arange(len(trace['logits']),dtype=d)
    delta=j-center
    logits=(delta*delta)*(q[1]*d(beta))
    weights=masked_softmax(logits[None,:])
    out=(weights @ trace['values']) @ trace['output_matrix'].T
    return float(out[0,6]),float(center)


def exact_real_formula_float64(k,nu,lam=2.):
    j=np.arange(len(nu),dtype=np.float64)
    logits=-lam*(j-k)**2
    w=np.exp(logits);w/=np.sum(w)
    return float(w @ np.asarray(nu,dtype=np.float64))


def pattern(n,k,kind):
    x=np.zeros(n,dtype=np.int8)
    if k:
        if kind=='prefix':x[:k]=1
        elif kind=='suffix':x[n-k:]=1
        elif kind=='spread':x[np.floor(np.arange(k,dtype=np.float64)*n/k).astype(int)]=1
        else:raise ValueError(kind)
    assert int(x.sum())==k
    return x


def labels(n,k,kind):
    if kind=='parity':return np.where(np.arange(n+1)%2,1,-1).astype(np.int8)
    if kind=='needle':
        nu=-np.ones(n+1,dtype=np.int8);nu[k]=1;return nu
    if kind=='seeded':return np.random.default_rng(SEED+n).choice(np.array([-1,1],dtype=np.int8),size=n+1)
    raise ValueError(kind)


def case_record(n,k,kind,profile,dtype,score,trace,scope,mask=None):
    nu=labels(n,k,profile)
    z=trace['logits']
    w=trace['weights']
    mx=np.max(z)
    maxima=np.flatnonzero(z==mx).tolist()
    frac=Fraction(float(trace['mean']))*(n+1)
    signed=float(nu[k])*float(score)
    return dict(n=n,k=k,input_pattern=kind,label_profile=profile,dtype=np.dtype(dtype).name,
                execution_scope=scope,mask=mask,beta=1.,lam=2.,score=float(score),signed_margin=signed,
                correct=signed>0,margin_above_half=signed>.5,
                mean=float(trace['mean']),exact_effective_count=str(frac),
                effective_count_error=float(frac-k),query=[float(a) for a in trace['query']],
                maximum_logit=float(mx),maximum_indices=maxima,target_weight=float(w[k]),
                weights_sum_float64=float(np.sum(w,dtype=np.float64)),
                worst_label_margin_float64=float(w[k])-float(np.sum(np.delete(w,k),dtype=np.float64)),
                real_formula_float64=exact_real_formula_float64(k,nu),
                label_profile_sha256=hashlib.sha256(nu.tobytes()).hexdigest())


def exhaustive_small():
    records=[]
    for dtype in [np.float64,np.float32]:
      for mask in ['full','causal']:
        for n in range(6):
          minimum=1.;maximum_error=0.;count=0;fails=0;belowhalf=0
          for bits in itertools.product([0,1],repeat=n):
            k=sum(bits)
            for nu in itertools.product([-1,1],repeat=n+1):
              score,_=full_model(bits,nu,dtype,mask)
              signed=nu[k]*float(score)
              minimum=min(minimum,signed);fails+=signed<=0;belowhalf+=signed<=.5;count+=1
              maximum_error=max(maximum_error,abs(float(score)-exact_real_formula_float64(k,nu)))
          records.append(dict(n=n,dtype=np.dtype(dtype).name,mask=mask,full_forward_passes=count,
                              minimum_signed_margin=minimum,classification_failures=fails,
                              at_or_below_half=belowhalf,max_score_error_vs_centered_float64=maximum_error))
          assert not fails and not belowhalf,records[-1]
    return records


def equivalence_and_beta_checks():
    records=[]
    for n in [8,31,128]:
      for dtype in [np.float64,np.float32]:
       for mask in ['full','causal']:
        for beta in [1.,.5,-2.]:
         for profile in ['parity','needle','seeded']:
          k=n//2;x=pattern(n,k,'spread');nu=labels(n,k,profile)
          score,tr=full_model(x,nu,dtype,mask,beta=beta)
          pruned,_=query_pruned_model(x,nu,dtype,beta=beta)
          records.append(dict(n=n,dtype=np.dtype(dtype).name,mask=mask,beta=beta,label_profile=profile,
                              full_score=float(score),query_pruned_score=float(pruned),
                              absolute_difference=abs(float(score)-float(pruned)),correct=nu[k]*score>0))
    return records


def long_sweep():
    records=[]
    for n in [128,512,1024,2048,4096,8192,16384]:
      for k in sorted({0,1,n//4,n//2,n-1,n}):
       for kind in ['prefix','suffix','spread']:
        x=pattern(n,k,kind)
        for profile in ['parity','needle','seeded']:
         nu=labels(n,k,profile)
         for dtype in [np.float64,np.float32]:
          score,tr=query_pruned_model(x,nu,dtype)
          r=case_record(n,k,kind,profile,dtype,score,tr,'query-dependency-pruned matrix forward')
          control,center=centered_query_control(tr,dtype)
          r['centered_control_score']=control
          r['centered_control_signed_margin']=int(nu[k])*control
          r['centered_control_count_from_query']=center
          records.append(r)
    return records


def full_confirmations(sweep):
    failures=[r for r in sweep if r['dtype']=='float32' and not r['correct']]
    if not failures:return []
    first=min(failures,key=lambda r:(r['n'],r['label_profile']!='needle',r['input_pattern']!='prefix'))
    selections=[first]
    # A fixed larger case also separates cancellation from small-length effects.
    specific=next(r for r in sweep if (r['n'],r['k'],r['input_pattern'],r['label_profile'],r['dtype'])==(16384,8192,'prefix','needle','float32'))
    if specific is not first:selections.append(specific)
    records=[]
    for original in selections:
      n,k,kind,profile=[original[key] for key in ['n','k','input_pattern','label_profile']]
      x=pattern(n,k,kind);nu=labels(n,k,profile)
      for dtype in [np.float32,np.float64]:
       for mask in ['full','causal']:
        start=time.monotonic()
        score,tr=full_model(x,nu,dtype,mask,block_size=128)
        r=case_record(n,k,kind,profile,dtype,score,tr,'full all-token two-layer matrix forward',mask)
        r['query_block_size']=128;r['elapsed_seconds']=round(time.monotonic()-start,3)
        r['query_pruned_comparison']=next(q['score'] for q in sweep if all(q[key]==r[key] for key in ['n','k','input_pattern','label_profile','dtype']))
        lo=max(0,k-8);hi=min(n+1,k+9)
        r['near_target_logits']=[{'j':j,'logit':float(tr['logits'][j]),'weight':float(tr['weights'][j])} for j in range(lo,hi)]
        records.append(r)
    return records


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path,required=True)
    args=parser.parse_args()
    args.output.mkdir(parents=True,exist_ok=False)
    assert hashlib.sha256(SOURCE.read_bytes()).hexdigest()==SOURCE_SHA
    begin=time.monotonic()
    result=dict(source_sha256=SOURCE_SHA,implementation_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                python=platform.python_version(),numpy=np.__version__,seed=SEED,
                blas_threads=1,operation='NumPy matmul Q/K/V, beta-scaled QK dot products, max-subtracted softmax, weighted V, WO, residual, linear readout',
                scope='Constructed weights, local CPU; no training, no Lean rerun, no certified kernel or population accuracy claim.')
    result['exhaustive_small']=exhaustive_small()
    print('Exhaustive all-token small cases complete',flush=True)
    result['equivalence_and_beta']=equivalence_and_beta_checks()
    result['long_query_pruned']=long_sweep()
    # Preserve bounded sweep even if a larger all-token confirmation is interrupted.
    (args.output/'matrix_results_partial.json').write_text(json.dumps(result,indent=2,default=lambda x:bool(x) if isinstance(x,np.bool_) else x)+'\n')
    print('Query-pruned sweep complete; confirming selected failures with every token',flush=True)
    result['full_all_token_confirmations']=full_confirmations(result['long_query_pruned'])
    result['elapsed_seconds']=round(time.monotonic()-begin,3)
    (args.output/'matrix_results.json').write_text(json.dumps(result,indent=2,default=lambda x:bool(x) if isinstance(x,np.bool_) else x)+'\n')
    print(json.dumps({'elapsed_seconds':result['elapsed_seconds'],'small_full_forwards':sum(r['full_forward_passes'] for r in result['exhaustive_small']),
                      'long_selected_cases':len(result['long_query_pruned']),
                      'long_float32_sign_failures':sum(not r['correct'] for r in result['long_query_pruned'] if r['dtype']=='float32'),
                      'full_confirmations':result['full_all_token_confirmations']},indent=2))


if __name__=='__main__':main()
