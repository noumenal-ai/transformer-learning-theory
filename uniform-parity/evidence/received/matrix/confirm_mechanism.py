"""Focused all-token parity and reduction-order checks after the exploratory sweep."""
from pathlib import Path
from fractions import Fraction
import hashlib
import json
import time
import matrix_lookup as m
import numpy as np

HERE=Path(__file__).resolve().parent
MODEL=HERE.parent/'source_recovery/head_depth/HeadDepth/Model.lean'


def pow2(e):
    return Fraction(2**e) if e>=0 else Fraction(1,2**(-e))


def round_normal_binary32(x):
    """Exact rational RNE to binary32 for zero and normal finite values here."""
    x=Fraction(x)
    if not x:return x
    sign=-1 if x<0 else 1
    y=abs(x)
    e=y.numerator.bit_length()-y.denominator.bit_length()
    if y<pow2(e):e-=1
    assert -126<=e<=127
    step=pow2(e-23)
    v=y/step
    q,r=divmod(v.numerator,v.denominator)
    if 2*r>v.denominator or 2*r==v.denominator and q%2:q+=1
    return sign*q*step


def main():
    rows=[];traces={}
    cases=[(4096,'parity',np.float32,'full',128),(4096,'parity',np.float32,'causal',128),
           (4096,'parity',np.float64,'full',128),(4096,'parity',np.float64,'causal',128),
           (4096,'parity',np.float32,'full',127),
           (8191,'needle',np.float32,'full',128),(8191,'needle',np.float32,'full',127)]
    for k,profile,dtype,mask,block in cases:
        n=8192;x=m.pattern(n,k,'prefix');nu=m.labels(n,k,profile)
        start=time.monotonic()
        score,tr=m.full_model(x,nu,dtype,mask,block_size=block)
        row=m.case_record(n,k,'prefix',profile,dtype,score,tr,'full all-token two-layer matrix forward',mask)
        row['block_size']=block;row['elapsed_seconds']=round(time.monotonic()-start,3)
        _,top=m.matrices(n,dtype)
        tr['values']=m.embeddings(x,nu,dtype) @ top['WV'].T
        tr['output_matrix']=top['WO']
        ctrl,center=m.centered_query_control(tr,dtype)
        row.update(centered_query_control_score=ctrl,centered_query_control_signed_margin=float(nu[k])*ctrl,
                   centered_query_control_count=center)
        row['near_target']=[dict(j=j,logit=float(tr['logits'][j]),weight=float(tr['weights'][j]))
                            for j in range(max(0,k-5),min(n+1,k+6))]
        rows.append(row)
        if (k,mask,block)==(4096,'full',128):traces[np.dtype(dtype).name]=tr
    tr=traces['float32']
    mean=Fraction(float(tr['mean']))
    q0=round_normal_binary32(4*(8192+1)*mean)
    q1=Fraction(-2)
    assert q0==Fraction(float(tr['query'][0]))
    checked=0
    for j in range(8193):
        j2=round_normal_binary32(j*j)
        prod0=round_normal_binary32(j*q0)
        prod1=round_normal_binary32(j2*q1)
        formed=round_normal_binary32(prod0+prod1)
        assert formed==Fraction(float(tr['logits'][j])),j
        checked+=1
    numerical_bound=dict(scope='Exact rational reconstruction of parameter/position storage and top logit arithmetic, conditional on the recorded bottom-layer mean; not an independent reconstruction of the BLAS reduction that produced that mean.',
                        formed_logits_matched=checked,recorded_mean_exact=str(mean),formed_q0_exact=str(q0),
                        target_index=4096,next_index=4097,
                        true_next_position_square=4097**2,
                        stored_next_position_square=str(round_normal_binary32(4097**2)),
                        target_logit=str(round_normal_binary32(4096*q0-2*round_normal_binary32(4096**2))),
                        next_logit=str(round_normal_binary32(4097*q0-2*round_normal_binary32(4097**2))),
                        actual_logit_bytes_sha256=hashlib.sha256(tr['logits'].tobytes()).hexdigest())
    result=dict(matrix_implementation_sha256=hashlib.sha256((HERE/'matrix_lookup.py').read_bytes()).hexdigest(),
                confirmation_script_sha256=hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
                original_model_source_sha256=hashlib.sha256(MODEL.read_bytes()).hexdigest(),
                original_model_source_read=True,full_forward_cases=rows,
                exact_top_arithmetic=numerical_bound,
                selection='Focused follow-up to observed failures; not preregistered or a population benchmark.')
    (HERE/'run1/mechanism_confirmation.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(dict(cases=[{k:r[k] for k in ['k','label_profile','dtype','mask','block_size','score','signed_margin','effective_count_error','centered_query_control_signed_margin']} for r in rows],exact_top_arithmetic=numerical_bound),indent=2))


if __name__=='__main__':main()
